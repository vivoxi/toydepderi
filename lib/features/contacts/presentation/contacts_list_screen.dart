import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/confirmation_dialog.dart';
import 'package:toy_depderi/core/widgets/empty_state_widget.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/contacts/presentation/widgets/contact_type_badge.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';
import 'package:toy_depderi/core/entitlements/entitlements_provider.dart';
import 'package:toy_depderi/core/entitlements/widgets/upgrade_sheet.dart';

class ContactsListScreen extends ConsumerWidget {
  const ContactsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final contacts = ref.watch(filteredContactsProvider);
    final filter = ref.watch(contactFilterProvider);
    final favorites = contacts.where((c) => c.isFavorite).toList();
    final nonFavorites = contacts.where((c) => !c.isFavorite).toList();
    final orderedContacts = [...favorites, ...nonFavorites];

    if (contacts.isEmpty) {
      return Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () => guardedAdd(
            context,
            ref,
            canAdd: ref.watch(canAddContactProvider),
            route: '/app/contacts/add',
            reason: AppLocalizations.of(context)!.upgradeFreeLimitReached,
          ),
          child: const Icon(Icons.person_add_alt_1_rounded),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _ContactsHeader(filter: filter),
              ),
              Expanded(
                child: EmptyStateWidget(message: l.emptyContacts),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => guardedAdd(
          context,
          ref,
          canAdd: ref.watch(canAddContactProvider),
          route: '/app/contacts/add',
          reason: AppLocalizations.of(context)!.upgradeFreeLimitReached,
        ),
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: orderedContacts.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 6),
          itemBuilder: (context, index) {
            if (index == 0) return _ContactsHeader(filter: filter);
            return _ContactTile(contact: orderedContacts[index - 1]);
          },
        ),
      ),
    );
  }
}

class _ContactsHeader extends ConsumerWidget {
  final ContactFilter filter;

  const _ContactsHeader({required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.contacts,
            style: AppTextStyles.title,
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.divider, width: 1),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.text3, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration.collapsed(
                      hintText: l.search,
                      hintStyle: const TextStyle(
                        color: AppColors.text3,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: AppTextStyles.body,
                    onChanged: (value) {
                      ref.read(contactSearchQueryProvider.notifier).state =
                          value;
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _FilterPill(
                label: l.all,
                selected: filter == ContactFilter.all,
                onTap: () => ref.read(contactFilterProvider.notifier).state =
                    ContactFilter.all,
              ),
              const SizedBox(width: 8),
              _FilterPill(
                label: l.customer,
                selected: filter == ContactFilter.customer,
                onTap: () => ref.read(contactFilterProvider.notifier).state =
                    ContactFilter.customer,
              ),
              const SizedBox(width: 8),
              _FilterPill(
                label: l.supplier,
                selected: filter == ContactFilter.supplier,
                onTap: () => ref.read(contactFilterProvider.notifier).state =
                    ContactFilter.supplier,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: selected
              ? null
              : Border.all(color: AppColors.divider, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.text2,
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends ConsumerWidget {
  final Contact contact;

  const _ContactTile({required this.contact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final totalReceivable =
        ref.watch(contactTotalReceivableProvider(contact.id));
    final totalPayable = ref.watch(contactTotalPayableProvider(contact.id));
    final currencyService = CurrencyService();

    return Dismissible(
      key: ValueKey(contact.id),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: AppColors.negative,
          borderRadius: BorderRadius.circular(22),
        ),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
        ),
      ),
      // Swipe-to-delete must confirm first: an accidental swipe should not
      // silently soft-delete a contact (the undo snackbar still backstops it).
      confirmDismiss: (_) => ConfirmationDialog.show(
        context,
        title: l.deleteContactTitle,
        body: l.deleteContactQuestion,
        confirmLabel: l.delete,
      ),
      onDismissed: (_) async {
        await ref.read(contactSaveProvider.notifier).softDelete(contact.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l.contactDeleted),
              action: SnackBarAction(
                label: l.undo,
                onPressed: () {
                  ref.read(contactSaveProvider.notifier).restore(contact.id);
                },
              ),
              duration: const Duration(seconds: 5),
            ),
          );
        }
      },
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.push('/app/contacts/${contact.id}'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                HspAvatar(
                  name: contact.name,
                  size: HspAvatarSize.md,
                  tone: contact.id.hashCode,
                  badge: contact.isFavorite,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              contact.name,
                              style: AppTextStyles.bodyStrong,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ContactTypeBadge(type: contact.type),
                        ],
                      ),
                      if (totalReceivable > 0 || totalPayable > 0) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (totalReceivable > 0)
                              _BalancePill(
                                amount:
                                    '+${currencyService.formatAmount(totalReceivable, settings.displayCurrency)}',
                                positive: true,
                              ),
                            if (totalPayable > 0)
                              _BalancePill(
                                amount:
                                    '-${currencyService.formatAmount(totalPayable, settings.displayCurrency)}',
                                positive: false,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BalancePill extends StatelessWidget {
  final String amount;
  final bool positive;

  const _BalancePill({
    required this.amount,
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: positive ? AppColors.primarySoft : AppColors.negativeSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        amount,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: positive ? AppColors.primary : AppColors.negativeOn,
        ),
      ),
    );
  }
}
