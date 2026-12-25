import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const _configuredBaseUrl = String.fromEnvironment('AUTH_API_BASE_URL');

String get defaultAuthApiBaseUrl {
  if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
  return kIsWeb ? 'http://localhost:8081' : 'http://10.0.2.2:8081';
}

class AuthResult {
  const AuthResult({required this.accessToken, required this.email});

  final String accessToken;
  final String email;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final accessToken = json['accessToken'];
    final email = json['email'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        email is! String ||
        email.isEmpty) {
      throw const AuthApiException(
        'Authentication service returned invalid data.',
      );
    }
    return AuthResult(accessToken: accessToken, email: email);
  }
}

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = (baseUrl ?? defaultAuthApiBaseUrl).replaceFirst(
        RegExp(r'/$'),
        '',
      );

  final http.Client _client;
  final String _baseUrl;

  void close() => _client.close();

  Future<AuthResult> authenticate({
    required String email,
    required String password,
    required bool createAccount,
  }) async {
    final action = createAccount ? 'register' : 'login';
    final Uri uri;
    try {
      uri = Uri.parse('$_baseUrl/api/auth/$action');
    } on FormatException {
      throw const AuthApiException(
        'The authentication server address is invalid.',
      );
    }

    final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthApiException(
        'The authentication server did not respond in time.',
      );
    } on http.ClientException {
      throw const AuthApiException(
        'Could not reach the authentication server. Check that it is running.',
      );
    }

    final Map<String, dynamic> payload;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected an object response.');
      }
      payload = decoded;
    } on FormatException {
      throw const AuthApiException(
        'Authentication service returned an invalid response.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = payload['message'];
      throw AuthApiException(
        message is String && message.isNotEmpty
            ? message
            : 'Authentication failed. Please try again.',
      );
    }

    return AuthResult.fromJson(payload);
  }
}
