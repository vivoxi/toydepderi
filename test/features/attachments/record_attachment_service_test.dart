import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/attachments/data/record_attachment_service.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

class _FakeImagePicker extends Mock implements ImagePicker {}

AppDatabase _memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

/// A high-entropy image so PNG/JPEG sizes are meaningful (a flat colour would
/// compress to nothing and defeat the size comparison).
img.Image _noisyImage(int w, int h) {
  final image = img.Image(width: w, height: h);
  var seed = 12345;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      image.setPixelRgb(x, y, seed & 0xff, (seed >> 8) & 0xff, (seed >> 16) & 0xff);
    }
  }
  return image;
}

void main() {
  setUpAll(() => registerFallbackValue(ImageSource.gallery));

  late Directory tmp;
  late AppDatabase db;
  late RecordAttachmentService service;
  late _FakeImagePicker picker;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('attach_svc_');
    db = _memoryDb();
    picker = _FakeImagePicker();
    service = RecordAttachmentService(
      db,
      imagePicker: picker,
      temporaryDirectoryLoader: () async => tmp,
      documentsDirectoryLoader: () async => tmp,
    );
  });

  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  test('pickDocument image is optimized through reencodeJpeg', () async {
    final src = File('${tmp.path}/receipt.png');
    await src.writeAsBytes(img.encodePng(_noisyImage(2000, 1300)));
    final originalSize = await src.length();

    final item = await service.ingestPickedDocument(
      sourcePath: src.path,
      displayName: 'receipt.png',
    );

    expect(item.kind, RecordAttachmentKind.image);
    expect(item.mimeType, 'image/jpeg');
    expect(item.filePath.endsWith('.jpg'), isTrue);
    expect(item.fileSize, lessThan(originalSize));
    // Long edge capped at the shared 1600px policy.
    final decoded = img.decodeImage(await File(item.filePath).readAsBytes())!;
    expect(decoded.width, lessThanOrEqualTo(1600));
    expect(decoded.height, lessThanOrEqualTo(1600));
    // Stored size matches the actual saved file.
    expect(item.fileSize, await File(item.filePath).length());
  });

  test('pickDocument keeps the original when optimization is not smaller',
      () async {
    // A tiny flat-colour PNG compresses far smaller than its JPEG re-encoding.
    final flat = img.Image(width: 64, height: 64);
    img.fill(flat, color: img.ColorRgb8(10, 20, 30));
    final src = File('${tmp.path}/logo.png');
    await src.writeAsBytes(img.encodePng(flat));

    final item = await service.ingestPickedDocument(
      sourcePath: src.path,
      displayName: 'logo.png',
    );

    expect(item.kind, RecordAttachmentKind.image);
    expect(item.mimeType, 'image/png');
    expect(item.filePath.endsWith('.png'), isTrue);
    expect(item.fileSize, await File(item.filePath).length());
  });

  test('pickDocument leaves PDFs/documents untouched', () async {
    final bytes = List<int>.generate(512, (i) => i % 256);
    final src = File('${tmp.path}/contract.pdf');
    await src.writeAsBytes(bytes);

    final item = await service.ingestPickedDocument(
      sourcePath: src.path,
      displayName: 'contract.pdf',
    );

    expect(item.kind, RecordAttachmentKind.document);
    expect(item.mimeType, 'application/pdf');
    expect(item.filePath.endsWith('.pdf'), isTrue);
    expect(await File(item.filePath).readAsBytes(), bytes);
    expect(item.fileSize, bytes.length);
  });

  test('pickDocument with no resolvable path fails instead of no-op', () async {
    await expectLater(
      service.ingestPickedDocument(sourcePath: null, displayName: 'x.pdf'),
      throwsA(isA<AttachmentPickFailedException>()),
    );
  });

  test('camera/gallery image is optimized once (not double-encoded)', () async {
    // image_picker already applies max dimensions; here it hands back a raw
    // fixture and pickImage re-encodes exactly once via reencodeJpeg.
    final src = File('${tmp.path}/camera.jpg');
    await src.writeAsBytes(img.encodeJpg(_noisyImage(2000, 1300), quality: 95));
    when(() => picker.pickImage(
          source: any(named: 'source'),
          imageQuality: any(named: 'imageQuality'),
          maxWidth: any(named: 'maxWidth'),
          maxHeight: any(named: 'maxHeight'),
        )).thenAnswer((_) async => XFile(src.path));

    final item = await service.pickImage(ImageSource.camera);

    expect(item, isNotNull);
    expect(item!.kind, RecordAttachmentKind.image);
    expect(item.mimeType, 'image/jpeg');
    final decoded = img.decodeImage(await File(item.filePath).readAsBytes())!;
    expect(decoded.width, lessThanOrEqualTo(1600));
  });
}
