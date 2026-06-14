import 'package:flutter/material.dart';

class AppColors {
  // ── Primary ──
  static const primary = Color(0xFF00AB84);
  static const primaryDeep = Color(0xFF007F61);
  static const primarySoft = Color(0xFFDDF5EE);

  // ── Semantic ──
  static const negative = Color(0xFFEB6B5E);
  static const negativeDeep = Color(0xFFC44637);
  static const negativeSoft = Color(0xFFFDECEA);
  static const negativeOn = Color(0xFFB83B2E);
  static const warning = Color(0xFFF1C94C);
  static const warningSoft = Color(0xFFFDF6DD);
  static const warningOn = Color(0xFF8C6D0B);
  static const info = Color(0xFF6ECDE3);
  static const infoSoft = Color(0xFFE2F6FA);
  static const infoOn = Color(0xFF1B7A8A);

  // ── Surfaces ──
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFF6F7F7);
  static const surfaceWarm = Color(0xFFF3F0EB);
  static const divider = Color(0xFFE7ECE9);

  // ── Dark surface (hero cards) ──
  static const dark = Color(0xFF07221A);
  static const darkGradientStart = Color(0xFF11392E);
  static const darkGradientEnd = Color(0xFF1B5040);

  // ── Text ──
  static const text = Color(0xFF071512);
  static const text2 = Color(0xFF5F6B67);
  // Darkened from #98A29D (~2.6:1 on white, below WCAG AA) to ~4.6:1 so the
  // smallest captions/timestamps/placeholders stay legible outdoors.
  static const text3 = Color(0xFF6E7873);

  // ── On dark ──
  static const onDark = Color(0xFFECF3F0);
  static const onDark2 = Color(0xFF98B5AA);
  static const onDarkPos = Color(0xFF7CE8C5);
  static const onDarkNeg = Color(0xFFFFB5AC);
  static const onDarkTint = Color(0x2AFFFFFF);

  // ── Aliases for backward compatibility ──
  static const positiveAmount = primary;
  static const negativeAmount = negative;
  static const error = negative;
  static const success = primary;
  static const background = surfaceSoft;
  static const onPrimary = Colors.white;
  static const secondary = primaryDeep;
  static const overdueChip = negative;

  // ── Avatar gradient tones ──
  static const avatarTones = [
    [Color(0xFF00AB84), Color(0xFF0FCFA0)], // green
    [Color(0xFFF1C94C), Color(0xFFE8A230)], // warm
    [Color(0xFF6ECDE3), Color(0xFF4DB8D4)], // info
    [Color(0xFFEB6B5E), Color(0xFFD45A4F)], // rose
    [Color(0xFF9B7EE8), Color(0xFF7C5CD4)], // violet
  ];
}
