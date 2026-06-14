import 'package:flutter_test/flutter_test.dart';
import 'package:toy_depderi/features/dashboard/presentation/dashboard_screen.dart';

void main() {
  test('composeGreeting appends name when set', () {
    expect(composeGreeting('Salam', 'Aman'), 'Salam, Aman');
  });

  test('composeGreeting returns bare greeting when name null or empty', () {
    expect(composeGreeting('Salam', null), 'Salam');
    expect(composeGreeting('Salam', ''), 'Salam');
    expect(composeGreeting('Salam', '   '), 'Salam');
  });
}
