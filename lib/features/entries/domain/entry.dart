import 'package:freezed_annotation/freezed_annotation.dart';
import 'entry_type.dart';
import 'entry_status.dart';
import 'settlement_type.dart';

part 'entry.freezed.dart';

@freezed
class Entry with _$Entry {
  const factory Entry({
    required String id,
    String? contactId,
    required EntryType entryType,
    required int amount,
    required String currency,
    required double rate,
    required int amountTmt,
    required int amountUsd,
    required SettlementType settlementType,
    required DateTime entryDate,
    DateTime? dueDate,
    required EntryStatus status,
    String? note,
    @Default(false) bool isDeleted,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Entry;
}
