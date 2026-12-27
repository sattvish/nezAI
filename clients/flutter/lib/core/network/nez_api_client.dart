import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class NezApiClient {
  NezApiClient({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 130),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  final Duration timeout;

  Future<Map<String, dynamic>> get(String path) async {
    final uri = _buildUri(path);

    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(timeout);

      return _decodeResponse(response);
    } on SocketException {
      throw const ApiException('Cannot connect to the Nez backend.');
    } on TimeoutException {
      throw const ApiException('The backend request timed out.');
    } on http.ClientException {
      throw const ApiException('A network error occurred.');
    } on FormatException {
      throw const ApiException('The backend returned invalid JSON.');
    }
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final uri = _buildUri(path);

    try {
      final response = await _client
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(timeout);

      return _decodeResponse(response);
    } on SocketException {
      throw const ApiException('Cannot connect to the Nez backend.');
    } on TimeoutException {
      throw const ApiException('The backend request timed out.');
    } on http.ClientException {
      throw const ApiException('A network error occurred.');
    } on FormatException {
      throw const ApiException('The backend returned invalid JSON.');
    }
  }

  Future<http.StreamedResponse> sendStream(
    String path,
    Map<String, dynamic> body,
  ) async {
    final request = http.Request('POST', _buildUri(path))
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream',
        'Cache-Control': 'no-cache',
      })
      ..body = jsonEncode(body);

    try {
      return await _client.send(request).timeout(timeout);
    } on SocketException {
      throw const ApiException('Cannot connect to the Nez backend.');
    } on TimeoutException {
      throw const ApiException('The backend request timed out.');
    } on http.ClientException {
      throw const ApiException('A network error occurred.');
    }
  }

  Uri _buildUri(String path) {
    return Uri.parse('$baseUrl$path');
  }

  Map<String, String> get _headers => const {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Map<String, dynamic> _decodeResponse(http.Response response) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('The backend returned invalid JSON.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('The backend returned an unexpected response.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = decoded['detail'];

      throw ApiException(
        detail is String
            ? detail
            : 'Backend request failed (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    return decoded;
  }

  void close() {
    _client.close();
  }
}
