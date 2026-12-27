import 'dart:convert';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/nez_api_client.dart';
import '../models/chat_request.dart';
import '../models/chat_response.dart';

abstract interface class ChatService {
  Future<bool> checkConnection();

  Future<ChatResponse> sendMessage(String message);
}

abstract interface class StreamingChatService {
  Stream<ChatStreamEvent> streamMessage(String message);
}

class ChatStreamEvent {
  const ChatStreamEvent({required this.type, this.content, this.requestId});

  final String type;
  final String? content;
  final String? requestId;
}

class ChatApiService implements ChatService, StreamingChatService {
  const ChatApiService(this._client);

  final NezApiClient _client;

  @override
  Future<bool> checkConnection() async {
    final result = await _client.get('/health');
    return result['status'] == 'ok';
  }

  @override
  Future<ChatResponse> sendMessage(String message) async {
    final request = ChatRequest(message: message);

    final result = await _client.post('/api/v1/chat', request.toJson());

    return ChatResponse.fromJson(result);
  }

  @override
  Stream<ChatStreamEvent> streamMessage(String message) async* {
    final request = ChatRequest(message: message);

    final response = await _client.sendStream(
      '/api/v1/chat/stream',
      request.toJson(),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = await response.stream.bytesToString();

      String errorMessage =
          'Backend streaming request failed (${response.statusCode}).';

      try {
        final decoded = jsonDecode(body);

        if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
          errorMessage = decoded['detail'] as String;
        }
      } on FormatException {
        // Retain the status-based error message.
      }

      throw ApiException(errorMessage, statusCode: response.statusCode);
    }

    yield* _parseSse(response);
  }

  Stream<ChatStreamEvent> _parseSse(dynamic response) async* {
    var eventName = 'message';
    final dataLines = <String>[];

    void resetEvent() {
      eventName = 'message';
      dataLines.clear();
    }

    ChatStreamEvent? dispatchEvent() {
      if (dataLines.isEmpty) return null;

      final data = dataLines.join('\n');
      final currentEvent = eventName;

      resetEvent();

      dynamic decoded;

      try {
        decoded = jsonDecode(data);
      } on FormatException {
        throw const ApiException(
          'The backend returned an invalid streaming event.',
        );
      }

      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(
          'The backend returned an unexpected streaming event.',
        );
      }

      switch (currentEvent) {
        case 'start':
          final requestId = decoded['request_id'];

          if (requestId is! String || requestId.isEmpty) {
            throw const ApiException(
              'The streaming response has an invalid request ID.',
            );
          }

          return ChatStreamEvent(type: 'start', requestId: requestId);

        case 'token':
          final content = decoded['content'];

          if (content is! String) {
            throw const ApiException(
              'The streaming response contains an invalid token.',
            );
          }

          return ChatStreamEvent(type: 'token', content: content);

        case 'complete':
          final success = decoded['success'];

          if (success != true) {
            throw const ApiException(
              'The backend could not complete this request.',
            );
          }

          return ChatStreamEvent(
            type: 'complete',
            requestId: decoded['request_id'] is String
                ? decoded['request_id'] as String
                : null,
          );

        case 'error':
          final message = decoded['message'];

          throw ApiException(
            message is String && message.isNotEmpty
                ? message
                : 'The AI response was interrupted.',
          );

        default:
          return null;
      }
    }

    await for (final line
        in response.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
      if (line.isEmpty) {
        final event = dispatchEvent();

        if (event != null) {
          yield event;
        }

        continue;
      }

      if (line.startsWith(':')) {
        continue;
      }

      final separator = line.indexOf(':');

      final field = separator == -1 ? line : line.substring(0, separator);

      var value = separator == -1 ? '' : line.substring(separator + 1);

      if (value.startsWith(' ')) {
        value = value.substring(1);
      }

      switch (field) {
        case 'event':
          eventName = value;
          break;

        case 'data':
          dataLines.add(value);
          break;
      }
    }

    // Process a final event even if the stream ends without a blank line.
    final finalEvent = dispatchEvent();

    if (finalEvent != null) {
      yield finalEvent;
    }
  }
}
