import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/entries/domain/entry_status.dart';
import 'package:toy_depderi/features/entries/domain/entry_type.dart';

class ContactBalanceTotals {
  final String contactId;
  final int receivable;
  final int payable;

  const ContactBalanceTotals({
    required this.contactId,
    required this.receivable,
    required this.payable,
  });
}

abstract class EntriesRepository {
  Stream<List<Entry>> watchAll();
  Stream<List<Entry>> watchByContact(String contactId);
  Stream<List<Entry>> watchDeleted();
  Stream<int> watchDashboardTotal({
    required EntryType entryType,
    required String displayCurrency,
  });
  Stream<List<ContactBalanceTotals>> watchContactBalanceTotals(
    String displayCurrency,
  );
  Future<List<Entry>> getOpenByContact(String contactId);
  Future<void> upsert(Entry entry);
  Future<void> updateStatus(String id, EntryStatus status);
  Future<void> softDelete(String id);
  Future<void> restore(String id);
  Future<void> permanentDelete(String id);
}
