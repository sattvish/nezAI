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

      _backendStatus = BackendStatus.connected;
    } catch (exception) {
      _error = exception.toString();
      _backendStatus = BackendStatus.offline;
    } finally {
      _isSending = false;
      notifyListeners();
    }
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
