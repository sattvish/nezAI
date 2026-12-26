import 'package:material_ui/material_ui.dart';

import '../../../../app/nez_app.dart';
import '../../data/models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ChatMessage message;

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
            color: isUser ? const Color(0xFF263B3D) : NezApp.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isUser
                  ? NezApp.aqua.withValues(alpha: 0.2)
                  : const Color(0xFF2B313B),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isUser ? 'You' : 'Nez',
                style: TextStyle(
                  color: isUser ? NezApp.aqua : NezApp.violet,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              SelectableText(
                message.content,
                style: const TextStyle(
                  color: NezApp.primaryText,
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
