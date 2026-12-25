import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shopping_price_per_unit/auth/auth_service.dart';

void main() {
  test('posts login credentials and parses the access token', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/auth/login');
      expect(request.headers['content-type'], 'application/json');
      expect(jsonDecode(request.body), {
        'email': 'shopper@example.com',
        'password': 'safe-pass-123',
      });
      return http.Response(
        jsonEncode({
          'accessToken': 'signed-token',
          'tokenType': 'Bearer',
          'email': 'shopper@example.com',
        }),
        200,
      );
    });
    final service = AuthService(
      client: client,
      baseUrl: 'http://localhost:8081/',
    );

    final result = await service.authenticate(
      email: ' shopper@example.com ',
      password: 'safe-pass-123',
      createAccount: false,
    );

    expect(result.accessToken, 'signed-token');
    expect(result.email, 'shopper@example.com');
    service.close();
  });

  test('surfaces the API validation message', () async {
    final service = AuthService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'message': 'Email or password is incorrect.'}),
          401,
        ),
      ),
      baseUrl: 'http://localhost:8081',
    );

    await expectLater(
      service.authenticate(
        email: 'shopper@example.com',
        password: 'wrong-password',
        createAccount: false,
      ),
      throwsA(
        isA<AuthApiException>().having(
          (exception) => exception.message,
          'message',
          'Email or password is incorrect.',
        ),
      ),
    );
    service.close();
  });

  test('sends account creation to the registration endpoint', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/auth/register');
      return http.Response(
        jsonEncode({
          'accessToken': 'new-account-token',
          'tokenType': 'Bearer',
          'email': 'new@example.com',
        }),
        201,
      );
    });
    final service = AuthService(
      client: client,
      baseUrl: 'http://localhost:8081',
    );

    final result = await service.authenticate(
      email: 'new@example.com',
      password: 'safe-pass-123',
      createAccount: true,
    );

    expect(result.accessToken, 'new-account-token');
    service.close();
  });
}
