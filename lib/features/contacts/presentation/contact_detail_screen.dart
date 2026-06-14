import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/services/currency_service.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/add/action_first_sheet.dart';
import 'package:toy_depderi/features/dashboard/presentation/share_export_sheet.dart';
import 'package:toy_depderi/core/widgets/empty_state_widget.dart';
import 'package:toy_depderi/core/widgets/hsp_avatar.dart';
import 'package:toy_depderi/features/contacts/domain/contact.dart';
import 'package:toy_depderi/features/contacts/presentation/contacts_provider.dart';
import 'package:toy_depderi/features/contacts/presentation/widgets/contact_detail_widgets.dart';
import 'package:toy_depderi/features/contacts/presentation/widgets/contact_type_badge.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

class ContactDetailScreen extends ConsumerStatefulWidget {
  final String contactId;

  const ContactDetailScreen({super.key, required this.contactId});

  @override
  ConsumerState<ContactDetailScreen> createState() =>
      _ContactDetailScreenState();
}

class _ContactDetailScreenState extends ConsumerState<ContactDetailScreen> {
  String get contactId => widget.contactId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final contactAsync = ref.watch(contactByIdProvider(contactId));
    final settings = ref.watch(settingsProvider);
    final totalReceivable =
        ref.watch(contactTotalReceivableProvider(contactId));
    final totalPayable = ref.watch(contactTotalPayableProvider(contactId));
    // Net position for this contact, in display currency.
    // Positive → the contact owes you (algy); negative → you owe them (bergi).
    // Sourced from the same outstanding providers as the stat boxes above, so
    // the headline always reconciles with them.
    final net = totalReceivable - totalPayable;
    final currencyService = CurrencyService();

    return contactAsync.when(
      data: (contact) {
        if (contact == null) {
          return Scaffold(
            backgroundColor: AppColors.surfaceSoft,
            appBar: AppBar(),
            body: Center(
              child: EmptyStateWidget(
                icon: Icons.person_off_outlined,
                message: l.contactNotFound,
                actionLabel: l.back,
                onAction: () => context.pop(),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.surfaceSoft,
          body: SafeArea(
            child: Column(
              children: [
                _buildTopBar(l, contact),
                _buildHeaderCard(
                  l,
                  contact,
                  settings.displayCurrency,
                  totalReceivable,
                  totalPayable,
                  net,
                  currencyService,
                ),
                const SizedBox(height: 16),
                // ── History header ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l.history,
                      style: AppTextStyles.sectionTitle,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // ── Combined history (entries + payments, chronological) ──
                Expanded(
                  child: ContactHistoryFeed(contactId: contactId),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomActionBar(l, contact),
        );
      },
      loading: () => Scaffold(
        backgroundColor: AppColors.surfaceSoft,
        appBar: AppBar(),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (_, __) => Scaffold(
        backgroundColor: AppColors.surfaceSoft,
        appBar: AppBar(),
        body: Center(
          child: EmptyStateWidget(
            icon: Icons.error_outline_rounded,
            message: l.contactNotFound,
            actionLabel: l.back,
            onAction: () => context.pop(),
          ),
        ),
      ),
    );
  }

  /// Back / share / edit row above the header card.
  Widget _buildTopBar(AppLocalizations l, Contact contact) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: l.back,
            onPressed: () => context.pop(),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: l.shareExport,
            onPressed: () => showContactShareSheet(context, ref, contact),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l.edit,
            onPressed: () => context.push('/app/contacts/${contact.id}/edit'),
          ),
        ],
      ),
    );
  }

  /// Avatar, name, type badge, phone, the two outstanding-total boxes and the
  /// net headline.
  Widget _buildHeaderCard(
    AppLocalizations l,
    Contact contact,
    String displayCurrency,
    int totalReceivable,
    int totalPayable,
    int net,
    CurrencyService currencyService,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          HspAvatar(
            name: contact.name,
            size: HspAvatarSize.xl,
            tone: contact.id.hashCode,
            badge: contact.isFavorite,
          ),
          const SizedBox(height: 12),
          Text(
            contact.name,
            style: AppTextStyles.title,
          ),
          const SizedBox(height: 6),
          ContactTypeBadge(type: contact.type),
          if (contact.phone != null && contact.phone!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              contact.phone!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.text2,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ContactStatBox(
                  label: l.totalReceivable,
                  amount: currencyService.formatAmount(
                      totalReceivable, displayCurrency),
                  color: AppColors.primary,
                  bgColor: AppColors.primarySoft,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ContactStatBox(
                  label: l.totalPayable,
                  amount: currencyService.formatAmount(
                      totalPayable, displayCurrency),
                  color: AppColors.negativeOn,
                  bgColor: AppColors.negativeSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ContactNetBalanceBox(
            net: net,
            amountText:
                currencyService.formatAmount(net.abs(), displayCurrency),
          ),
        ],
      ),
    );
  }

  /// Money-in / money-out plus the two credit-goods shortcuts, all opening the
  /// action-first sheet pre-seeded for this contact.
  Widget _buildBottomActionBar(AppLocalizations l, Contact contact) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: ContactBigActionButton(
                    label: l.actionMoneyIn,
                    icon: Icons.call_received_rounded,
                    bg: AppColors.primary,
                    onTap: () => showActionFirstSheet(
                      context,
                      ref,
                      contact: contact,
                      contactShortcut: ContactActionShortcut.moneyIn,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ContactBigActionButton(
                    label: l.actionMoneyOut,
                    icon: Icons.call_made_rounded,
                    bg: AppColors.negative,
                    onTap: () => showActionFirstSheet(
                      context,
                      ref,
                      contact: contact,
                      contactShortcut: ContactActionShortcut.moneyOut,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ContactSmallActionButton(
                    label: l.operationCreditSale,
                    icon: Icons.storefront_outlined,
                    onTap: () => showActionFirstSheet(
                      context,
                      ref,
                      contact: contact,
                      initialOperation: const ActionFirstOperation(
                        action: LedgerActionKind.goodsOut,
                        intent: IntentKind.newDebt,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ContactSmallActionButton(
                    label: l.operationCreditPurchase,
                    icon: Icons.shopping_bag_outlined,
                    onTap: () => showActionFirstSheet(
                      context,
                      ref,
                      contact: contact,
                      initialOperation: const ActionFirstOperation(
                        action: LedgerActionKind.goodsIn,
                        intent: IntentKind.newDebt,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
