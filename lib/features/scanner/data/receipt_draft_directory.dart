import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:yamt/features/scanner/domain/models/product_candidate.dart';
import 'package:yamt/features/scanner/domain/models/receipt_draft.dart';
import 'package:yamt/features/scanner/domain/models/scanned_receipt.dart';

const _pagePrefix = 'page_';
const _pageIndexDigits = 3;

/// The directory of one draft: `<takenAt in microseconds>_<draft id>`.
///
/// The photos are copies named `page_<index><extension>`. The time the
/// receipt was taken and the order of the pages come from these names alone,
/// so a draft whose other files cannot be read still reads with its photos.
/// The analysis result is `receipt.json`; `saved_lines.json` and
/// `alias_lines.json` name the lines whose Vorrat item and whose alias a save
/// already wrote; `shared_products.json` maps a line to the ID of the product
/// that a save shared for it; an empty file `finished` ends the draft.
class ReceiptDraftDirectory {
  /// Wraps the draft directory [directory].
  const new(this.directory);

  /// The name of the directory of a draft with [id] taken at [takenAt].
  static String nameOf(String id, DateTime takenAt) =>
      '${takenAt.microsecondsSinceEpoch}_$id';

  /// The file name of the photo number [index] with the extension of
  /// [source].
  static String pageName(int index, String source) {
    final name = source.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    final extension = dot <= 0 ? '' : name.substring(dot);
    return '$_pagePrefix${'$index'.padLeft(_pageIndexDigits, '0')}$extension';
  }

  static final _namePattern = RegExp(r'^\d+_[^_.]+$');
  static final _pagePattern = RegExp('^$_pagePrefix(\\d+)(\\..*)?\$');

  /// Whether [name] is the name of a draft directory, not of a leftover.
  static bool isDraftName(String name) => _namePattern.hasMatch(name);

  /// The entries of [directory]; none when it does not exist.
  static Stream<FileSystemEntity> entriesOf(Directory directory) async* {
    try {
      // Not `yield*`: that hands the error on instead of throwing it here.
      await for (final entry in directory.list()) {
        yield entry;
      }
    } on PathNotFoundException {
      // No directory, no entries.
    }
  }

  /// The directory itself.
  final Directory directory;

  /// The analysis result and the review changes.
  File get receiptFile => File('${directory.path}/receipt.json');

  /// The lines whose Vorrat item a save wrote.
  File get savedLinesFile => File('${directory.path}/saved_lines.json');

  /// The lines whose alias a save wrote.
  File get aliasLinesFile => File('${directory.path}/alias_lines.json');

  /// The product that a save shared for each line.
  File get sharedProductsFile => File('${directory.path}/shared_products.json');

  /// The marker that ends the draft.
  File get finishedFile => File('${directory.path}/finished');

  /// Whether a save or the cook ended the draft.
  Future<bool> isFinished() async {
    await for (final entry in entriesOf(directory)) {
      if (entry.path == finishedFile.path) return true;
    }
    return false;
  }

  /// The draft ID, from the directory name.
  String get id {
    final name = directory.path.split('/').last;
    return name.substring(name.indexOf('_') + 1);
  }

  /// Reads the draft. A state file that cannot be read makes it unreadable.
  Future<ReceiptDraft> read() async {
    final name = directory.path.split('/').last;
    final photos = <int, String>{
      await for (final entry in entriesOf(directory))
        if (entry is File)
          if (_pagePattern.firstMatch(entry.path.split('/').last)
              case final match?)
            int.parse(match.group(1)!): entry.path,
    };
    final filePaths = [
      for (final index in photos.keys.toList()..sort()) photos[index]!,
    ];
    // The files are read apart: a receipt.json that cannot be read must not
    // hide which lines a partial save already wrote.
    var unreadable = false;
    Future<T?> readOrMark<T>(Future<T> Function() read) async {
      try {
        return await read();
      } on Object catch (error) {
        developer.log(
          'Receipt draft $id cannot be read',
          name: 'ReceiptDraftDirectory',
          error: error,
        );
        unreadable = true;
        return null;
      }
    }

    final receipt = await readOrMark(() async {
      final text = await _readText(receiptFile);
      if (text == null) return null;
      return _withPickerProductsCreated(
        ScannedReceipt.fromJson(jsonDecode(text) as Map<String, dynamic>)
            .copyWith(draftId: id, sourceFilePaths: filePaths),
      );
    });
    final saved = await readOrMark(() => readLines(savedLinesFile));
    final aliased = await readOrMark(() => readLines(aliasLinesFile));
    final shared = await readOrMark(readSharedProducts);
    return ReceiptDraft(
      id: id,
      takenAt: DateTime.fromMicrosecondsSinceEpoch(
        int.parse(name.substring(0, name.indexOf('_'))),
      ),
      filePaths: filePaths,
      receipt: receipt,
      savedLineIds: saved ?? const <String>{},
      aliasLineIds: aliased ?? const <String>{},
      sharedProducts: shared ?? const <String, String>{},
      unreadable: unreadable,
    );
  }

  /// The line IDs in [file]; none when there is no such file.
  Future<Set<String>> readLines(File file) async {
    final text = await _readText(file);
    if (text == null) return <String>{};
    return (jsonDecode(text) as List<dynamic>).cast<String>().toSet();
  }

  /// The product ID that a save shared for each line ID; none when there is
  /// no such file.
  Future<Map<String, String>> readSharedProducts() async {
    final text = await _readText(sharedProductsFile);
    if (text == null) return <String, String>{};
    return (jsonDecode(text) as Map<String, dynamic>).map(
      (line, product) => MapEntry(line, product as String),
    );
  }

  /// The text of [file]; null when there is no such file.
  Future<String?> _readText(File file) async {
    try {
      return await file.readAsString();
    } on PathNotFoundException {
      return null;
    }
  }
}

/// Temporary migration, added in 3.12.0: removed in 3.15.0.
///
/// Before 3.12.0 the product picker gave every product that the cook typed,
/// estimated with AI, or picked from the search the source `manualSearch`, and
/// the id `picker_<microseconds>` of its own item unless a catalog product was
/// picked (its catalog id). A draft kept from then would be saved as a search
/// hit and share a product with no catalog document. Such a product reads as
/// one that the cook created: its `requiresPersistence` is false, so a save
/// shares nothing for it.
ScannedReceipt _withPickerProductsCreated(ScannedReceipt receipt) {
  ProductCandidate migrated(ProductCandidate product) =>
      product.source == CandidateSource.manualSearch &&
          product.id.startsWith('picker_')
      ? product.copyWith(source: CandidateSource.created)
      : product;
  return receipt.copyWith(
    items: [
      for (final item in receipt.items)
        item.copyWith(
          matchedProduct: item.matchedProduct == null
              ? null
              : migrated(item.matchedProduct!),
          candidates: item.candidates.map(migrated).toList(growable: false),
        ),
    ],
  );
}
