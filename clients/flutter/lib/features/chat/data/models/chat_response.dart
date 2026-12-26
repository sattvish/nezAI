class ChatResponse {
  const ChatResponse({
    required this.requestId,
    required this.content,
    required this.success,
  });

  final String requestId;
  final String content;
  final bool success;

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    final requestId = json['request_id'];
    final content = json['content'];
    final success = json['success'];

    if (requestId is! String || content is! String || success is! bool) {
      throw const FormatException('Invalid chat response from backend.');
    }

    return ChatResponse(
      requestId: requestId,
      content: content,
      success: success,
    );
  }
}
