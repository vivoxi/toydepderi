import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/theme/app_text_styles.dart';
import 'package:toy_depderi/features/gifts/data/gift_dao.dart';
import 'package:toy_depderi/features/gifts/presentation/add_gift_sheet.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_format.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';
import 'package:toy_depderi/features/gifts/presentation/person_gifts_screen.dart';

/// Sowgatlar — the gift ledger and reciprocity core (the centered tab).
class SowgatlarScreen extends ConsumerStatefulWidget {
  const SowgatlarScreen({super.key});

  @override
  ConsumerState<SowgatlarScreen> createState() => _SowgatlarScreenState();
}

class _SowgatlarScreenState extends ConsumerState<SowgatlarScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final direction = ref.watch(giftDirectionProvider);
    final gifts = ref.watch(recentGiftsProvider).valueOrNull ?? const [];

    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? gifts
        : gifts
            .where((g) => g.personName.toLowerCase().contains(q))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addGift(direction),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Sowgat goş', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Sowgatlar', style: AppTextStyles.title),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Adam gözle…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'received', label: Text('Alnan')),
                  ButtonSegment(value: 'given', label: Text('Berlen')),
                ],
                selected: {direction},
                onSelectionChanged: (s) => ref
                    .read(giftDirectionProvider.notifier)
                    .state = s.first,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text('Entek sowgat ýok.',
                          style: TextStyle(color: AppColors.text3)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (_, i) => _GiftRow(
                        gift: filtered[i],
                        onTap: () => _openPerson(filtered[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _addGift(String direction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddGiftSheet(direction: direction),
    );
  }

  void _openPerson(GiftWithDetails g) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PersonGiftsScreen(
        personId: g.gift.personId,
        personName: g.personName,
      ),
    ));
  }
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '?';
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return (parts.first.characters.first + parts[1].characters.first)
      .toUpperCase();
}

class _GiftRow extends StatelessWidget {
  final GiftWithDetails gift;
  final VoidCallback onTap;
  const _GiftRow({required this.gift, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final summary = formatGiftSummary(gift);
    final occasion = gift.gift.occasion;
    final sub = [
      if (occasion != null && occasion.isNotEmpty) occasion,
      DateFormat('d MMM').format(gift.gift.giftDate),
    ].join(' · ');

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: AppColors.surfaceSoft,
              child: Text(_initials(gift.personName),
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text2)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gift.personName,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text)),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(summary,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.text2)),
                  ],
                  const SizedBox(height: 2),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.text3)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.text3),
          ],
        ),
      ),
    );
  }
}
