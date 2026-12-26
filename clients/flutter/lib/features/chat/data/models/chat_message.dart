enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
    this.requestId,
  });

  final ChatRole role;
  final String content;
  final DateTime timestamp;
  final String? requestId;

  bool get isUser => role == ChatRole.user;
}
