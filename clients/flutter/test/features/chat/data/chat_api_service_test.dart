import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nez_desktop/core/network/api_exception.dart';
import 'package:nez_desktop/core/network/nez_api_client.dart';
import 'package:nez_desktop/features/chat/data/services/chat_api_service.dart';

void main() {
  group('ChatApiService', () {
    test('checks backend health', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/health');

        return http.Response(jsonEncode({'status': 'ok'}), 200);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      expect(await service.checkConnection(), isTrue);
    });

    test('sends a chat message and parses the response', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/chat');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['message'], 'Hello Nez');

        return http.Response(
          jsonEncode({
            'request_id': 'test-request',
            'content': 'Hello. How can I help?',
            'success': true,
          }),
          200,
        );
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      final response = await service.sendMessage('Hello Nez');

      expect(response.requestId, 'test-request');
      expect(response.content, 'Hello. How can I help?');
      expect(response.success, isTrue);
    });

    test('throws an API exception for a server error', () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'detail': 'Model unavailable'}), 503);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      expect(() => service.sendMessage('Hello'), throwsA(isA<ApiException>()));
    });
  });
}
