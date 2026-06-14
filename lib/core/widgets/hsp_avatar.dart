import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

enum HspAvatarSize { sm, md, lg, xl }

class HspAvatar extends StatelessWidget {
  final String name;
  final HspAvatarSize size;
  final int tone;
  final bool badge;

  const HspAvatar({
    super.key,
    required this.name,
    this.size = HspAvatarSize.md,
    this.tone = 0,
    this.badge = false,
  });

  double get _diameter => switch (size) {
        HspAvatarSize.sm => 32,
        HspAvatarSize.md => 40,
        HspAvatarSize.lg => 52,
        HspAvatarSize.xl => 64,
      };

  double get _fontSize => switch (size) {
        HspAvatarSize.sm => 12,
        HspAvatarSize.md => 14,
        HspAvatarSize.lg => 18,
        HspAvatarSize.xl => 22,
      };

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    final toneIndex = tone.abs() % AppColors.avatarTones.length;
    final colors = AppColors.avatarTones[toneIndex];
    final d = _diameter;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: d,
          height: d,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors[0], colors[1]],
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            _initials,
            style: TextStyle(
              color: Colors.white,
              fontSize: _fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (badge)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.star, size: 8, color: Colors.white),
            ),
          ),
      ],
    );
  }
}
