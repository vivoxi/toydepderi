import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/core/routing/app_router.dart';

void main() {
  group('resolveRedirect', () {
    test(
        'No license + onboarding seen + no PIN → app is reachable (no license gate)',
        () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        location: '/app/dashboard',
      );
      expect(result, isNull, reason: 'Should not redirect; Free user can access dashboard');
    });

    test('No license + onboarding not seen → redirect to onboarding', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: false,
        location: '/app/dashboard',
      );
      expect(result, equals('/onboarding'));
    });

    test('PIN still intercepts: onboarding seen + PIN locked → redirect to PIN', () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: true,
        location: '/app/dashboard',
      );
      expect(result, equals('/pin'));
    });

    test(
        'PIN gate does not trigger when PIN is verified (isAuthenticated=true)',
        () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        location: '/app/dashboard',
      );
      expect(result, isNull);
    });

    test('Onboarding gate does not trigger when onboarding is seen', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        location: '/app/dashboard',
      );
      expect(result, isNull);
    });

    test('Splash screen allows all navigation', () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: false,
        location: '/',
      );
      expect(result, isNull,
          reason: 'Splash should not be subject to gate redirects');
    });

    test('Do not redirect when already on onboarding screen', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: false,
        location: '/onboarding',
      );
      expect(result, isNull,
          reason: 'Already on onboarding, no need to redirect');
    });

    test('Do not redirect when already on PIN screen', () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: true,
        location: '/pin',
      );
      expect(result, isNull, reason: 'Already on PIN screen, no need to redirect');
    });

    test('Authenticated and onboarded user can stay on license screen', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        location: '/license',
      );
      expect(result, isNull,
          reason: 'License is a normal screen; authenticated users can stay on it');
    });

    test('Redirect away from PIN screen when authenticated', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        location: '/pin',
      );
      expect(result, equals('/app/home'));
    });

    test('Redirect away from onboarding screen when authenticated and already seen', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        location: '/onboarding',
      );
      expect(result, equals('/app/home'));
    });

    test(
        'Allow access to onboarding screen even if PIN is locked (onboarding seen=false)',
        () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: false,
        location: '/onboarding',
      );
      expect(result, isNull,
          reason: 'Should allow onboarding flow even with PIN locked');
    });

    test('Redirect to onboarding when both onboarding and PIN are required', () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: false,
        location: '/app/dashboard',
      );
      expect(result, equals('/onboarding'),
          reason: 'Onboarding gate takes precedence over PIN gate');
    });

    test('After onboarding, PIN gate intercepts (if PIN is locked)', () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: true,
        location: '/app/dashboard',
      );
      expect(result, equals('/pin'),
          reason: 'PIN gate applies after onboarding');
    });

    test('License screen remains accessible (no gate redirect) when not authenticated',
        () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: true,
        location: '/license',
      );
      expect(result, isNull,
          reason: 'License screen is a normal screen, not a gate; user can open it anytime');
    });

    test('License screen accessible when onboarding not seen', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: false,
        location: '/license',
      );
      expect(result, equals('/onboarding'),
          reason: 'Onboarding gate takes precedence; license is just a normal screen');
    });

    test('Unconfigured toý redirects to setup after auth + onboarding', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        celebrationConfigured: false,
        location: '/app/home',
      );
      expect(result, equals('/setup'));
    });

    test('No redirect when already on the setup screen and unconfigured', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        celebrationConfigured: false,
        location: '/setup',
      );
      expect(result, isNull);
    });

    test('Configured toý on setup screen redirects home', () {
      final result = resolveRedirect(
        isAuthenticated: true,
        onboardingSeen: true,
        celebrationConfigured: true,
        location: '/setup',
      );
      expect(result, equals('/app/home'));
    });

    test('PIN gate still precedes the setup gate', () {
      final result = resolveRedirect(
        isAuthenticated: false,
        onboardingSeen: true,
        celebrationConfigured: false,
        location: '/app/home',
      );
      expect(result, equals('/pin'));
    });
  });

  group('navIndexForLocation', () {
    test('home→0, myhmanlar→1, sowgatlar→2, byujet→3, basga→4', () {
      expect(navIndexForLocation('/app/home'), 0);
      expect(navIndexForLocation('/app/myhmanlar'), 1);
      expect(navIndexForLocation('/app/sowgatlar'), 2);
      expect(navIndexForLocation('/app/byujet'), 3);
      expect(navIndexForLocation('/app/basga'), 4);
    });

    test('settings is reached from the Başga hub, so it lights that tab', () {
      expect(navIndexForLocation('/app/settings'), 4);
    });
  });
}
