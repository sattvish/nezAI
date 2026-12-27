import 'package:flutter/foundation.dart';

import '../../data/models/chat_message.dart';
import '../../data/services/chat_api_service.dart';

enum BackendStatus { checking, connected, offline }

class ChatController extends ChangeNotifier {
  ChatController(this._service);

  final ChatService _service;

  final List<ChatMessage> _messages = [];

  List<ChatMessage> get messages => List.unmodifiable(_messages);

  BackendStatus _backendStatus = BackendStatus.checking;
  BackendStatus get backendStatus => _backendStatus;

  bool _isSending = false;
  bool get isSending => _isSending;

  /// True while waiting for the first assistant response token.
  bool get isWaitingForResponse {
    if (!_isSending || _messages.isEmpty) return false;

    final latestMessage = _messages.last;
    return latestMessage.isUser || latestMessage.content.isEmpty;
  }

  String? _error;
  String? get error => _error;

  Future<void> initialize() => checkConnection();

  Future<void> checkConnection() async {
    _backendStatus = BackendStatus.checking;
    notifyListeners();

    try {
      final connected = await _service.checkConnection();
      _backendStatus = connected
          ? BackendStatus.connected
          : BackendStatus.offline;
    } catch (_) {
      _backendStatus = BackendStatus.offline;
    }

    notifyListeners();
  }

  Future<void> sendMessage(String rawMessage) async {
    final message = rawMessage.trim();

    if (message.isEmpty || _isSending) return;

    _messages.add(
      ChatMessage(
        role: ChatRole.user,
        content: message,
        timestamp: DateTime.now(),
      ),
    );

    _isSending = true;
    _error = null;
    notifyListeners();

    try {
      if (_service is StreamingChatService) {
        await _sendStreamingMessage(_service as StreamingChatService, message);
      } else {
        await _sendStandardMessage(message);
      }

      _backendStatus = BackendStatus.connected;
    } catch (exception) {
      _error = exception.toString();
      _backendStatus = BackendStatus.offline;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<void> _sendStandardMessage(String message) async {
    final response = await _service.sendMessage(message);

    if (!response.success) {
      throw Exception('The backend could not complete this request.');
    }

    _messages.add(
      ChatMessage(
        role: ChatRole.assistant,
        content: response.content,
        timestamp: DateTime.now(),
        requestId: response.requestId,
      ),
    );

    notifyListeners();
  }

  Future<void> _sendStreamingMessage(
    StreamingChatService service,
    String message,
  ) async {
    final assistantIndex = _messages.length;

    _messages.add(
      ChatMessage(
        role: ChatRole.assistant,
        content: '',
        timestamp: DateTime.now(),
      ),
    );

    var receivedCompletion = false;

    try {
      await for (final event in service.streamMessage(message)) {
        switch (event.type) {
          case 'start':
            _updateAssistantMessage(assistantIndex, requestId: event.requestId);
            break;

          case 'token':
            final content = event.content;

            if (content == null) {
              throw Exception('The streaming response contains no content.');
            }

            _updateAssistantMessage(assistantIndex, appendedContent: content);
            break;

          case 'complete':
            receivedCompletion = true;

            if (event.requestId != null) {
              _updateAssistantMessage(
                assistantIndex,
                requestId: event.requestId,
              );
            }
            break;

          default:
            throw Exception(
              'The backend sent an unknown streaming event: ${event.type}',
            );
        }
      }

      if (!receivedCompletion) {
        throw Exception('The response stream ended unexpectedly.');
      }
    } catch (_) {
      if (_messages[assistantIndex].content.isEmpty) {
        _messages.removeAt(assistantIndex);
      }

      rethrow;
    }
  }

  void _updateAssistantMessage(
    int index, {
    String? appendedContent,
    String? requestId,
  }) {
    if (index < 0 || index >= _messages.length) return;

    final current = _messages[index];

    _messages[index] = ChatMessage(
      role: ChatRole.assistant,
      content: current.content + (appendedContent ?? ''),
      timestamp: current.timestamp,
      requestId: requestId ?? current.requestId,
    );

    notifyListeners();
  }

  void clearConversation() {
    if (_isSending) return;

    _messages.clear();
    _error = null;
    notifyListeners();
  }

  void dismissError() {
    _error = null;
    notifyListeners();
  }
}
