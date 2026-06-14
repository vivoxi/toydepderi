import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/pressable_scale.dart';
import 'package:toy_depderi/features/onboarding/presentation/onboarding_provider.dart';
import 'package:toy_depderi/features/settings/presentation/settings_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _skip() => _finish();

  void _finish() {
    ref.read(onboardingSeenProvider.notifier).markSeen();
    context.go('/pin');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = ref.watch(settingsProvider).language;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Language picker + Skip button
            Padding(
              padding: const EdgeInsets.only(top: 12, left: 24, right: 24),
              child: Row(
                children: [
                  _LangChip(
                    label: 'TM',
                    selected: lang == 'tk',
                    onTap: () =>
                        ref.read(settingsProvider.notifier).setLanguage('tk'),
                  ),
                  const SizedBox(width: 8),
                  _LangChip(
                    label: 'RU',
                    selected: lang == 'ru',
                    onTap: () =>
                        ref.read(settingsProvider.notifier).setLanguage('ru'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _skip,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.text2,
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(l.onbSkip),
                  ),
                ],
              ),
            ),

            // Pages
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: const [
                  _Page1(),
                  _Page2(),
                  _Page3(),
                ], // pages read l10n from context
              ),
            ),

            // Dots + Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  // Page indicator dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final isActive = i == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 24 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color:
                              isActive ? AppColors.primary : AppColors.divider,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  // Privacy note — shown on the last page, before "Start".
                  if (_page == 2) ...[
                    const SizedBox(height: 16),
                    Text(
                      l.privacyNote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text3,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Action button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _page < 2 ? l.onbNext : l.onbStart,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Page 1: Welcome ─────────────────────────────────────────────────────────

class _Page1 extends StatelessWidget {
  const _Page1();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration
          SizedBox(
            width: 200,
            height: 200,
            child: CustomPaint(painter: _WelcomeIllustrationPainter()),
          ),
          const SizedBox(height: 40),
          Text(
            AppLocalizations.of(context)!.onbPage1Title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.onbPage1Body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.text2,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Page 2: Auto-allocation ─────────────────────────────────────────────────

class _Page2 extends StatelessWidget {
  const _Page2();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Allocation demo rows
          _AllocationRow(
            beforeLabel: l.statusOpen,
            beforeAmount: '300',
            afterLabel: l.statusClosed,
            afterAmount: '0',
            isClosed: true,
          ),
          const SizedBox(height: 10),
          _AllocationRow(
            beforeLabel: l.statusOpen,
            beforeAmount: '450',
            afterLabel: l.statusClosed,
            afterAmount: '0',
            isClosed: true,
          ),
          const SizedBox(height: 10),
          _AllocationRow(
            beforeLabel: l.statusOpen,
            beforeAmount: '250',
            afterLabel: l.statusPartial,
            afterAmount: '150',
            isClosed: false,
          ),
          const SizedBox(height: 48),
          Text(
            l.onbPage2Title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.onbPage2Body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.text2,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Page 3: Ready ───────────────────────────────────────────────────────────

class _Page3 extends StatelessWidget {
  const _Page3();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration
          SizedBox(
            width: 200,
            height: 200,
            child: CustomPaint(painter: _ReadyIllustrationPainter()),
          ),
          const SizedBox(height: 40),
          Text(
            AppLocalizations.of(context)!.onbPage3Title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.onbPage3Body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.text2,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Allocation demo row ────────────────────────────────────────────────────

class _AllocationRow extends StatelessWidget {
  final String beforeLabel;
  final String beforeAmount;
  final String afterLabel;
  final String afterAmount;
  final bool isClosed;

  const _AllocationRow({
    required this.beforeLabel,
    required this.beforeAmount,
    required this.afterLabel,
    required this.afterAmount,
    required this.isClosed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Before pill
        Expanded(
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.warningSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  beforeLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warningOn,
                  ),
                ),
                Text(
                  beforeAmount,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                    color: AppColors.warningOn,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Arrow
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: AppColors.primary,
          ),
        ),

        // After pill
        Expanded(
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isClosed ? AppColors.primarySoft : AppColors.infoSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  afterLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isClosed ? AppColors.primaryDeep : AppColors.infoOn,
                  ),
                ),
                Text(
                  afterAmount,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: isClosed ? AppColors.primaryDeep : AppColors.infoOn,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Language chip ──────────────────────────────────────────────────────────

class _LangChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(999),
          border: selected
              ? null
              : Border.all(color: AppColors.divider, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.text2,
          ),
        ),
      ),
    );
  }
}

// ── Custom painters for illustrations ──────────────────────────────────────

class _WelcomeIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Background circle
    canvas.drawCircle(
      center,
      size.width * 0.46,
      Paint()..color = AppColors.primarySoft,
    );

    // Ledger card shape
    final cardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 104, height: 74),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      cardRect,
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      cardRect,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Header bar
    final headerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        center.dx - 52,
        center.dy - 37,
        104,
        22,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(headerRect, Paint()..color = AppColors.primary);

    // Avatar circle
    canvas.drawCircle(
      Offset(center.dx - 24, center.dy + 6),
      12,
      Paint()..color = AppColors.primarySoft,
    );

    // Lines (text placeholders)
    final linePaint = Paint()
      ..color = AppColors.divider
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(center.dx + 36, center.dy),
      linePaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy + 12),
      Offset(center.dx + 24, center.dy + 12),
      linePaint,
    );

    // Badge circle (top right)
    canvas.drawCircle(
      Offset(center.dx + 56, center.dy - 40),
      18,
      Paint()..color = AppColors.warning,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ReadyIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer circle
    canvas.drawCircle(
      center,
      size.width * 0.45,
      Paint()..color = AppColors.primarySoft,
    );

    // Inner circle
    canvas.drawCircle(
      center,
      size.width * 0.30,
      Paint()..color = AppColors.primary,
    );

    // Checkmark
    final checkPath = Path()
      ..moveTo(center.dx - 12, center.dy)
      ..lineTo(center.dx - 4, center.dy + 8)
      ..lineTo(center.dx + 14, center.dy - 10);
    canvas.drawPath(
      checkPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Small decorative circles
    canvas.drawCircle(
      Offset(center.dx - 64, center.dy - 52),
      12,
      Paint()..color = Colors.white,
    );
    // Mini check in small circle
    final miniCheck = Path()
      ..moveTo(center.dx - 70, center.dy - 52)
      ..lineTo(center.dx - 66, center.dy - 48)
      ..lineTo(center.dx - 58, center.dy - 56);
    canvas.drawPath(
      miniCheck,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Warning badge
    canvas.drawCircle(
      Offset(center.dx + 70, center.dy - 44),
      10,
      Paint()..color = AppColors.warning,
    );

    // Info circle
    canvas.drawCircle(
      Offset(center.dx - 56, center.dy + 56),
      9,
      Paint()..color = AppColors.info,
    );

    // Negative circle
    canvas.drawCircle(
      Offset(center.dx + 66, center.dy + 48),
      11,
      Paint()..color = AppColors.negative,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
