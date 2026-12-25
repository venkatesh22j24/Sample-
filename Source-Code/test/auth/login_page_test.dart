import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping_price_per_unit/auth/auth_service.dart';
import 'package:shopping_price_per_unit/auth/login_page.dart';

void main() {
  testWidgets('shows sign-in validation and account creation form', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          onAuthenticated: (_, _, _) {},
          authServiceFactory: () => AuthService(
            client: MockClient(
              (_) async => http.Response(
                jsonEncode({
                  'accessToken': 'test-token',
                  'tokenType': 'Bearer',
                  'email': 'test@example.com',
                }),
                200,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byKey(const Key('login-confirm-password')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login-email')),
      'shopper@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'safe-pass-123',
    );
    await tester.enterText(
      find.byKey(const Key('login-confirm-password')),
      'different-pass',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });
}
