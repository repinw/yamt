import 'package:mobile_scanner/mobile_scanner.dart';

/// Reads the product barcode in the image at [path] with the barcode scanner.
Future<String?> readBarcodeWithScanner(String path) async {
  final controller = MobileScannerController(autoStart: false);
  try {
    final capture = await controller.analyzeImage(
      path,
      formats: const [
        BarcodeFormat.ean13,
        BarcodeFormat.ean8,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
      ],
    );
    return capture?.barcodes.firstOrNull?.rawValue;
  } finally {
    await controller.dispose();
  }
}
