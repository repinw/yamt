// Fakes of the picture criteria (cookbook_new BI4, KI1-KI8, FF1-FF4 and diary
// RF1). They make a real network or AI call impossible: the image generator
// is the existing `AiChefImageGenerator` behind `aiChefImageGeneratorProvider`
// with a fake bytes client, and the storage behind `aiChefRepositoryProvider`
// and `firebaseStorageProvider` is the in-memory one.
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:yamt/core/provider/firebase_storage_provider.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_exclusions_repository.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_image_generator.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';

import '../../../helpers/fake_ai_chef.dart' show fakePictureBytes;
import '../../../helpers/fake_ai_chef_exclusions_repository.dart';
import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/fake_firebase_storage.dart';

/// The AI that makes pictures: counts every call, keeps every request text,
/// and can be held back or failed.
class FakePictureAi {
  /// The request text of every call, in order.
  final prompts = <String>[];

  /// How many calls run right now.
  int inFlight = 0;

  /// The most calls that ran at one time.
  int maxInFlight = 0;

  /// Whether the next calls fail with an error from the AI.
  bool fails = false;

  /// How long a call takes (fake time; a test pumps to let it end).
  Duration latency = const Duration(milliseconds: 5);

  Completer<void>? _hold;

  /// How many calls were made.
  int get calls => prompts.length;

  /// Holds back every call that starts from now on until [release].
  void holdNext() => _hold = Completer<void>();

  /// Lets the held calls go on.
  void release() {
    _hold?.complete();
    _hold = null;
  }

  /// Ends the held calls with an error: the phone that made them is gone.
  /// Call it at the end of a test that abandoned a call, so that the 60 s
  /// timer of the generator does not outlive the test.
  void endHeldCalls() {
    _hold?.completeError(StateError('the phone was closed'));
    _hold = null;
  }

  /// The generator to put behind `aiChefImageGeneratorProvider`.
  late final generator = AiChefImageGenerator(
    imageBytesClient: (prompt) async {
      prompts.add(prompt);
      inFlight++;
      maxInFlight = math.max(maxInFlight, inFlight);
      try {
        final gate = _hold;
        if (gate != null) await gate.future;
        await Future<void>.delayed(latency);
        if (fails) throw Exception('no picture');
        return fakePictureBytes;
      } finally {
        inFlight--;
      }
    },
  );
}

/// A photo picker that gives [bytes] from the files, or nothing.
class FakePhotoPicker implements PreparedMealImagePicker {
  /// The photo "taken"; `null` is a closed gallery.
  Uint8List? bytes = fakePictureBytes;

  @override
  bool get supportsCamera => false;

  @override
  Future<Uint8List?> pickFromCamera() async => null;

  @override
  Future<Uint8List?> pickFromFile() async => bytes;
}

/// A Firestore whose transactions fail while [offline]: Wi-Fi without
/// internet. The claim of the picture is a server transaction, so it fails
/// there and no try is counted.
class FlakyFirestore extends FakeFirebaseFirestore {
  /// Whether transactions fail.
  bool offline = false;

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) {
    if (offline) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return super.runTransaction(
      transactionHandler,
      timeout: timeout,
      maxAttempts: maxAttempts,
    );
  }
}

/// An AI image generator that answers at once with a picture, for tests that
/// do not look at the picture itself (the guard of `CookbookAcceptance.start`
/// stays for those that bring none).
Override fakeImageGeneratorOverride() =>
    aiChefImageGeneratorProvider.overrideWithValue(FakePictureAi().generator);

/// What a test of the pictures brings: the AI, the storage, the network, and
/// the photo picker.
class PictureFakes {
  /// The AI.
  final ai = FakePictureAi();

  /// The storage of every upload.
  final storage = FakeFirebaseStorage();

  /// The network; online at first.
  final connectivity = FakeConnectivity();

  /// The photo picker.
  final picker = FakePhotoPicker();

  /// What the recipe idea template answers; `null` makes it fail.
  String? ideaAnswer;

  /// The overrides that put these fakes in place of the real services.
  List<Override> get overrides => [
    aiChefImageGeneratorProvider.overrideWithValue(ai.generator),
    aiChefRepositoryProvider.overrideWithValue(
      FirebaseAiChefRepository(
        storage: storage,
        householdId: 'h1',
        templateModelClient: ({required templateId, required inputs}) async =>
            ideaAnswer ?? (throw StateError('no real AI in a test')),
      ),
    ),
    aiChefExclusionsRepositoryProvider.overrideWithValue(
      FakeAiChefExclusionsRepository(),
    ),
    firebaseStorageProvider.overrideWithValue(storage),
    connectivityProvider.overrideWithValue(connectivity),
    preparedMealImagePickerProvider.overrideWithValue(picker),
  ];
}
