import 'package:flutter_test/flutter_test.dart';
import 'package:nez_desktop/features/chat/data/models/chat_response.dart';
import 'package:nez_desktop/features/chat/data/services/chat_api_service.dart';
import 'package:nez_desktop/features/chat/presentation/controllers/chat_controller.dart';
import 'package:nez_desktop/features/chat/data/models/chat_message.dart';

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

    test('sends a message and stores the response', () async {
      await controller.sendMessage('  Hello Nez  ');

      expect(service.lastMessage, 'Hello Nez');
      expect(controller.messages, hasLength(2));
      expect(controller.messages.first.role, ChatRole.user);
      expect(controller.messages.first.content, 'Hello Nez');
      expect(controller.messages.last.role, ChatRole.assistant);
      expect(controller.messages.last.content, 'Hello from Nez');
      expect(controller.isSending, isFalse);
      expect(controller.error, isNull);
    });

    test('does not send an empty message', () async {
      await controller.sendMessage('   ');

      expect(controller.messages, isEmpty);
      expect(service.lastMessage, isNull);
    });

    test('keeps the user message and reports a failure', () async {
      service.shouldFail = true;

      await controller.sendMessage('Hello');

      expect(controller.messages, hasLength(1));
      expect(controller.error, contains('Test backend failure'));
      expect(controller.backendStatus, BackendStatus.offline);
      expect(controller.isSending, isFalse);
    });

    test('clears the conversation and error', () async {
      service.shouldFail = true;
      await controller.sendMessage('Hello');

      controller.clearConversation();

      expect(controller.messages, isEmpty);
      expect(controller.error, isNull);
    });
  });
}
