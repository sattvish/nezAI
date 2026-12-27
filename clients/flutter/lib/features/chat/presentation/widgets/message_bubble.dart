import 'package:material_ui/material_ui.dart';

import '../../data/models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ChatMessage message;

  static const Color _userSurface = Color(0xFF342128);
  static const Color _assistantSurface = Color(0xFF24191E);
  static const Color _primaryRed = Color(0xFFC94F46);
  static const Color _highlightRed = Color(0xFFE0786D);
  static const Color _primaryText = Color(0xFFF1E9E6);
  static const Color _secondaryText = Color(0xFFBDAEAD);
  static const Color _border = Color(0xFF493139);

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 9),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: isUser ? _userSurface : _assistantSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isUser ? _primaryRed.withValues(alpha: 0.30) : _border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isUser ? 'You' : 'Nez',
                style: TextStyle(
                  color: isUser ? _highlightRed : _secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              SelectableText(
                message.content,
                style: const TextStyle(
                  color: _primaryText,
                  height: 1.55,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
