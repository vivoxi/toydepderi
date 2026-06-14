import 'package:toy_depderi/features/contacts/domain/contact.dart';

abstract class ContactsRepository {
  Stream<List<Contact>> watchAll({bool favoritesFirst = true});
  Stream<List<Contact>> watchDeleted();
  Stream<Contact?> watchById(String id);
  Future<Contact?> getById(String id);
  Future<void> upsert(Contact contact);
  Future<void> softDelete(String id);
  Future<void> restore(String id);
  Future<void> permanentDelete(String id);
}
