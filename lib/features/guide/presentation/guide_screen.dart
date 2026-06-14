import 'package:flutter/material.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/hsp_icon_box.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final sections = <_GuideSection>[
      _GuideSection(Icons.add_circle_outline_rounded, HspIconBoxVariant.primary,
          l.guideSec1Title, l.guideSec1Body),
      _GuideSection(Icons.person_outline_rounded, HspIconBoxVariant.info,
          l.guideSec2Title, l.guideSec2Body),
      _GuideSection(Icons.person_off_outlined, HspIconBoxVariant.primary,
          l.guideSec3Title, l.guideSec3Body),
      _GuideSection(Icons.balance_outlined, HspIconBoxVariant.info,
          l.guideSec4Title, l.guideSec4Body),
      _GuideSection(Icons.sticky_note_2_outlined, HspIconBoxVariant.primary,
          l.guideSec5Title, l.guideSec5Body),
      _GuideSection(Icons.receipt_long_outlined, HspIconBoxVariant.info,
          l.guideSec6Title, l.guideSec6Body),
      _GuideSection(Icons.picture_as_pdf_outlined, HspIconBoxVariant.primary,
          l.guideSec7Title, l.guideSec7Body),
      _GuideSection(Icons.cloud_outlined, HspIconBoxVariant.info,
          l.guideSec8Title, l.guideSec8Body),
      _GuideSection(Icons.workspace_premium_outlined, HspIconBoxVariant.primary,
          l.guideSec9Title, l.guideSec9Body),
    ];

    return Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          l.guideTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.text),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _GuideCard(section: sections[i]),
      ),
    );
  }
}

class _GuideSection {
  final IconData icon;
  final HspIconBoxVariant variant;
  final String title;
  final String body;
  const _GuideSection(this.icon, this.variant, this.title, this.body);
}

class _GuideCard extends StatelessWidget {
  final _GuideSection section;
  const _GuideCard({required this.section});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HspIconBox(icon: section.icon, variant: section.variant, size: 38),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  section.body,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
