import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/onboarding/presentation/first_run_welcome_provider.dart';

void main() {
  test('initial synchronous state is null (loading) so popup stays hidden', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(firstRunWelcomeProvider), isNull);
  });
}
