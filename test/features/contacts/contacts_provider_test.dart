import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/domain/contact_type.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';

void main() {
  group('filteredContactsProvider', () {
    final now = DateTime(2026, 3, 22);
    final contacts = [
      Contact(
        id: 'customer',
        name: 'Customer',
        type: ContactType.customer,
        createdAt: now,
        updatedAt: now,
      ),
      Contact(
        id: 'supplier',
        name: 'Supplier',
        type: ContactType.supplier,
        createdAt: now,
        updatedAt: now,
      ),
      Contact(
        id: 'both',
        name: 'Both',
        type: ContactType.both,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    test('customer filter includes both-type contacts', () async {
      final container = ProviderContainer(
        overrides: [
          allContactsWatchProvider.overrideWith(
            (ref) => Stream.value(contacts),
          ),
          contactFilterProvider.overrideWith((ref) => ContactFilter.customer),
          contactSearchQueryProvider.overrideWith((ref) => ''),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allContactsWatchProvider.future);
      final result = container.read(filteredContactsProvider);

      expect(
        result.map((contact) => contact.id).toList(),
        ['customer', 'both'],
      );
    });

    test('supplier filter includes both-type contacts', () async {
      final container = ProviderContainer(
        overrides: [
          allContactsWatchProvider.overrideWith(
            (ref) => Stream.value(contacts),
          ),
          contactFilterProvider.overrideWith((ref) => ContactFilter.supplier),
          contactSearchQueryProvider.overrideWith((ref) => ''),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allContactsWatchProvider.future);
      final result = container.read(filteredContactsProvider);

      expect(
        result.map((contact) => contact.id).toList(),
        ['supplier', 'both'],
      );
    });
  });
}
