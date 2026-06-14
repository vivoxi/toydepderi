import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/entries/domain/entry.dart';

/// All contacts, favorites first — used for the contact picker dropdown.
final allContactsProvider = StreamProvider<List<Contact>>((ref) {
  return ref.watch(contactsDaoProvider).watchAll();
});

/// Entries stream for a specific contact — used in contact detail screens.
final entriesByContactProvider =
    StreamProvider.family<List<Entry>, String>((ref, contactId) {
  return ref.watch(entriesDaoProvider).watchByContact(contactId);
});
