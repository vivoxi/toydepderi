import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:toy_depderi/core/entitlements/entitlement_bootstrap.dart';
import 'package:toy_depderi/core/localization/app_localizations.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/features/auth/presentation/pin_provider.dart';
import 'package:toy_depderi/features/onboarding/presentation/onboarding_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = Tween(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
    _opacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _ctrl.forward();
    _initialize();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    // Entitlement bootstrap (trial + grandfathered state) is NOT needed to pick
    // the first route — onboarding / pin / dashboard depend only on local
    // onboarding + pin state — and entitlement is consumed reactively. Awaiting
    // it here used to stack on top of a fixed 800ms delay and, in the
    // trials-enabled config, could even block the first screen on the network.
    // Fire it in the background instead so it never gates startup.
    unawaited(
      ref.read(entitlementBootstrapProvider.future).catchError((_) {
        // Errors are logged inside the bootstrap; it must never block startup.
      }),
    );

    // Hold the splash only long enough for the entrance animation to finish, so
    // the logo never flashes half-rendered — no fixed padding beyond that.
    await Future.delayed(_ctrl.duration!);
    if (!mounted) return;

    final onboardingSeen = ref.read(onboardingSeenProvider);
    final isAuthenticated = ref.read(pinProvider);

    if (!mounted) return;

    if (!onboardingSeen) {
      context.go('/onboarding');
    } else if (!isAuthenticated) {
      context.go('/pin');
    } else {
      context.go('/app/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDeep],
          ),
        ),
        child: Stack(
          children: [
            // Concentric decorative circles
            Positioned(
              top: -80,
              right: -80,
              child: _circle(320, 0.06),
            ),
            Positioned(
              top: -40,
              right: -40,
              child: _circle(240, 0.08),
            ),
            Positioned(
              bottom: -100,
              left: -60,
              child: _circle(280, 0.05),
            ),
            // Main content
            Center(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (context, child) => Opacity(
                  opacity: _opacity.value,
                  child: Transform.scale(
                    scale: _scale.value,
                    child: child,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Frosted glass icon container
                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.auto_stories_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Toý depderi',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppLocalizations.of(context)?.appTagline ??
                          'Toý hasabyňyz — bir depderde',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 1.5,
        ),
      ),
    );
  }
}
