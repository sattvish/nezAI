class ChatRequest {
  const ChatRequest({required this.message});

  final String message;

  Map<String, dynamic> toJson() => {'message': message};
}
