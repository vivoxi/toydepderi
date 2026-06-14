import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/localization/l10n.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/core/widgets/empty_state_widget.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';
import 'package:toy_depderi/core/widgets/hsp_segmented.dart';
import 'package:toy_depderi/features/recycle_bin/presentation/recycle_bin_provider.dart';
import 'package:intl/intl.dart';

class RecycleBinScreen extends ConsumerStatefulWidget {
  const RecycleBinScreen({super.key});

  @override
  ConsumerState<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

class _RecycleBinScreenState extends ConsumerState<RecycleBinScreen> {
  String _tab = 'contacts';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final contactsAsync = ref.watch(deletedContactsProvider);
    final entriesAsync = ref.watch(deletedEntriesProvider);
    final paymentsAsync = ref.watch(deletedPaymentsProvider);

    final contactCount = contactsAsync.valueOrNull?.length ?? 0;
    final entryCount = entriesAsync.valueOrNull?.length ?? 0;
    final paymentCount = paymentsAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.text),
                    tooltip: l10n.back,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(
                    l10n.recycleBin,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const Spacer(),
                  _EmptyAllButton(
                    l10n: l10n,
                    tab: _tab,
                  ),
                ],
              ),
            ),

            // Segmented tabs
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: HspSegmented<String>(
                value: _tab,
                options: [
                  ('contacts', '${l10n.contacts} ($contactCount)'),
                  ('entries', '${l10n.entries} ($entryCount)'),
                  ('payments', '${l10n.payments} ($paymentCount)'),
                ],
                onChanged: (v) => setState(() => _tab = v),
              ),
            ),

            // Content
            Expanded(
              child: switch (_tab) {
                'contacts' => _ContactsBinList(l10n: l10n),
                'entries' => _EntriesBinList(l10n: l10n),
                'payments' => _PaymentsBinList(l10n: l10n),
                _ => const SizedBox.shrink(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty All button ─────────────────────────────────────────────────────────

class _EmptyAllButton extends ConsumerWidget {
  final AppLocalizations l10n;
  final String tab;
  const _EmptyAllButton({required this.l10n, required this.tab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton(
      onPressed: () => _confirmEmptyAll(context, ref),
      child: Text(
        l10n.emptyBin,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.negativeOn,
        ),
      ),
    );
  }

  Future<void> _confirmEmptyAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await _showConfirmDialog(
      context,
      title: l10n.emptyBin,
      body: l10n.confirmEmptyBin,
    );
    if (!confirmed) return;

    switch (tab) {
      case 'contacts':
        final items = ref.read(deletedContactsProvider).valueOrNull ?? [];
        for (final c in items) {
          final linked = await _contactRecordIds(ref, c.id);
          await ref.read(contactsDaoProvider).permanentDelete(c.id);
          await _deleteAttachments(ref, linked);
        }
      case 'entries':
        final items = ref.read(deletedEntriesProvider).valueOrNull ?? [];
        for (final e in items) {
          await ref.read(entriesDaoProvider).permanentDelete(e.id);
          await ref
              .read(recordAttachmentServiceProvider)
              .deleteForRecord('entry', e.id);
        }
      case 'payments':
        final items = ref.read(deletedPaymentsProvider).valueOrNull ?? [];
        for (final p in items) {
          await ref.read(paymentsDaoProvider).permanentDelete(p.id);
          await ref
              .read(recordAttachmentServiceProvider)
              .deleteForRecord('payment', p.id);
        }
    }
  }
}

// ── Contacts tab ─────────────────────────────────────────────────────────────

class _ContactsBinList extends ConsumerWidget {
  final AppLocalizations l10n;
  const _ContactsBinList({required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(deletedContactsProvider);
    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child:
            Text(e.toString(), style: const TextStyle(color: AppColors.text2)),
      ),
      data: (contacts) {
        if (contacts.isEmpty) {
          return EmptyStateWidget(message: l10n.binIsEmpty);
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: contacts.length,
          separatorBuilder: (_, __) => const SizedBox(height: 6),
          itemBuilder: (_, i) {
            final c = contacts[i];
            return _BinCard(
              avatar: HspAvatar(
                name: c.name,
                size: HspAvatarSize.sm,
                tone: c.id.hashCode,
              ),
              title: c.name,
              subtitle: c.phone ??
                  (c.type.name == 'customer' ? l10n.customer : l10n.supplier),
              onRestore: () => ref.read(contactsDaoProvider).restore(c.id),
              onDelete: () async {
                final messenger = ScaffoldMessenger.of(context);
                final ok = await _showConfirmDialog(
                  context,
                  title: l10n.permanentDelete,
                  body: l10n.confirmPermanentDelete,
                );
                if (!ok) return;
                try {
                  final linked = await _contactRecordIds(ref, c.id);
                  await ref.read(contactsDaoProvider).permanentDelete(c.id);
                  await _deleteAttachments(ref, linked);
                } catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.cloudOperationFailed('$e'))),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}

// ── Entries tab ──────────────────────────────────────────────────────────────

class _EntriesBinList extends ConsumerWidget {
  final AppLocalizations l10n;
  const _EntriesBinList({required this.l10n});

  static final _dateFmt = DateFormat('dd.MM.yyyy');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(deletedEntriesProvider);
    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child:
            Text(e.toString(), style: const TextStyle(color: AppColors.text2)),
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return EmptyStateWidget(message: l10n.binIsEmpty);
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: entries.length,
          separatorBuilder: (_, __) => const SizedBox(height: 6),
          itemBuilder: (_, i) {
            final e = entries[i];
            return _BinCard(
              avatar: HspIconBox(
                icon: e.entryType.name == 'receivable'
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                variant: e.entryType.name == 'receivable'
                    ? HspIconBoxVariant.primary
                    : HspIconBoxVariant.negative,
                size: 32,
              ),
              title:
                  '${e.entryType.name == 'receivable' ? l10n.receivable : l10n.payable} · ${e.amount} ${e.currency}',
              subtitle: _dateFmt.format(e.entryDate),
              onRestore: () => ref.read(entriesDaoProvider).restore(e.id),
              onDelete: () async {
                final ok = await _showConfirmDialog(
                  context,
                  title: l10n.permanentDelete,
                  body: l10n.confirmPermanentDelete,
                );
                if (ok) {
                  await ref.read(entriesDaoProvider).permanentDelete(e.id);
                  await ref
                      .read(recordAttachmentServiceProvider)
                      .deleteForRecord('entry', e.id);
                }
              },
            );
          },
        );
      },
    );
  }
}

// ── Payments tab ─────────────────────────────────────────────────────────────

class _PaymentsBinList extends ConsumerWidget {
  final AppLocalizations l10n;
  const _PaymentsBinList({required this.l10n});

  static final _dateFmt = DateFormat('dd.MM.yyyy');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(deletedPaymentsProvider);
    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child:
            Text(e.toString(), style: const TextStyle(color: AppColors.text2)),
      ),
      data: (paymentList) {
        if (paymentList.isEmpty) {
          return EmptyStateWidget(message: l10n.binIsEmpty);
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          itemCount: paymentList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 6),
          itemBuilder: (_, i) {
            final p = paymentList[i];
            return _BinCard(
              avatar: HspIconBox(
                icon: p.direction.name == 'received'
                    ? Icons.call_received_rounded
                    : Icons.call_made_rounded,
                variant: p.direction.name == 'received'
                    ? HspIconBoxVariant.primary
                    : HspIconBoxVariant.warning,
                size: 32,
              ),
              title:
                  '${p.direction.name == 'received' ? l10n.received : l10n.sent} · ${p.amount} ${p.currency}',
              subtitle: _dateFmt.format(p.paymentDate),
              onRestore: () => ref.read(paymentsDaoProvider).restore(p.id),
              onDelete: () async {
                final ok = await _showConfirmDialog(
                  context,
                  title: l10n.permanentDelete,
                  body: l10n.confirmPermanentDelete,
                );
                if (ok) {
                  await ref.read(paymentsDaoProvider).permanentDelete(p.id);
                  await ref
                      .read(recordAttachmentServiceProvider)
                      .deleteForRecord('payment', p.id);
                }
              },
            );
          },
        );
      },
    );
  }
}

Future<List<(String, String)>> _contactRecordIds(
  WidgetRef ref,
  String contactId,
) async {
  final db = ref.read(appDatabaseProvider);
  final entryIds = await (db.select(db.entries)
        ..where((row) => row.contactId.equals(contactId)))
      .map((row) => row.id)
      .get();
  final paymentIds = await (db.select(db.payments)
        ..where((row) => row.contactId.equals(contactId)))
      .map((row) => row.id)
      .get();
  return [
    for (final id in entryIds) ('entry', id),
    for (final id in paymentIds) ('payment', id),
  ];
}

Future<void> _deleteAttachments(
  WidgetRef ref,
  Iterable<(String, String)> records,
) async {
  final service = ref.read(recordAttachmentServiceProvider);
  for (final (recordType, recordId) in records) {
    await service.deleteForRecord(recordType, recordId);
  }
}

// ── Bin card ─────────────────────────────────────────────────────────────────

class _BinCard extends StatelessWidget {
  final Widget avatar;
  final String title;
  final String subtitle;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _BinCard({
    required this.avatar,
    required this.title,
    required this.subtitle,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dismissible(
      key: ValueKey(title + subtitle),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: AppColors.negative,
          borderRadius: BorderRadius.circular(22),
        ),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_forever_rounded,
                color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              l10n.delete,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        child: Row(
          children: [
            avatar,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onRestore,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.restore_rounded,
                  size: 16,
                  color: AppColors.primaryDeep,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Confirm dialog (design system style) ─────────────────────────────────────

Future<bool> _showConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 18),
            const HspIconBox(
              icon: Icons.delete_forever_rounded,
              variant: HspIconBoxVariant.negative,
              size: 60,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.text2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.text2,
                        side: const BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        l10n.cancel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.negative,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        l10n.delete,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}
