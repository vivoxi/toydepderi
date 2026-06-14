import 'dart:io';

import 'package:image/image.dart' as image;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Handles photo capture from camera/gallery and JPEG re-encoding.
///
/// Re-encoding caps the long edge at [kMaxLongEdge] px to control storage.
class PhotoCaptureService {
  static const int kMaxLongEdge = 1600;
  static const int _kJpegQuality = 85;

  final ImagePicker _picker;

  PhotoCaptureService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  /// Captures a photo from camera and saves re-encoded image to captures dir.
  /// Returns the saved file path, or null if the user cancelled.
  Future<String?> captureFromCamera() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: _kJpegQuality,
      maxWidth: kMaxLongEdge.toDouble(),
      maxHeight: kMaxLongEdge.toDouble(),
    );
    if (xFile == null) return null;
    return _saveToCaptures(xFile.path);
  }

  /// Picks a photo from gallery and saves re-encoded image to captures dir.
  /// Returns the saved file path, or null if the user cancelled.
  Future<String?> pickFromGallery() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: _kJpegQuality,
      maxWidth: kMaxLongEdge.toDouble(),
      maxHeight: kMaxLongEdge.toDouble(),
    );
    if (xFile == null) return null;
    return _saveToCaptures(xFile.path);
  }

  Future<String> _saveToCaptures(String sourcePath) async {
    final dir = await _capturesPhotoDir();
    final destPath = '${dir.path}/${const Uuid().v4()}.jpg';
    await reencodeJpeg(
        sourcePath: sourcePath, destPath: destPath, maxLongEdge: kMaxLongEdge);
    return destPath;
  }

  static Future<Directory> _capturesPhotoDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/captures/photo');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  static Future<Directory> capturesVoiceDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/captures/voice');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  /// Re-encodes [sourcePath] as JPEG at [destPath], scaling so neither
  /// dimension exceeds [maxLongEdge].
  static Future<void> reencodeJpeg({
    required String sourcePath,
    required String destPath,
    int maxLongEdge = kMaxLongEdge,
  }) async {
    final bytes = await File(sourcePath).readAsBytes();
    var decoded = image.decodeImage(bytes);
    if (decoded == null) {
      throw StateError('Failed to decode image');
    }
    decoded = image.bakeOrientation(decoded);

    final longEdge =
        decoded.width > decoded.height ? decoded.width : decoded.height;
    if (longEdge > maxLongEdge) {
      decoded = decoded.width >= decoded.height
          ? image.copyResize(decoded, width: maxLongEdge)
          : image.copyResize(decoded, height: maxLongEdge);
    }

    final output = File(destPath);
    await output.parent.create(recursive: true);
    await output.writeAsBytes(
      image.encodeJpg(decoded, quality: _kJpegQuality),
      flush: true,
    );
  }
}
