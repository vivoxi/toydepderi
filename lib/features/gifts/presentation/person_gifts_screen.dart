import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/gifts/data/gift_dao.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_format.dart';
import 'package:toy_depderi/features/gifts/presentation/gift_providers.dart';

/// The reciprocity view: one person's full giving history, both directions.
/// Shows history — deliberately never computes an "owed" figure.
class PersonGiftsScreen extends ConsumerWidget {
  final String personId;
  final String personName;
  const PersonGiftsScreen({
    super.key,
    required this.personId,
    required this.personName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final giftsAsync = ref.watch(personGiftsProvider(personId));

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceSoft,
        title: Text(personName),
      ),
      body: giftsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ýalňyşlyk: $e')),
        data: (gifts) {
          final received =
              gifts.where((g) => g.gift.direction == 'received').toList();
          final given = gifts.where((g) => g.gift.direction == 'given').toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _Section(title: 'Alnan', gifts: received),
              const SizedBox(height: 16),
              _Section(title: 'Berlen', gifts: given),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<GiftWithDetails> gifts;
  const _Section({required this.title, required this.gifts});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text3)),
        const SizedBox(height: 8),
        if (gifts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('—', style: TextStyle(color: AppColors.text3)),
          )
        else
          for (final g in gifts) _GiftCard(gift: g),
      ],
    );
  }
}

class _GiftCard extends StatelessWidget {
  final GiftWithDetails gift;
  const _GiftCard({required this.gift});

  @override
  Widget build(BuildContext context) {
    final summary = formatGiftSummary(gift);
    final occasion = gift.gift.occasion;
    final sub = [
      if (occasion != null && occasion.isNotEmpty) occasion,
      DateFormat('d MMM yyyy').format(gift.gift.giftDate),
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(summary.isEmpty ? '—' : summary,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.text3)),
        ],
      ),
    );
  }
}
