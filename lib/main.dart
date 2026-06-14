import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:toy_depderi/app.dart';
import 'package:toy_depderi/bootstrap/service_locator.dart';
import 'package:toy_depderi/core/config/runtime_config.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

const _sentryDsn = String.fromEnvironment('SENTRY_DSN');

bool _sentryEnabled = false;

Future<void> main() async {
  await runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await _startApp();
    },
    reportError,
  );
}

Future<void> _startApp() async {
  if (_sentryDsn.isEmpty) {
    _installFlutterErrorHandler();
    await _bootstrapAndRunApp();
    return;
  }

  try {
    await SentryFlutter.init(
      (options) {
        options.dsn = _sentryDsn;
        // This is a financial app: ledger amounts, contact names, notes and the
        // licensing phone number are all sensitive. Never let Sentry attach PII
        // automatically, and strip user/request/server identity from every event
        // before it leaves the device.
        options.sendDefaultPii = false;
        options.beforeSend = (event, hint) => event.copyWith(
              user: null,
              request: null,
              serverName: null,
            );
        _sentryEnabled = true;
      },
      appRunner: () async {
        _installFlutterErrorHandler();
        await _bootstrapAndRunApp();
      },
    );
  } catch (error, stackTrace) {
    _sentryEnabled = false;
    _installFlutterErrorHandler();
    reportError(error, stackTrace);
    await _bootstrapAndRunApp();
  }
}

Future<void> _bootstrapAndRunApp() async {
  final runtimeConfig = await RuntimeConfig.load();

  runApp(
    ProviderScope(
      overrides: [
        runtimeConfigProvider.overrideWithValue(runtimeConfig),
      ],
      child: const ToyDepderiApp(),
    ),
  );
}

void _installFlutterErrorHandler() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    reportError(details.exception, details.stack ?? StackTrace.current);
  };
}

void reportError(Object error, StackTrace stackTrace) {
  debugPrint('Unhandled error: $error');
  debugPrintStack(stackTrace: stackTrace);

  if (_sentryEnabled) {
    unawaited(Sentry.captureException(error, stackTrace: stackTrace));
  }
}
