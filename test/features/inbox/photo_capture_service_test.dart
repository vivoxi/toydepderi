import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/services/photo_capture_service.dart';
import 'package:image/image.dart' as image;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PhotoCaptureService.reencodeJpeg', () {
    test('writes a real JPEG and caps the long edge', () async {
      final tmpDir = Directory.systemTemp.createTempSync('photo_test_');
      addTearDown(() => tmpDir.deleteSync(recursive: true));

      final source = image.Image(width: 2400, height: 1200);
      image.fill(source, color: image.ColorRgb8(20, 140, 90));
      final inputPath = '${tmpDir.path}/input.png';
      File(inputPath).writeAsBytesSync(image.encodePng(source));

      final outputPath = '${tmpDir.path}/output.jpg';
      await PhotoCaptureService.reencodeJpeg(
        sourcePath: inputPath,
        destPath: outputPath,
        maxLongEdge: 1600,
      );

      final bytes = File(outputPath).readAsBytesSync();
      expect(bytes.take(2), orderedEquals([0xff, 0xd8]));
      expect(bytes.skip(bytes.length - 2), orderedEquals([0xff, 0xd9]));

      final decoded = image.decodeJpg(bytes);
      expect(decoded, isNotNull);
      expect(decoded!.width, 1600);
      expect(decoded.height, 800);
    });
  });
}
