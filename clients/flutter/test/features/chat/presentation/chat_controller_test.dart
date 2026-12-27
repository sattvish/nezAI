import 'package:flutter_test/flutter_test.dart';

import 'package:nez_desktop/features/chat/data/models/chat_message.dart';
import 'package:nez_desktop/features/chat/data/models/chat_response.dart';
import 'package:nez_desktop/features/chat/data/services/chat_api_service.dart';
import 'package:nez_desktop/features/chat/presentation/controllers/chat_controller.dart';

class FakeChatService implements ChatService {
  bool connectionAvailable = true;
  bool shouldFail = false;
  String reply = 'Hello from Nez';
  String? lastMessage;

  @override
  Future<bool> checkConnection() async => connectionAvailable;

  @override
  Future<ChatResponse> sendMessage(String message) async {
    lastMessage = message;

    if (shouldFail) {
      throw Exception('Test backend failure');
    }

    return ChatResponse(
      requestId: 'test-request',
      content: reply,
      success: true,
    );
  }
}

class FakeStreamingChatService extends FakeChatService
    implements StreamingChatService {
  final List<ChatStreamEvent> events = [];
  bool shouldFailStreaming = false;

  @override
  Stream<ChatStreamEvent> streamMessage(String message) async* {
    lastMessage = message;

    for (final event in events) {
      yield event;
    }

    if (shouldFailStreaming) {
      throw Exception('Test streaming failure');
    }
  }
}

void main() {
  group('ChatController', () {
    late FakeChatService service;
    late ChatController controller;

    setUp(() {
      service = FakeChatService();
      controller = ChatController(service);
    });

    tearDown(() {
      controller.dispose();
    });

    test('initializes and detects backend connection', () async {
      await controller.initialize();

      expect(controller.backendStatus, BackendStatus.connected);
    });

    test('detects offline backend', () async {
      service.connectionAvailable = false;

      await controller.checkConnection();

      expect(controller.backendStatus, BackendStatus.offline);
    });

    test('sends a message and stores the standard response', () async {
      await controller.sendMessage('  Hello Nez  ');

      expect(service.lastMessage, 'Hello Nez');
      expect(controller.messages, hasLength(2));
      expect(controller.messages.first.role, ChatRole.user);
      expect(controller.messages.first.content, 'Hello Nez');
      expect(controller.messages.last.role, ChatRole.assistant);
      expect(controller.messages.last.content, 'Hello from Nez');
      expect(controller.isSending, isFalse);
      expect(controller.isWaitingForResponse, isFalse);
      expect(controller.error, isNull);
    });

    test('does not send an empty message', () async {
      await controller.sendMessage('   ');

      expect(controller.messages, isEmpty);
      expect(service.lastMessage, isNull);
      expect(controller.isWaitingForResponse, isFalse);
    });

    test('keeps the user message and reports a standard failure', () async {
      service.shouldFail = true;

      await controller.sendMessage('Hello');

      expect(controller.messages, hasLength(1));
      expect(controller.error, contains('Test backend failure'));
      expect(controller.backendStatus, BackendStatus.offline);
      expect(controller.isSending, isFalse);
      expect(controller.isWaitingForResponse, isFalse);
    });

    test('clears the conversation and error', () async {
      service.shouldFail = true;
      await controller.sendMessage('Hello');

      controller.clearConversation();

      expect(controller.messages, isEmpty);
      expect(controller.error, isNull);
    });
  });

  group('ChatController streaming', () {
    late FakeStreamingChatService service;
    late ChatController controller;

    setUp(() {
      service = FakeStreamingChatService();
      controller = ChatController(service);
    });

    tearDown(() {
      controller.dispose();
    });

    test('streams tokens into one assistant message', () async {
      service.events.addAll([
        const ChatStreamEvent(type: 'start', requestId: 'stream-request'),
        const ChatStreamEvent(type: 'token', content: 'Hello'),
        const ChatStreamEvent(type: 'token', content: ' from'),
        const ChatStreamEvent(type: 'token', content: ' Nez'),
        const ChatStreamEvent(type: 'complete', requestId: 'stream-request'),
      ]);

      await controller.sendMessage('Hello Nez');

      expect(controller.messages, hasLength(2));
      expect(controller.messages.first.role, ChatRole.user);

      final assistant = controller.messages.last;

      expect(assistant.role, ChatRole.assistant);
      expect(assistant.content, 'Hello from Nez');
      expect(assistant.requestId, 'stream-request');
      expect(controller.isSending, isFalse);
      expect(controller.isWaitingForResponse, isFalse);
      expect(controller.error, isNull);
      expect(controller.backendStatus, BackendStatus.connected);
    });

    test('transitions from waiting to receiving after first token', () async {
      service.events.addAll([
        const ChatStreamEvent(type: 'start', requestId: 'stream-request'),
        const ChatStreamEvent(type: 'token', content: 'First token'),
        const ChatStreamEvent(type: 'token', content: ' second token'),
        const ChatStreamEvent(type: 'complete', requestId: 'stream-request'),
      ]);

      final waitingStates = <bool>[];

      controller.addListener(() {
        waitingStates.add(controller.isWaitingForResponse);
      });

      await controller.sendMessage('Hello');

      expect(waitingStates, contains(true));
      expect(waitingStates, contains(false));
      expect(controller.isWaitingForResponse, isFalse);
    });

    test('notifies listeners as streaming tokens arrive', () async {
      service.events.addAll([
        const ChatStreamEvent(type: 'start', requestId: 'stream-request'),
        const ChatStreamEvent(type: 'token', content: 'First'),
        const ChatStreamEvent(type: 'token', content: ' second'),
        const ChatStreamEvent(type: 'complete', requestId: 'stream-request'),
      ]);

      final receivedContents = <String>[];

      controller.addListener(() {
        final assistantMessages = controller.messages.where(
          (message) => message.role == ChatRole.assistant,
        );

        if (assistantMessages.isNotEmpty) {
          receivedContents.add(assistantMessages.first.content);
        }
      });

      await controller.sendMessage('Hello');

      expect(receivedContents, contains('First'));
      expect(receivedContents, contains('First second'));
    });

    test('preserves partial response when streaming fails', () async {
      service.events.addAll([
        const ChatStreamEvent(type: 'start', requestId: 'stream-request'),
        const ChatStreamEvent(type: 'token', content: 'Partial'),
      ]);
      service.shouldFailStreaming = true;

      await controller.sendMessage('Hello');

      expect(controller.messages, hasLength(2));
      expect(controller.messages.last.content, 'Partial');
      expect(controller.messages.last.requestId, 'stream-request');
      expect(controller.error, contains('Test streaming failure'));
      expect(controller.backendStatus, BackendStatus.offline);
      expect(controller.isSending, isFalse);
    });

    test('removes empty assistant placeholder after stream failure', () async {
      service.shouldFailStreaming = true;

      await controller.sendMessage('Hello');

      expect(controller.messages, hasLength(1));
      expect(controller.messages.first.role, ChatRole.user);
      expect(controller.error, contains('Test streaming failure'));
    });

    test('reports a stream that ends without completion', () async {
      service.events.addAll([
        const ChatStreamEvent(type: 'start', requestId: 'stream-request'),
        const ChatStreamEvent(type: 'token', content: 'Partial'),
      ]);

      await controller.sendMessage('Hello');

      expect(controller.messages, hasLength(2));
      expect(controller.messages.last.content, 'Partial');
      expect(controller.error, contains('ended unexpectedly'));
    });
  });
}
