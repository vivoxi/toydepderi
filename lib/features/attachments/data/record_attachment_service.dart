import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/core/services/photo_capture_service.dart';

enum RecordAttachmentKind { image, document }

class RecordAttachmentItem {
  final String id;
  final RecordAttachmentKind kind;
  final String fileName;
  final String filePath;
  final String? mimeType;
  final int fileSize;
  final DateTime createdAt;
  final bool persisted;

  const RecordAttachmentItem({
    required this.id,
    required this.kind,
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.createdAt,
    required this.persisted,
    this.mimeType,
  });

  factory RecordAttachmentItem.fromRow(RecordAttachmentRow row) {
    return RecordAttachmentItem(
      id: row.id,
      kind: RecordAttachmentKind.values.byName(row.kind),
      fileName: row.fileName,
      filePath: row.filePath,
      mimeType: row.mimeType,
      fileSize: row.fileSize,
      createdAt: row.createdAt,
      persisted: true,
    );
  }

  RecordAttachmentItem copyWith({
    String? filePath,
    bool? persisted,
  }) {
    return RecordAttachmentItem(
      id: id,
      kind: kind,
      fileName: fileName,
      filePath: filePath ?? this.filePath,
      mimeType: mimeType,
      fileSize: fileSize,
      createdAt: createdAt,
      persisted: persisted ?? this.persisted,
    );
  }
}

class AttachmentTooLargeException implements Exception {
  const AttachmentTooLargeException();
}

/// Thrown when a picked document cannot be read (the platform handed us no
/// usable file path). Surfaced to the user instead of silently dropping the
/// selection.
class AttachmentPickFailedException implements Exception {
  const AttachmentPickFailedException();
}

class RecordAttachmentService {
  static const int maxFileBytes = 25 * 1024 * 1024;

  final AppDatabase _db;
  final ImagePicker _imagePicker;
  final Future<Directory> Function() _loadTemporaryDirectory;
  final Future<Directory> Function() _loadDocumentsDirectory;

  RecordAttachmentService(
    this._db, {
    ImagePicker? imagePicker,
    Future<Directory> Function()? temporaryDirectoryLoader,
    Future<Directory> Function()? documentsDirectoryLoader,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _loadTemporaryDirectory =
            temporaryDirectoryLoader ?? getTemporaryDirectory,
        _loadDocumentsDirectory =
            documentsDirectoryLoader ?? getApplicationDocumentsDirectory;

  Future<List<RecordAttachmentItem>> load(
    String recordType,
    String recordId,
  ) async {
    final rows = await (_db.select(_db.recordAttachments)
          ..where(
            (row) =>
                row.recordType.equals(recordType) &
                row.recordId.equals(recordId),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .get();
    return rows.map(RecordAttachmentItem.fromRow).toList(growable: false);
  }

  Future<RecordAttachmentItem?> pickImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: PhotoCaptureService.kMaxLongEdge.toDouble(),
      maxHeight: PhotoCaptureService.kMaxLongEdge.toDouble(),
    );
    if (picked == null) return null;

    final id = const Uuid().v4();
    final pendingDir = await _pendingDirectory();
    final target = p.join(pendingDir.path, '$id.jpg');
    await PhotoCaptureService.reencodeJpeg(
      sourcePath: picked.path,
      destPath: target,
    );
    final file = File(target);
    return RecordAttachmentItem(
      id: id,
      kind: RecordAttachmentKind.image,
      fileName:
          '${_safeName(p.basenameWithoutExtension(picked.name), 'photo')}.jpg',
      filePath: target,
      mimeType: 'image/jpeg',
      fileSize: await file.length(),
      createdAt: DateTime.now(),
      persisted: false,
    );
  }

  Future<RecordAttachmentItem?> pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'doc',
        'docx',
        'xls',
        'xlsx',
        'txt',
        'csv',
        'jpg',
        'jpeg',
        'png',
      ],
    );
    if (result == null || result.files.isEmpty) return null;
    final picked = result.files.single;
    return ingestPickedDocument(
      sourcePath: picked.path,
      displayName: picked.name,
    );
  }

  /// Ingests an already-resolved picked document into the pending area.
  ///
  /// Image files (jpg/jpeg/png) are optimized once through the shared
  /// [PhotoCaptureService.reencodeJpeg] — the only ingestion path that still
  /// copies raw image bytes (camera/gallery already optimize in [pickImage]).
  /// PDFs and other documents are copied untouched. A null [sourcePath] is a
  /// hard failure rather than a silent no-op.
  ///
  /// Visible for testing so the optimization/keep-original/failure behavior can
  /// be exercised without driving the platform file picker.
  @visibleForTesting
  Future<RecordAttachmentItem> ingestPickedDocument({
    required String? sourcePath,
    required String displayName,
  }) async {
    if (sourcePath == null) throw const AttachmentPickFailedException();

    final source = File(sourcePath);
    final size = await source.length();
    if (size > maxFileBytes) throw const AttachmentTooLargeException();

    final id = const Uuid().v4();
    final extension = p.extension(displayName).toLowerCase();
    final pendingDir = await _pendingDirectory();
    const imageExtensions = {'.jpg', '.jpeg', '.png'};

    if (imageExtensions.contains(extension)) {
      final optimized = p.join(pendingDir.path, '$id.jpg');
      await PhotoCaptureService.reencodeJpeg(
        sourcePath: sourcePath,
        destPath: optimized,
      );
      final optimizedSize = await File(optimized).length();
      if (optimizedSize < size) {
        return RecordAttachmentItem(
          id: id,
          kind: RecordAttachmentKind.image,
          fileName:
              '${_safeName(p.basenameWithoutExtension(displayName), 'photo')}.jpg',
          filePath: optimized,
          mimeType: 'image/jpeg',
          fileSize: optimizedSize,
          createdAt: DateTime.now(),
          persisted: false,
        );
      }
      // Optimized output is not smaller — keep the original file as-is.
      await _deleteFile(optimized);
      final original = p.join(pendingDir.path, '$id$extension');
      await source.copy(original);
      return RecordAttachmentItem(
        id: id,
        kind: RecordAttachmentKind.image,
        fileName: _safeName(displayName, 'photo'),
        filePath: original,
        mimeType: _mimeType(extension),
        fileSize: size,
        createdAt: DateTime.now(),
        persisted: false,
      );
    }

    final target = p.join(pendingDir.path, '$id$extension');
    await source.copy(target);
    return RecordAttachmentItem(
      id: id,
      kind: RecordAttachmentKind.document,
      fileName: _safeName(displayName, 'document'),
      filePath: target,
      mimeType: _mimeType(extension),
      fileSize: size,
      createdAt: DateTime.now(),
      persisted: false,
    );
  }

  Future<List<RecordAttachmentItem>> save({
    required String recordType,
    required String recordId,
    required List<RecordAttachmentItem> items,
    required List<RecordAttachmentItem> removed,
  }) async {
    final newItems = items.where((item) => !item.persisted).toList();
    final copied = <RecordAttachmentItem>[];
    try {
      for (final item in newItems) {
        final directory = await _recordDirectory(recordType, recordId);
        final extension = p.extension(item.filePath).toLowerCase();
        final target = p.join(directory.path, '${item.id}$extension');
        await File(item.filePath).copy(target);
        copied.add(item.copyWith(filePath: target, persisted: true));
      }

      await _db.transaction(() async {
        for (final item in removed.where((item) => item.persisted)) {
          await (_db.delete(_db.recordAttachments)
                ..where((row) => row.id.equals(item.id)))
              .go();
        }
        for (final item in copied) {
          await _db.into(_db.recordAttachments).insert(
                RecordAttachmentsCompanion.insert(
                  id: item.id,
                  recordType: recordType,
                  recordId: recordId,
                  kind: item.kind.name,
                  fileName: item.fileName,
                  filePath: item.filePath,
                  mimeType: Value(item.mimeType),
                  fileSize: item.fileSize,
                  createdAt: item.createdAt,
                ),
              );
        }
      });
    } catch (_) {
      for (final item in copied) {
        await _deleteFile(item.filePath);
      }
      rethrow;
    }

    for (final item in removed.where((item) => item.persisted)) {
      await _deleteFile(item.filePath);
    }
    for (final item in newItems) {
      await _deleteFile(item.filePath);
    }

    final persistedById = {for (final item in copied) item.id: item};
    return [
      for (final item in items) persistedById[item.id] ?? item,
    ];
  }

  Future<void> discardPending(Iterable<RecordAttachmentItem> items) async {
    for (final item in items.where((item) => !item.persisted)) {
      await _deleteFile(item.filePath);
    }
  }

  Future<void> deleteForRecord(String recordType, String recordId) async {
    final items = await load(recordType, recordId);
    await (_db.delete(_db.recordAttachments)
          ..where(
            (row) =>
                row.recordType.equals(recordType) &
                row.recordId.equals(recordId),
          ))
        .go();
    for (final item in items) {
      await _deleteFile(item.filePath);
    }
  }

  Future<Directory> _pendingDirectory() async {
    final base = await _loadTemporaryDirectory();
    final dir = Directory(p.join(base.path, 'record_attachments_pending'));
    await dir.create(recursive: true);
    return dir;
  }

  Future<Directory> _recordDirectory(
    String recordType,
    String recordId,
  ) async {
    final base = await _loadDocumentsDirectory();
    final dir = Directory(
      p.join(base.path, 'record_attachments', recordType, recordId),
    );
    await dir.create(recursive: true);
    return dir;
  }

  Future<void> _deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  String _safeName(String value, String fallback) {
    final sanitized = value
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ');
    return sanitized.isEmpty ? fallback : sanitized;
  }

  String? _mimeType(String extension) {
    return switch (extension) {
      '.pdf' => 'application/pdf',
      '.doc' => 'application/msword',
      '.docx' =>
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      '.xls' => 'application/vnd.ms-excel',
      '.xlsx' =>
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      '.txt' => 'text/plain',
      '.csv' => 'text/csv',
      '.jpg' || '.jpeg' => 'image/jpeg',
      '.png' => 'image/png',
      _ => null,
    };
  }
}

class RecordAttachmentController extends ChangeNotifier {
  final RecordAttachmentService service;
  final List<RecordAttachmentItem> _items = [];
  final List<RecordAttachmentItem> _removed = [];
  bool _busy = false;
  bool _loaded = false;
  bool _disposed = false;

  RecordAttachmentController(this.service);

  List<RecordAttachmentItem> get items => List.unmodifiable(_items);
  bool get busy => _busy;
  bool get hasChanges =>
      _removed.isNotEmpty || _items.any((item) => !item.persisted);

  Future<void> load(String recordType, String recordId) async {
    if (_loaded) return;
    _loaded = true;
    _items
      ..clear()
      ..addAll(await service.load(recordType, recordId));
    _notify();
  }

  Future<void> addImage(ImageSource source) async {
    await _run(() async {
      final item = await service.pickImage(source);
      if (item != null) _items.add(item);
    });
  }

  Future<void> addDocument() async {
    await _run(() async {
      final item = await service.pickDocument();
      if (item != null) _items.add(item);
    });
  }

  Future<void> remove(RecordAttachmentItem item) async {
    _items.removeWhere((candidate) => candidate.id == item.id);
    if (item.persisted) {
      _removed.add(item);
    } else {
      await service.discardPending([item]);
    }
    _notify();
  }

  Future<void> save(String recordType, String recordId) async {
    final currentItems = List<RecordAttachmentItem>.of(_items);
    final savedItems = await service.save(
      recordType: recordType,
      recordId: recordId,
      items: currentItems,
      removed: _removed,
    );
    _items
      ..clear()
      ..addAll(savedItems);
    _removed.clear();
    _notify();
  }

  Future<void> discardPending() => service.discardPending(_items);

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    _notify();
    try {
      await action();
    } finally {
      _busy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(discardPending());
    super.dispose();
  }
}
