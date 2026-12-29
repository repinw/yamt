import 'package:material_ui/material_ui.dart';

/// The pictures of a Meldung; a click opens one in full size.
class ReportPictures extends StatefulWidget {
  /// Creates the row for the Storage [paths].
  const new({required this.paths, required this.urlOf, super.key});

  /// The Storage paths.
  final List<String> paths;

  /// Turns a path into an address.
  final Future<String> Function(String path) urlOf;

  @override
  State<ReportPictures> createState() => _ReportPicturesState();
}

class _ReportPicturesState extends State<ReportPictures> {
  late final List<Future<String>> _urls = [
    for (final path in widget.paths) widget.urlOf(path),
  ];

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 16,
    children: [
      for (final (index, url) in _urls.indexed)
        SizedBox(
          width: 200,
          height: 400,
          child: FutureBuilder(
            future: url,
            builder: (context, snapshot) => switch (snapshot.data) {
              _ when snapshot.hasError => const _MissingPicture(),
              null => const Center(child: CircularProgressIndicator()),
              final address => InkWell(
                key: Key('picture_$index'),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (context) => Dialog.fullscreen(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: InteractiveViewer(
                            maxScale: 6,
                            child: _Picture(address),
                          ),
                        ),
                        const Positioned(
                          top: 8,
                          right: 8,
                          child: CloseButton(),
                        ),
                      ],
                    ),
                  ),
                ),
                child: _Picture(address),
              ),
            },
          ),
        ),
    ],
  );
}

class _Picture extends StatelessWidget {
  const new(this.address);

  final String address;

  @override
  Widget build(BuildContext context) => Image.network(
    address,
    fit: BoxFit.contain,
    semanticLabel: 'Bild der Meldung',
    // An <img> element shows the picture without a CORS setup of the bucket.
    webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
    errorBuilder: (_, _, _) => const _MissingPicture(),
  );
}

class _MissingPicture extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Bild nicht ladbar'));
}
