import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';
import 'package:toy_depderi/features/entries/domain/settlement_type.dart';

Entry entryRowToEntry(EntryRow row) {
  return Entry(
    id: row.id,
    contactId: row.contactId,
    entryType: EntryType.values.byName(row.entryType),
    amount: row.amount,
    currency: row.currency,
    rate: row.rate,
    amountTmt: row.amountTmt,
    amountUsd: row.amountUsd,
    settlementType: SettlementType.values.byName(row.settlementType),
    entryDate: row.entryDate,
    dueDate: row.dueDate,
    note: row.note,
    status: EntryStatus.values.byName(row.status),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
