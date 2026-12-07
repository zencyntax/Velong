import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/local_prefs.dart';

class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.message,
    this.code,
  });

  final int statusCode;
  final String message;
  final String? code;

  @override
  String toString() => message;
}

class ApiUnreachableException implements Exception {
  const ApiUnreachableException([this.cause]);
  final Object? cause;
}

class ApiClient {
  ApiClient({
    required this.prefs,
    http.Client? httpClient,
    String? baseUrl,
    this.enabled = true,
    this.timeout = const Duration(seconds: 4),
    this.onSessionExpired,
  })  : _http = httpClient ?? http.Client(),
        baseUrl = baseUrl ?? _resolveBaseUrl();

  final LocalPrefs prefs;
  final http.Client _http;
  final String baseUrl;
  final bool enabled;
  final Duration timeout;
  VoidCallback? onSessionExpired;

  static String _resolveBaseUrl() {
    const envUrl = String.fromEnvironment('VELO_API_URL');
    if (envUrl.isNotEmpty) return envUrl;
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  Future<Map<String, dynamic>> get(
    String path, {
    bool authenticated = true,
  }) async {
    return _send('GET', path, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    return _send('POST', path, body: body, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    return _send('PATCH', path, body: body, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    required bool authenticated,
  }) async {
    if (!enabled) {
      throw const ApiUnreachableException('Remote API disabled');
    }

    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (authenticated) {
      final token = prefs.getSessionToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    late final http.Response response;
    try {
      final encoded = body == null ? null : jsonEncode(body);
      switch (method) {
        case 'GET':
          response = await _http.get(uri, headers: headers).timeout(timeout);
        case 'POST':
          response = await _http
              .post(uri, headers: headers, body: encoded)
              .timeout(timeout);
        case 'PATCH':
          response = await _http
              .patch(uri, headers: headers, body: encoded)
              .timeout(timeout);
        default:
          throw UnsupportedError('Unsupported HTTP method: $method');
      }
    } on TimeoutException catch (e) {
      throw ApiUnreachableException(e);
    } on SocketException catch (e) {
      throw ApiUnreachableException(e);
    } on http.ClientException catch (e) {
      throw ApiUnreachableException(e);
    }

    Map<String, dynamic> decoded = const {};
    if (response.body.isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      } catch (_) {
        // Non-JSON error body
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final code = decoded['code'] as String?;
    final message =
        decoded['error'] as String? ?? 'Permintaan gagal (${response.statusCode}).';

    if (response.statusCode == 401 &&
        authenticated &&
        code == 'SESSION_EXPIRED') {
      onSessionExpired?.call();
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: message,
      code: code,
    );
  }

  void dispose() {
    _http.close();
  }
}
