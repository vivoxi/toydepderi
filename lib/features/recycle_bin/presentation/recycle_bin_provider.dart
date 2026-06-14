import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';
import 'package:toy_depderi/features/expenses/domain/expense.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';

final deletedContactsProvider = StreamProvider<List<Contact>>((ref) {
  return ref.watch(contactsDaoProvider).watchDeleted();
});

final deletedEntriesProvider = StreamProvider<List<Entry>>((ref) {
  return ref.watch(entriesDaoProvider).watchDeleted();
});

final deletedPaymentsProvider = StreamProvider<List<Payment>>((ref) {
  return ref.watch(paymentsDaoProvider).watchDeleted();
});

final deletedExpensesProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expensesDaoProvider).watchDeleted();
});
