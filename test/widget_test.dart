import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_employeeside/app/features/auth/view/login_screen.dart';
import 'package:hrms_employeeside/app/features/onboarding/views/onboarding_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('login only offers employee ID and password', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    await tester.pump();

    expect(find.text('Employee ID'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Email'), findsNothing);
    expect(find.text('Sign Up'), findsNothing);
  });

  testWidgets('onboarding displays its first page and advances', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: OnboardingView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Workmate!'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Sign Up'), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Track your progress'), findsOneWidget);
  });
}
