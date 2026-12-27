import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nez_desktop/core/network/api_exception.dart';
import 'package:nez_desktop/core/network/nez_api_client.dart';
import 'package:nez_desktop/features/chat/data/services/chat_api_service.dart';

typedef StreamResponseHandler = Future<http.StreamedResponse> Function(
  http.BaseRequest request,
);

class StreamingTestClient extends http.BaseClient {
  StreamingTestClient(this.handler);

  final StreamResponseHandler handler;
  http.BaseRequest? lastRequest;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    lastRequest = request;
    return handler(request);
  }

  @override
  void close() {}
}

http.StreamedResponse streamedResponse(
  List<List<int>> chunks, {
  int statusCode = 200,
}) {
  return http.StreamedResponse(
    Stream<List<int>>.fromIterable(chunks),
    statusCode,
    headers: const {'content-type': 'text/event-stream'},
  );
}

List<int> bytes(String value) => utf8.encode(value);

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

  group('ChatApiService streaming', () {
    test('sends a streaming POST request with the correct headers', () async {
      final client = StreamingTestClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/chat/stream');
        expect(request.headers['content-type'], 'application/json');
        expect(request.headers['accept'], 'text/event-stream');
        expect(request.headers['cache-control'], 'no-cache');

        final body =
            jsonDecode((request as http.Request).body) as Map<String, dynamic>;

        expect(body['message'], 'Hello Nez');

        return streamedResponse([
          bytes('event: start\ndata: {"request_id":"request-1"}\n\n'),
          bytes('event: complete\ndata: {"success":true}\n\n'),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      final events = await service.streamMessage('Hello Nez').toList();

      expect(events.map((event) => event.type).toList(), ['start', 'complete']);
      expect(events.first.requestId, 'request-1');
    });

    test('parses multiple events from one network chunk', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes(
            'event: start\n'
            'data: {"request_id":"request-2"}\n\n'
            'event: token\n'
            'data: {"content":"Hello"}\n\n'
            'event: token\n'
            'data: {"content":" Nez"}\n\n'
            'event: complete\n'
            'data: {"success":true,"request_id":"request-2"}\n\n',
          ),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      final events = await service.streamMessage('Hello').toList();

      expect(events.map((event) => event.type).toList(), [
        'start',
        'token',
        'token',
        'complete',
      ]);

      final content = events
          .where((event) => event.type == 'token')
          .map((event) => event.content!)
          .join();

      expect(content, 'Hello Nez');
    });

    test('handles event lines split across network chunks', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes('event: sta'),
          bytes('rt\ndata: {"request_'),
          bytes('id":"split-request"}\n'),
          bytes('\nevent: tok'),
          bytes('en\ndata: {"cont'),
          bytes('ent":"Split successfully"}\n\n'),
          bytes('event: complete\n'),
          bytes('data: {"success":true}\n\n'),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      final events = await service.streamMessage('Test').toList();

      expect(events.map((event) => event.type).toList(), [
        'start',
        'token',
        'complete',
      ]);
      expect(events[0].requestId, 'split-request');
      expect(events[1].content, 'Split successfully');
    });

    test('handles UTF-8 characters split across network chunks', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes('event: token\ndata: {"content":"'),
          [0xE0, 0xA4],
          [0xA8],
          bytes('"}\n\n'),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      final events = await service.streamMessage('Test').toList();

      expect(events, hasLength(1));
      expect(events.first.type, 'token');
      expect(events.first.content, 'न');
    });

    test('joins multiple data lines in one SSE event', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes(
            'event: token\n'
            'data: {"content":\n'
            'data: "Joined lines"}\n\n',
          ),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      final events = await service.streamMessage('Test').toList();

      expect(events, hasLength(1));
      expect(events.first.content, 'Joined lines');
    });

    test('ignores SSE comments and unknown event types', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes(
            ': keep-alive\n\n'
            'event: unknown\n'
            'data: {"ignored":true}\n\n'
            'event: token\n'
            'data: {"content":"Visible"}\n\n',
          ),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      final events = await service.streamMessage('Test').toList();

      expect(events, hasLength(1));
      expect(events.first.content, 'Visible');
    });

    test('processes a final event without a trailing blank line', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes(
            'event: token\n'
            'data: {"content":"Final token"}',
          ),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      final events = await service.streamMessage('Test').toList();

      expect(events, hasLength(1));
      expect(events.first.type, 'token');
      expect(events.first.content, 'Final token');
    });

    test('throws ApiException for an SSE error event', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes(
            'event: error\n'
            'data: {"message":"Model unavailable"}\n\n',
          ),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      await expectLater(
        service.streamMessage('Test').toList(),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            'Model unavailable',
          ),
        ),
      );
    });

    test(
      'throws ApiException when the streaming endpoint returns an error',
      () async {
        final client = StreamingTestClient((request) async {
          return streamedResponse([
            bytes('{"detail":"Model unavailable"}'),
          ], statusCode: 503);
        });

        final service = ChatApiService(
          NezApiClient(baseUrl: 'http://localhost:8765', client: client),
        );

        await expectLater(
          service.streamMessage('Test').toList(),
          throwsA(
            isA<ApiException>()
                .having((error) => error.statusCode, 'statusCode', 503)
                .having(
                  (error) => error.message,
                  'message',
                  'Model unavailable',
                ),
          ),
        );
      },
    );

    test('rejects malformed JSON in a streaming event', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes('event: token\ndata: {invalid-json}\n\n'),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      await expectLater(
        service.streamMessage('Test').toList(),
        throwsA(isA<ApiException>()),
      );
    });

    test('rejects a completion event without success', () async {
      final client = StreamingTestClient((request) async {
        return streamedResponse([
          bytes('event: complete\ndata: {"success":false}\n\n'),
        ]);
      });

      final service = ChatApiService(
        NezApiClient(baseUrl: 'http://localhost:8765', client: client),
      );

      await expectLater(
        service.streamMessage('Test').toList(),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
