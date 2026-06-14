import 'dart:convert';
import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:toy_depderi/core/database/app_database.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

class BackupVersionException implements Exception {
  final String message;
  const BackupVersionException(this.message);
  @override
  String toString() => 'BackupVersionException: $message';
}

class BackupParseException implements Exception {
  final String message;
  const BackupParseException(this.message);
  @override
  String toString() => 'BackupParseException: $message';
}

/// Thrown when the total size of attachment files would exceed the configured
/// backup limit. Surfaced to the user so they can prune before exporting.
class BackupSizeExceededException implements Exception {
  final int totalBytes;
  final int limitBytes;
  const BackupSizeExceededException(this.totalBytes, this.limitBytes);
  @override
  String toString() =>
      'BackupSizeExceededException: $totalBytes bytes exceeds $limitBytes';
}

/// A non-destructive summary of a backup file, shown to the user before the
/// irreversible [BackupService.importJson] replaces all local data
/// (ROADMAP §1.3 restore/import preview — a hard dependency for shipping
/// expense backup). Produced by [BackupService.previewFromJson], which runs
/// the same validation as the real import so the preview can never disagree
/// with what the import will accept.
class BackupPreview {
  final int schemaVersion;
  final String? appVersion;
  final DateTime? exportedAt;
  final int contacts;
  final int entries;
  final int payments;
  final int expenses;
  final int creditBalances;

  const BackupPreview({
    required this.schemaVersion,
    required this.appVersion,
    required this.exportedAt,
    required this.contacts,
    required this.entries,
    required this.payments,
    required this.expenses,
    required this.creditBalances,
  });
}

class BackupService {
  final AppDatabase _db;
  final String? _appVersion;
  final Future<String> Function() _loadAppVersion;
  final Future<Directory> Function() _loadDocumentsDirectory;
  final Future<Directory> Function() _loadTemporaryDirectory;

  // v3 adds the `cascade_deleted` flag on entries/payments so a contact's
  // cascade-deleted ledger survives a backup round-trip. v1/v2 backups lacked
  // it and import with `cascade_deleted=false` (the safe default). v1/v2 money
  // was already integer minor units (cents/tiin) and is imported as-is; there
  // is no safe way to auto-detect a hypothetical pre-cents (double) export, so
  // we deliberately do not multiply on import. Bumping this makes older builds
  // reject newer backups (v3 imported on a v2 build → BackupVersionException).
  // v4 adds `expenses` and `expense_categories` tables so custom expense
  // categories survive a backup round-trip. v3 backups lack these keys and
  // import with empty lists (the safe default). Bumping to v4 allows older
  // builds to reject newer backups if needed.
  // v5 adds the `cash_adjustments` table (Kassa) plus the `kassa_enabled` /
  // `opening_cash_tmt` settings. Older (v4) backups lack these and import with
  // safe defaults (empty adjustments, kassa enabled, opening 0).
  // v6 adds `quick_captures` metadata. Older backups lack this key and import
  // with an empty capture inbox. Quick-capture media binaries are excluded.
  // v7 adds record attachments. Manual backups are now `.zip` archives whose
  // `data.json` carries attachment *metadata* (with a `zip_path`) while the raw
  // files live under `attachments/` in the archive — never base64 in JSON.
  // The legacy `.json` path (used by CloudBackupService and old exports) stays
  // data-only: it carries attachment metadata but no file bytes, so cloud
  // restore simply omits attachments until full cloud sync ships. Old v7 JSON
  // backups that embedded `data_base64` still restore via [_restoreAttachment].
  static const kBackupSchemaVersion = 7;

  /// Total attachment bytes a manual ZIP backup may contain before it is
  /// refused with [BackupSizeExceededException].
  static const kMaxBackupAttachmentBytes = 200 * 1024 * 1024;

  BackupService(
    this._db, {
    String? appVersion,
    Future<String> Function()? appVersionLoader,
    Future<Directory> Function()? documentsDirectoryLoader,
    Future<Directory> Function()? temporaryDirectoryLoader,
  })  : _appVersion = appVersion,
        _loadAppVersion = appVersionLoader ?? _loadPackageInfoVersion,
        _loadDocumentsDirectory =
            documentsDirectoryLoader ?? getApplicationDocumentsDirectory,
        _loadTemporaryDirectory =
            temporaryDirectoryLoader ?? getTemporaryDirectory;

  // ── Export ──────────────────────────────────────────────────────────────────

  /// Builds a full manual backup as a `.zip` (data.json + manifest.json + raw
  /// attachment files) and hands it to the share sheet.
  Future<void> export() async {
    final zip = await buildZipFile();
    await Share.shareXFiles([XFile(zip.path)], text: 'Toý depderi backup');
  }

  /// Builds the `.zip` backup on disk and returns the file. Attachment files
  /// are streamed into the archive one at a time ([ZipFileEncoder.addFile]) so
  /// the whole backup is never held in memory. Throws
  /// [BackupSizeExceededException] when attachments exceed
  /// [kMaxBackupAttachmentBytes].
  Future<File> buildZipFile() async {
    final attachmentRows = await _db.select(_db.recordAttachments).get();

    // Size guard — only count files that actually exist on disk.
    var totalBytes = 0;
    final presentRows = <RecordAttachmentRow>[];
    for (final row in attachmentRows) {
      final file = File(row.filePath);
      if (!await file.exists()) continue;
      totalBytes += await file.length();
      presentRows.add(row);
    }
    if (totalBytes > kMaxBackupAttachmentBytes) {
      throw BackupSizeExceededException(totalBytes, kMaxBackupAttachmentBytes);
    }

    final tmp = await _loadTemporaryDirectory();
    final ts = _fileTimestamp();
    final workDir = Directory(p.join(tmp.path, 'hasap_backup_$ts'));
    await workDir.create(recursive: true);

    try {
      final dataJson = await _buildEnvelopeJson(
        attachmentRows: presentRows,
        withZipPaths: true,
      );
      final dataFile = File(p.join(workDir.path, 'data.json'));
      await dataFile.writeAsString(dataJson, encoding: utf8);

      final manifest = jsonEncode({
        'format': 'hasap_depderi_backup',
        'format_version': 1,
        'schema_version': kBackupSchemaVersion,
        'app_version': await _resolveAppVersion(),
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'attachment_count': presentRows.length,
      });
      final manifestFile = File(p.join(workDir.path, 'manifest.json'));
      await manifestFile.writeAsString(manifest, encoding: utf8);

      final zipPath = p.join(tmp.path, 'hasap_depderi_backup_$ts.zip');
      final encoder = ZipFileEncoder();
      encoder.create(zipPath);
      try {
        await encoder.addFile(manifestFile, 'manifest.json');
        await encoder.addFile(dataFile, 'data.json');
        for (final row in presentRows) {
          await encoder.addFile(File(row.filePath), _zipEntryPath(row));
        }
      } finally {
        await encoder.close();
      }
      return File(zipPath);
    } finally {
      if (await workDir.exists()) await workDir.delete(recursive: true);
    }
  }

  String _zipEntryPath(RecordAttachmentRow row) {
    final ext = p.extension(row.filePath);
    return 'attachments/${row.recordType}/${row.recordId}/${row.id}$ext';
  }

  String _fileTimestamp() => DateTime.now()
      .toUtc()
      .toIso8601String()
      .replaceAll(':', '-')
      .replaceAll('.', '-');

  // ── Import ──────────────────────────────────────────────────────────────────

  /// Picks a backup file (`.zip` or legacy `.json`) and returns its path, or
  /// null if the user cancelled.
  Future<String?> pickBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip', 'json'],
    );
    if (result == null || result.files.isEmpty) return null;
    return result.files.single.path;
  }

  /// Detects the backup format and previews it without touching the database.
  Future<BackupPreview> previewFromFile(String path) async {
    return previewFromJson(await _readEnvelopeJson(path));
  }

  /// Detects the backup format and imports it, replacing all local data.
  Future<void> importFromFile(String path) async {
    if (await _isZipFile(File(path))) {
      await importZip(path);
    } else {
      await importJson(await File(path).readAsString());
    }
  }

  static const _zipMagic = [0x50, 0x4B, 0x03, 0x04];

  Future<bool> _isZipFile(File file) async {
    final raf = await file.open();
    try {
      final header = await raf.read(4);
      if (header.length < 4) return false;
      for (var i = 0; i < 4; i++) {
        if (header[i] != _zipMagic[i]) return false;
      }
      return true;
    } finally {
      await raf.close();
    }
  }

  /// Returns the `data.json` envelope string for either a `.zip` or a legacy
  /// `.json` backup, so preview/import share one validation path.
  Future<String> _readEnvelopeJson(String path) async {
    final file = File(path);
    if (await _isZipFile(file)) {
      return _readZipDataJson(path);
    }
    return file.readAsString();
  }

  Future<String> _readZipDataJson(String zipPath) async {
    final input = InputFileStream(zipPath);
    try {
      final archive = ZipDecoder().decodeBuffer(input);
      final entry = archive.findFile('data.json');
      if (entry == null) {
        throw const BackupParseException('Backup archive missing data.json');
      }
      return utf8.decode(entry.content as List<int>);
    } finally {
      await input.close();
    }
  }

  /// Decodes and validates a backup envelope without touching the database.
  /// Single source of truth for the rules both [previewFromJson] and
  /// [importJson] enforce, so the preview can never accept a backup the import
  /// would reject (or vice versa).
  ///
  /// Throws [BackupParseException] if the JSON is malformed or the checksum
  /// mismatches; [BackupVersionException] if the backup is newer than this app.
  Map<String, dynamic> _decodeValidatedEnvelope(String jsonStr) {
    final Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      throw const BackupParseException('Invalid JSON format');
    }

    final version = envelope['schema_version'] as int?;
    if (version == null || version > kBackupSchemaVersion) {
      throw BackupVersionException(
          'Backup schema v$version is newer than app supports (v$kBackupSchemaVersion)');
    }

    final data = (envelope['data'] as Map<String, dynamic>?) ?? {};
    final checksum = envelope['checksum_sha256'] as String?;
    if (checksum != null && checksum != _checksumData(data)) {
      throw const BackupParseException('Backup checksum mismatch');
    }

    return envelope;
  }

  /// Validates [jsonStr] and returns a non-destructive [BackupPreview] for the
  /// restore confirmation screen. Does NOT modify the database. Throws the same
  /// [BackupParseException] / [BackupVersionException] as [importJson], so a
  /// backup that previews cleanly is guaranteed to import.
  BackupPreview previewFromJson(String jsonStr) {
    final envelope = _decodeValidatedEnvelope(jsonStr);
    final data = (envelope['data'] as Map<String, dynamic>?) ?? {};
    return BackupPreview(
      schemaVersion: envelope['schema_version'] as int,
      appVersion: envelope['app_version'] as String?,
      exportedAt: DateTime.tryParse(envelope['exported_at'] as String? ?? ''),
      contacts: _list(data, 'contacts').length,
      entries: _list(data, 'entries').length,
      payments: _list(data, 'payments').length,
      expenses: _list(data, 'expenses').length,
      creditBalances: _list(data, 'credit_balances').length,
    );
  }

  /// Imports data from [jsonStr].
  /// Throws [BackupVersionException] if the backup is too new.
  /// Throws [BackupParseException] if the JSON is malformed.
  Future<void> importJson(String jsonStr) async {
    final envelope = _decodeValidatedEnvelope(jsonStr);
    final data = (envelope['data'] as Map<String, dynamic>?) ?? {};
    final attachmentData = _list(data, 'record_attachments');
    final oldAttachmentRows = await _db.select(_db.recordAttachments).get();
    final Directory? importRoot = attachmentData.isEmpty
        ? null
        : Directory(
            p.join(
              (await _loadDocumentsDirectory()).path,
              'record_attachments',
              'import_${DateTime.now().microsecondsSinceEpoch}',
            ),
          );
    final importedPaths = <String>[];

    try {
      await _db.transaction(() async {
        await _clearAllTables();
        await _insertCoreTables(data);
        // Legacy JSON backups may embed `data_base64`; modern data-only JSON
        // (cloud) carries metadata without bytes and is skipped here.
        for (final m in attachmentData) {
          final companion =
              await _restoreAttachment(m, importRoot!, importedPaths);
          if (companion != null) {
            await _db
                .into(_db.recordAttachments)
                .insertOnConflictUpdate(companion);
          }
        }
        await _insertSettings(data);
      });
    } catch (_) {
      await _deletePaths(importedPaths);
      rethrow;
    }

    await _deleteSupersededAttachments(oldAttachmentRows, importedPaths);
  }

  /// Imports a `.zip` backup. Attachment files are extracted to a temp area
  /// *before* the DB transaction so the transaction only inserts rows and stays
  /// short. On failure every extracted file and the temp dir are removed.
  Future<void> importZip(String zipPath) async {
    final envelopeJson = await _readZipDataJson(zipPath);
    final envelope = _decodeValidatedEnvelope(envelopeJson);
    final data = (envelope['data'] as Map<String, dynamic>?) ?? {};
    final attachmentData = _list(data, 'record_attachments');
    final oldAttachmentRows = await _db.select(_db.recordAttachments).get();

    final importRoot = Directory(
      p.join(
        (await _loadDocumentsDirectory()).path,
        'record_attachments',
        'import_${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    final extractedById = <String, String>{};
    final importedPaths = <String>[];

    try {
      if (attachmentData.isNotEmpty) {
        await _extractZipAttachments(
          zipPath,
          importRoot,
          extractedById,
          importedPaths,
        );
      }

      await _db.transaction(() async {
        await _clearAllTables();
        await _insertCoreTables(data);
        for (final m in attachmentData) {
          final id = m['id'] as String?;
          final extractedPath = id == null ? null : extractedById[id];
          // A row whose file is absent from the archive is skipped, never
          // restored as a dangling reference.
          if (extractedPath == null) continue;
          await _db
              .into(_db.recordAttachments)
              .insertOnConflictUpdate(_attachmentCompanionFromMeta(
                m,
                extractedPath,
              ));
        }
        await _insertSettings(data);
      });
    } catch (_) {
      await _deletePaths(importedPaths);
      if (await importRoot.exists()) {
        await importRoot.delete(recursive: true);
      }
      rethrow;
    }

    await _deleteSupersededAttachments(oldAttachmentRows, importedPaths);
  }

  // ── Internal helpers ─────────────────────────────────────────────────────────

  /// Permanently erases all of the user's local ledger data from this device —
  /// every record and its attachment files. Expense-category presets and app
  /// settings are kept so the app remains a usable empty ledger. Used by the
  /// "delete account → also erase this phone" flow.
  Future<void> wipeLocalData() async {
    // Delete attachment files first, while the rows still point at them.
    final attachments = await _db.select(_db.recordAttachments).get();
    for (final row in attachments) {
      final file = File(row.filePath);
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Best-effort: a missing/locked file must not abort the wipe.
      }
    }

    // Clear user-data tables in FK order (children → parents). Keep
    // expense_categories (presets) and app_settings (locale/currency/etc.).
    await _db.transaction(() async {
      await _db.delete(_db.recordAttachments).go();
      await _db.delete(_db.paymentAllocations).go();
      await _db.delete(_db.creditBalances).go();
      await _db.delete(_db.payments).go();
      await _db.delete(_db.entries).go();
      await _db.delete(_db.expenses).go();
      await _db.delete(_db.cashAdjustments).go();
      await _db.delete(_db.quickCaptures).go();
      await _db.delete(_db.contacts).go();
    });
  }

  Future<void> _clearAllTables() async {
    // Clear in FK order (children → parents)
    await _db.delete(_db.recordAttachments).go();
    await _db.delete(_db.paymentAllocations).go();
    await _db.delete(_db.creditBalances).go();
    await _db.delete(_db.payments).go();
    await _db.delete(_db.entries).go();
    await _db.delete(_db.expenses).go();
    await _db.delete(_db.cashAdjustments).go();
    await _db.delete(_db.quickCaptures).go();
    await _db.delete(_db.contacts).go();
    await _db.delete(_db.expenseCategories).go();
  }

  Future<void> _insertCoreTables(Map<String, dynamic> data) async {
    // Re-insert in FK order (parents → children)
    for (final m in _list(data, 'expense_categories')) {
      await _db
          .into(_db.expenseCategories)
          .insertOnConflictUpdate(_expenseCategoryCompanion(m));
    }
    for (final m in _list(data, 'contacts')) {
      await _db.into(_db.contacts).insertOnConflictUpdate(_contactCompanion(m));
    }
    for (final m in _list(data, 'entries')) {
      await _db.into(_db.entries).insertOnConflictUpdate(_entryCompanion(m));
    }
    for (final m in _list(data, 'expenses')) {
      await _db.into(_db.expenses).insertOnConflictUpdate(_expenseCompanion(m));
    }
    for (final m in _list(data, 'payments')) {
      await _db.into(_db.payments).insertOnConflictUpdate(_paymentCompanion(m));
    }
    for (final m in _list(data, 'payment_allocations')) {
      await _db
          .into(_db.paymentAllocations)
          .insertOnConflictUpdate(_allocationCompanion(m));
    }
    for (final m in _list(data, 'credit_balances')) {
      await _db
          .into(_db.creditBalances)
          .insertOnConflictUpdate(_creditBalanceCompanion(m));
    }
    for (final m in _list(data, 'cash_adjustments')) {
      await _db
          .into(_db.cashAdjustments)
          .insertOnConflictUpdate(_cashAdjustmentCompanion(m));
    }
    for (final m in _list(data, 'quick_captures')) {
      await _db
          .into(_db.quickCaptures)
          .insertOnConflictUpdate(_quickCaptureCompanion(m));
    }
  }

  Future<void> _insertSettings(Map<String, dynamic> data) async {
    // Settings — upsert single row only; license_state excluded intentionally
    final settingsList = _list(data, 'app_settings');
    if (settingsList.isNotEmpty) {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(_settingsCompanion(settingsList.first));
    }
  }

  /// Streams attachment entries out of [zipPath] into [importRoot], rejecting
  /// any entry whose resolved path would escape [importRoot] (zip-slip).
  Future<void> _extractZipAttachments(
    String zipPath,
    Directory importRoot,
    Map<String, String> extractedById,
    List<String> importedPaths,
  ) async {
    final input = InputFileStream(zipPath);
    try {
      final archive = ZipDecoder().decodeBuffer(input);
      final rootPath = p.normalize(importRoot.absolute.path);
      for (final entry in archive.files) {
        if (!entry.isFile) continue;
        final name = entry.name;
        if (!name.startsWith('attachments/')) continue;
        _assertSafeEntryName(name);
        final relative = name.substring('attachments/'.length);
        final outPath = p.normalize(p.join(importRoot.path, relative));
        if (!p.isWithin(rootPath, p.normalize(File(outPath).absolute.path))) {
          throw BackupParseException('Unsafe zip entry path: $name');
        }
        final out = OutputFileStream(outPath);
        try {
          entry.writeContent(out);
        } finally {
          await out.close();
        }
        extractedById[p.basenameWithoutExtension(relative)] = outPath;
        importedPaths.add(outPath);
      }
    } finally {
      await input.close();
    }
  }

  void _assertSafeEntryName(String name) {
    if (name.startsWith('/') ||
        name.startsWith('\\') ||
        name.contains('..') ||
        RegExp(r'^[a-zA-Z]:').hasMatch(name)) {
      throw BackupParseException('Unsafe zip entry: $name');
    }
  }

  Future<void> _deletePaths(Iterable<String> paths) async {
    for (final path in paths) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> _deleteSupersededAttachments(
    List<RecordAttachmentRow> oldRows,
    List<String> importedPaths,
  ) async {
    final importedSet = importedPaths.toSet();
    for (final row in oldRows) {
      if (importedSet.contains(row.filePath)) continue;
      final file = File(row.filePath);
      if (await file.exists()) await file.delete();
    }
  }

  /// Data-only JSON backup (no attachment file bytes). Used by
  /// CloudBackupService and as the legacy export format. Attachment metadata is
  /// included but its files are not — cloud restore therefore omits attachments
  /// until full cloud sync ships.
  Future<String> buildJsonString() async {
    final attachmentRows = await _db.select(_db.recordAttachments).get();
    return _buildEnvelopeJson(
      attachmentRows: attachmentRows,
      withZipPaths: false,
    );
  }

  /// Shared backup-envelope builder. When [withZipPaths] is true the attachment
  /// metadata references its `zip_path` inside the archive (manual ZIP backup);
  /// otherwise it is pure metadata (cloud/legacy JSON). Never embeds bytes.
  Future<String> _buildEnvelopeJson({
    required List<RecordAttachmentRow> attachmentRows,
    required bool withZipPaths,
  }) async {
    final contactRows = await _db.select(_db.contacts).get();
    final entryRows = await _db.select(_db.entries).get();
    final paymentRows = await _db.select(_db.payments).get();
    final allocationRows = await _db.select(_db.paymentAllocations).get();
    final creditRows = await _db.select(_db.creditBalances).get();
    final settingsRows = await _db.select(_db.appSettings).get();
    final expenseCategoryRows = await _db.select(_db.expenseCategories).get();
    final expenseRows = await _db.select(_db.expenses).get();
    final cashAdjustmentRows = await _db.select(_db.cashAdjustments).get();
    final quickCaptureRows = await _db.select(_db.quickCaptures).get();
    final attachmentMaps = [
      for (final row in attachmentRows)
        _attachmentMap(row, zipPath: withZipPaths ? _zipEntryPath(row) : null),
    ];
    final data = {
      'contacts': contactRows.map(_contactMap).toList(),
      'entries': entryRows.map(_entryMap).toList(),
      'payments': paymentRows.map(_paymentMap).toList(),
      'payment_allocations': allocationRows.map(_allocationMap).toList(),
      'credit_balances': creditRows.map(_creditBalanceMap).toList(),
      'app_settings': settingsRows.map(_settingsMap).toList(),
      'expense_categories':
          expenseCategoryRows.map(_expenseCategoryMap).toList(),
      'expenses': expenseRows.map(_expenseMap).toList(),
      'cash_adjustments': cashAdjustmentRows.map(_cashAdjustmentMap).toList(),
      'quick_captures': quickCaptureRows.map(_quickCaptureMap).toList(),
      'record_attachments': attachmentMaps,
    };

    return jsonEncode({
      'schema_version': kBackupSchemaVersion,
      'app_version': await _resolveAppVersion(),
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'checksum_sha256': _checksumData(data),
      'data': data,
    });
  }

  Future<String> _resolveAppVersion() async {
    final appVersion = _appVersion;
    if (appVersion != null) {
      return appVersion;
    }
    return _loadAppVersion();
  }

  static Future<String> _loadPackageInfoVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (info.buildNumber.isEmpty) {
      return info.version;
    }
    return '${info.version}+${info.buildNumber}';
  }

  String _checksumData(Map<String, dynamic> data) {
    return sha256.convert(utf8.encode(jsonEncode(data))).toString();
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> data, String key) {
    final raw = data[key];
    if (raw == null) return [];
    return (raw as List).cast<Map<String, dynamic>>();
  }

  // ── Row → Map ─────────────────────────────────────────────────────────────

  Map<String, dynamic> _contactMap(ContactRow r) => {
        'id': r.id,
        'name': r.name,
        'phone': r.phone,
        'type': r.type,
        'note': r.note,
        'is_favorite': r.isFavorite,
        'is_deleted': r.isDeleted,
        'deleted_at': r.deletedAt?.toUtc().toIso8601String(),
        'created_at': r.createdAt.toUtc().toIso8601String(),
        'updated_at': r.updatedAt.toUtc().toIso8601String(),
        'local_updated_at': r.localUpdatedAt.toUtc().toIso8601String(),
      };

  Map<String, dynamic> _entryMap(EntryRow r) => {
        'id': r.id,
        'contact_id': r.contactId,
        'entry_type': r.entryType,
        'amount': r.amount,
        'currency': r.currency,
        'rate': r.rate,
        'amount_tmt': r.amountTmt,
        'amount_usd': r.amountUsd,
        'settlement_type': r.settlementType,
        'entry_date': r.entryDate.toUtc().toIso8601String(),
        'due_date': r.dueDate?.toUtc().toIso8601String(),
        'note': r.note,
        'status': r.status,
        'is_deleted': r.isDeleted,
        'cascade_deleted': r.cascadeDeleted,
        'deleted_at': r.deletedAt?.toUtc().toIso8601String(),
        'created_at': r.createdAt.toUtc().toIso8601String(),
        'updated_at': r.updatedAt.toUtc().toIso8601String(),
        'local_updated_at': r.localUpdatedAt.toUtc().toIso8601String(),
      };

  Map<String, dynamic> _paymentMap(PaymentRow r) => {
        'id': r.id,
        'contact_id': r.contactId,
        'payment_direction': r.paymentDirection,
        'amount': r.amount,
        'currency': r.currency,
        'rate': r.rate,
        'amount_tmt': r.amountTmt,
        'amount_usd': r.amountUsd,
        'method': r.method,
        'payment_date': r.paymentDate.toUtc().toIso8601String(),
        'note': r.note,
        'is_deleted': r.isDeleted,
        'cascade_deleted': r.cascadeDeleted,
        'deleted_at': r.deletedAt?.toUtc().toIso8601String(),
        'created_at': r.createdAt.toUtc().toIso8601String(),
        'updated_at': r.updatedAt.toUtc().toIso8601String(),
        'local_updated_at': r.localUpdatedAt.toUtc().toIso8601String(),
      };

  Map<String, dynamic> _allocationMap(PaymentAllocationRow r) => {
        'id': r.id,
        'payment_id': r.paymentId,
        'entry_id': r.entryId,
        'applied_amount_entry_currency': r.appliedAmountEntryCurrency,
        'applied_amount_tmt': r.appliedAmountTmt,
        'applied_amount_usd': r.appliedAmountUsd,
        'applied_rate': r.appliedRate,
        'created_at': r.createdAt.toUtc().toIso8601String(),
      };

  Map<String, dynamic> _creditBalanceMap(CreditBalanceRow r) => {
        'id': r.id,
        'contact_id': r.contactId,
        'source_payment_id': r.sourcePaymentId,
        'currency': r.currency,
        'rate': r.rate,
        'original_amount': r.originalAmount,
        'remaining_amount': r.remainingAmount,
        'amount_tmt': r.amountTmt,
        'amount_usd': r.amountUsd,
        'credit_type': r.creditType,
        'status': r.status,
        'created_at': r.createdAt.toUtc().toIso8601String(),
        'updated_at': r.updatedAt.toUtc().toIso8601String(),
      };

  Map<String, dynamic> _settingsMap(AppSettingsRow r) => {
        'id': r.id,
        'display_currency': r.displayCurrency,
        'default_currency': r.defaultCurrency,
        'default_rate': r.defaultRate,
        'pin_enabled': r.pinEnabled,
        'auto_apply_credit_balance': r.autoApplyCreditBalance,
        'language': r.language,
        'cloud_enabled': r.cloudEnabled,
        'expenses_enabled': r.expensesEnabled,
        'user_name': r.userName,
        'kassa_enabled': r.kassaEnabled,
        'opening_cash_tmt': r.openingCashTmt,
      };

  Map<String, dynamic> _cashAdjustmentMap(CashAdjustmentRow r) => {
        'id': r.id,
        'direction': r.direction,
        'rate': r.rate,
        'amount_tmt': r.amountTmt,
        'amount_usd': r.amountUsd,
        'adjustment_date': r.adjustmentDate.toUtc().toIso8601String(),
        'note': r.note,
        'is_deleted': r.isDeleted,
        'deleted_at': r.deletedAt?.toUtc().toIso8601String(),
        'created_at': r.createdAt.toUtc().toIso8601String(),
        'updated_at': r.updatedAt.toUtc().toIso8601String(),
      };

  Map<String, dynamic> _quickCaptureMap(QuickCaptureRow r) => {
        'id': r.id,
        'kind': r.kind,
        'file_path': r.filePath,
        'duration_ms': r.durationMs,
        'status': r.status,
        'note': r.note,
        'linked_record_id': r.linkedRecordId,
        'linked_record_type': r.linkedRecordType,
        'is_deleted': r.isDeleted,
        'created_at': r.createdAt.toUtc().toIso8601String(),
        'updated_at': r.updatedAt.toUtc().toIso8601String(),
      };

  /// Attachment *metadata* for a backup envelope. Never embeds file bytes; the
  /// ZIP path includes [zipPath] so restore can locate the archived file.
  Map<String, dynamic> _attachmentMap(
    RecordAttachmentRow row, {
    String? zipPath,
  }) =>
      {
        'id': row.id,
        'record_type': row.recordType,
        'record_id': row.recordId,
        'kind': row.kind,
        'file_name': row.fileName,
        'mime_type': row.mimeType,
        'file_size': row.fileSize,
        'created_at': row.createdAt.toUtc().toIso8601String(),
        if (zipPath != null) 'zip_path': zipPath,
      };

  RecordAttachmentsCompanion _attachmentCompanionFromMeta(
    Map<String, dynamic> m,
    String filePath,
  ) =>
      RecordAttachmentsCompanion.insert(
        id: m['id'] as String,
        recordType: m['record_type'] as String,
        recordId: m['record_id'] as String,
        kind: m['kind'] as String,
        fileName: m['file_name'] as String,
        filePath: filePath,
        mimeType: Value(m['mime_type'] as String?),
        fileSize: (m['file_size'] as num).toInt(),
        createdAt: _requireDate(m['created_at']),
      );

  Map<String, dynamic> _expenseCategoryMap(ExpenseCategoriesRow r) => {
        'id': r.id,
        'preset_key': r.presetKey,
        'custom_name': r.customName,
        'icon_key': r.iconKey,
        'sort_order': r.sortOrder,
        'is_archived': r.isArchived,
        'created_at': r.createdAt.toUtc().toIso8601String(),
        'updated_at': r.updatedAt.toUtc().toIso8601String(),
        'local_updated_at': r.localUpdatedAt.toUtc().toIso8601String(),
      };

  Map<String, dynamic> _expenseMap(ExpensesRow r) => {
        'id': r.id,
        'category_id': r.categoryId,
        'amount': r.amount,
        'currency': r.currency,
        'rate': r.rate,
        'amount_tmt': r.amountTmt,
        'amount_usd': r.amountUsd,
        'method': r.method,
        'paid_from_cash': r.paidFromCash,
        'expense_date': r.expenseDate.toUtc().toIso8601String(),
        'note': r.note,
        'is_deleted': r.isDeleted,
        'deleted_at': r.deletedAt?.toUtc().toIso8601String(),
        'cascade_deleted': r.cascadeDeleted,
        'created_at': r.createdAt.toUtc().toIso8601String(),
        'updated_at': r.updatedAt.toUtc().toIso8601String(),
        'local_updated_at': r.localUpdatedAt.toUtc().toIso8601String(),
      };

  // ── Map → Companion ───────────────────────────────────────────────────────

  DateTime? _parseDate(dynamic v) =>
      v == null ? null : DateTime.parse(v as String);
  DateTime _requireDate(dynamic v) => DateTime.parse(v as String);

  ContactsCompanion _contactCompanion(Map<String, dynamic> m) =>
      ContactsCompanion(
        id: Value(m['id'] as String),
        name: Value(m['name'] as String),
        phone: Value(m['phone'] as String?),
        type: Value(m['type'] as String),
        note: Value(m['note'] as String?),
        isFavorite: Value((m['is_favorite'] as bool?) ?? false),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        deletedAt: Value(_parseDate(m['deleted_at'])),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
        localUpdatedAt:
            Value(_parseDate(m['local_updated_at']) ?? DateTime.now()),
      );

  EntriesCompanion _entryCompanion(Map<String, dynamic> m) => EntriesCompanion(
        id: Value(m['id'] as String),
        contactId: Value(m['contact_id'] as String?),
        entryType: Value(m['entry_type'] as String),
        amount: Value((m['amount'] as num).toInt()),
        currency: Value(m['currency'] as String),
        rate: Value((m['rate'] as num).toDouble()),
        amountTmt: Value((m['amount_tmt'] as num).toInt()),
        amountUsd: Value((m['amount_usd'] as num).toInt()),
        settlementType: Value(m['settlement_type'] as String),
        entryDate: Value(_requireDate(m['entry_date'])),
        dueDate: Value(_parseDate(m['due_date'])),
        note: Value(m['note'] as String?),
        status: Value((m['status'] as String?) ?? 'open'),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        cascadeDeleted: Value((m['cascade_deleted'] as bool?) ?? false),
        deletedAt: Value(_parseDate(m['deleted_at'])),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
        localUpdatedAt:
            Value(_parseDate(m['local_updated_at']) ?? DateTime.now()),
      );

  PaymentsCompanion _paymentCompanion(Map<String, dynamic> m) =>
      PaymentsCompanion(
        id: Value(m['id'] as String),
        contactId: Value(m['contact_id'] as String),
        paymentDirection: Value(m['payment_direction'] as String),
        amount: Value((m['amount'] as num).toInt()),
        currency: Value(m['currency'] as String),
        rate: Value((m['rate'] as num).toDouble()),
        amountTmt: Value((m['amount_tmt'] as num).toInt()),
        amountUsd: Value((m['amount_usd'] as num).toInt()),
        method: Value(m['method'] as String),
        paymentDate: Value(_requireDate(m['payment_date'])),
        note: Value(m['note'] as String?),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        cascadeDeleted: Value((m['cascade_deleted'] as bool?) ?? false),
        deletedAt: Value(_parseDate(m['deleted_at'])),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
        localUpdatedAt:
            Value(_parseDate(m['local_updated_at']) ?? DateTime.now()),
      );

  PaymentAllocationsCompanion _allocationCompanion(Map<String, dynamic> m) =>
      PaymentAllocationsCompanion(
        id: Value(m['id'] as String),
        paymentId: Value(m['payment_id'] as String),
        entryId: Value(m['entry_id'] as String),
        appliedAmountEntryCurrency:
            Value((m['applied_amount_entry_currency'] as num).toInt()),
        appliedAmountTmt: Value((m['applied_amount_tmt'] as num).toInt()),
        appliedAmountUsd: Value((m['applied_amount_usd'] as num).toInt()),
        appliedRate: Value((m['applied_rate'] as num).toDouble()),
        createdAt: Value(_requireDate(m['created_at'])),
      );

  CreditBalancesCompanion _creditBalanceCompanion(Map<String, dynamic> m) =>
      CreditBalancesCompanion(
        id: Value(m['id'] as String),
        contactId: Value(m['contact_id'] as String),
        sourcePaymentId: Value(m['source_payment_id'] as String),
        currency: Value(m['currency'] as String),
        rate: Value((m['rate'] as num).toDouble()),
        originalAmount: Value((m['original_amount'] as num).toInt()),
        remainingAmount: Value((m['remaining_amount'] as num).toInt()),
        amountTmt: Value((m['amount_tmt'] as num).toInt()),
        amountUsd: Value((m['amount_usd'] as num).toInt()),
        creditType: Value(m['credit_type'] as String),
        status: Value((m['status'] as String?) ?? 'open'),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  AppSettingsCompanion _settingsCompanion(Map<String, dynamic> m) =>
      AppSettingsCompanion(
        id: Value(m['id'] as int? ?? 1),
        displayCurrency: Value((m['display_currency'] as String?) ?? 'TMT'),
        defaultCurrency: Value((m['default_currency'] as String?) ?? 'TMT'),
        defaultRate: Value((m['default_rate'] as num?)?.toDouble() ?? 20.0),
        pinEnabled: Value((m['pin_enabled'] as bool?) ?? false),
        autoApplyCreditBalance:
            Value((m['auto_apply_credit_balance'] as bool?) ?? false),
        language: Value((m['language'] as String?) ?? 'tk'),
        cloudEnabled: Value((m['cloud_enabled'] as bool?) ?? false),
        expensesEnabled: Value((m['expenses_enabled'] as bool?) ?? true),
        userName: Value(m['user_name'] as String?),
        kassaEnabled: Value((m['kassa_enabled'] as bool?) ?? true),
        openingCashTmt: Value((m['opening_cash_tmt'] as num?)?.toInt() ?? 0),
      );

  CashAdjustmentsCompanion _cashAdjustmentCompanion(Map<String, dynamic> m) =>
      CashAdjustmentsCompanion(
        id: Value(m['id'] as String),
        direction: Value(m['direction'] as String),
        rate: Value((m['rate'] as num).toDouble()),
        amountTmt: Value((m['amount_tmt'] as num).toInt()),
        amountUsd: Value((m['amount_usd'] as num).toInt()),
        adjustmentDate: Value(_requireDate(m['adjustment_date'])),
        note: Value(m['note'] as String?),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        deletedAt: Value(_parseDate(m['deleted_at'])),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  QuickCapturesCompanion _quickCaptureCompanion(Map<String, dynamic> m) =>
      QuickCapturesCompanion(
        id: Value(m['id'] as String),
        kind: Value(m['kind'] as String),
        filePath: Value(m['file_path'] as String),
        durationMs: Value((m['duration_ms'] as num?)?.toInt()),
        status: Value((m['status'] as String?) ?? 'pending'),
        note: Value(m['note'] as String?),
        linkedRecordId: Value(m['linked_record_id'] as String?),
        linkedRecordType: Value(m['linked_record_type'] as String?),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
      );

  Future<RecordAttachmentsCompanion?> _restoreAttachment(
    Map<String, dynamic> map,
    Directory importRoot,
    List<String> importedPaths,
  ) async {
    final encoded = map['data_base64'] as String?;
    if (encoded == null) return null;
    final id = map['id'] as String;
    final recordType = map['record_type'] as String;
    final recordId = map['record_id'] as String;
    final extension = p.extension(map['file_name'] as String).toLowerCase();
    final directory = Directory(p.join(importRoot.path, recordType, recordId));
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, '$id$extension'));
    await file.writeAsBytes(base64Decode(encoded), flush: true);
    importedPaths.add(file.path);
    return RecordAttachmentsCompanion.insert(
      id: id,
      recordType: recordType,
      recordId: recordId,
      kind: map['kind'] as String,
      fileName: map['file_name'] as String,
      filePath: file.path,
      mimeType: Value(map['mime_type'] as String?),
      fileSize: (map['file_size'] as num).toInt(),
      createdAt: _requireDate(map['created_at']),
    );
  }

  ExpenseCategoriesCompanion _expenseCategoryCompanion(
          Map<String, dynamic> m) =>
      ExpenseCategoriesCompanion(
        id: Value(m['id'] as String),
        presetKey: Value(m['preset_key'] as String?),
        customName: Value(m['custom_name'] as String?),
        iconKey: Value(m['icon_key'] as String?),
        sortOrder: Value((m['sort_order'] as int?) ?? 0),
        isArchived: Value((m['is_archived'] as bool?) ?? false),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
        localUpdatedAt:
            Value(_parseDate(m['local_updated_at']) ?? DateTime.now()),
      );

  ExpensesCompanion _expenseCompanion(Map<String, dynamic> m) =>
      ExpensesCompanion(
        id: Value(m['id'] as String),
        categoryId: Value(m['category_id'] as String),
        amount: Value((m['amount'] as num).toInt()),
        currency: Value(m['currency'] as String),
        rate: Value((m['rate'] as num).toDouble()),
        amountTmt: Value((m['amount_tmt'] as num).toInt()),
        amountUsd: Value((m['amount_usd'] as num).toInt()),
        method: Value((m['method'] as String?) ?? 'cash'),
        paidFromCash: Value((m['paid_from_cash'] as bool?) ?? true),
        expenseDate: Value(_requireDate(m['expense_date'])),
        note: Value(m['note'] as String?),
        isDeleted: Value((m['is_deleted'] as bool?) ?? false),
        deletedAt: Value(_parseDate(m['deleted_at'])),
        cascadeDeleted: Value((m['cascade_deleted'] as bool?) ?? false),
        createdAt: Value(_requireDate(m['created_at'])),
        updatedAt: Value(_requireDate(m['updated_at'])),
        localUpdatedAt:
            Value(_parseDate(m['local_updated_at']) ?? DateTime.now()),
      );
}
