import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery/core/theme/app_theme.dart';
import 'package:food_delivery/features/auth/presentation/screens/login_screen.dart';

void main() {
  testWidgets('LoginScreen renders logo, headline, and send OTP button', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
      ),
    );

    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('Send Verification Code'), findsOneWidget);
    expect(
      find.text('Delicious meals,\ndelivered to your door.'),
      findsOneWidget,
    );
  });

  testWidgets('LoginScreen shows validation error on empty submit', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.light, home: const LoginScreen()),
      ),
    );

    // Tap Send Verification Code without entering phone number
    await tester.tap(find.text('Send Verification Code'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your phone number'), findsOneWidget);
  });
}
