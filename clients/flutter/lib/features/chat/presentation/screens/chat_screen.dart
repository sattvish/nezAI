import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/nez_app.dart';
import '../controllers/chat_controller.dart';
import '../widgets/chat_composer.dart';
import '../widgets/connection_status.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.controller});

  final ChatController controller;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  ChatController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    unawaited(controller.initialize());
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            _buildSidebar(),
            Expanded(
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) => _buildWorkspace(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 235,
      padding: const EdgeInsets.all(22),
      decoration: const BoxDecoration(
        color: NezApp.surface,
        border: Border(right: BorderSide(color: Color(0xFF2B313B))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: NezApp.aqua.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.bubble_chart_rounded,
                  color: NezApp.aqua,
                ),
              ),
              const SizedBox(width: 11),
              const Text(
                'nez',
                style: TextStyle(
                  color: NezApp.primaryText,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 42),
          _sidebarItem(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'New conversation',
            selected: true,
            onTap: controller.clearConversation,
          ),
          const Spacer(),
          const Divider(color: Color(0xFF343B47)),
          const SizedBox(height: 12),
          const Text(
            'LOCAL AI ASSISTANT',
            style: TextStyle(
              color: NezApp.secondaryText,
              fontSize: 10,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Your assistant. Your machine. Your control.',
            style: TextStyle(
              color: NezApp.secondaryText,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? NezApp.aqua.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? NezApp.aqua : NezApp.secondaryText,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? NezApp.aqua : NezApp.primaryText,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkspace() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: controller.messages.isEmpty
              ? _buildWelcome()
              : _buildMessages(),
        ),
        if (controller.error != null) _buildError(),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: ChatComposer(
              isSending: controller.isSending,
              onSend: controller.sendMessage,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF2B313B))),
      ),
      child: Row(
        children: [
          const Text(
            'Chat',
            style: TextStyle(
              color: NezApp.primaryText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          ConnectionStatus(
            status: controller.backendStatus,
            onRetry: controller.checkConnection,
          ),
          const SizedBox(width: 20),
          IconButton(
            tooltip: 'Clear conversation',
            onPressed: controller.isSending
                ? null
                : controller.clearConversation,
            icon: const Icon(
              Icons.add_comment_outlined,
              color: NezApp.secondaryText,
              size: 19,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: NezApp.aqua.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.bubble_chart_rounded,
                color: NezApp.aqua,
                size: 34,
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'What can I help you with?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: NezApp.primaryText,
                fontSize: 25,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Ask a question, explore an idea, or work through a problem.',
              textAlign: TextAlign.center,
              style: TextStyle(color: NezApp.secondaryText, fontSize: 13),
            ),
            const SizedBox(height: 24),
            const Text(
              'Nez is running locally through your Python backend.',
              textAlign: TextAlign.center,
              style: TextStyle(color: NezApp.secondaryText, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages() {
    final messages = controller.messages;
    final visibleMessages = messages
        .where((message) => message.isUser || message.content.isNotEmpty)
        .toList();
    final showThinking = controller.isWaitingForResponse;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      itemCount: visibleMessages.length + (showThinking ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == visibleMessages.length && showThinking) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: NezApp.aqua,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  'Nez is thinking...',
                  style: TextStyle(color: NezApp.secondaryText, fontSize: 12),
                ),
              ],
            ),
          );
        }

        return MessageBubble(message: visibleMessages[index]);
      },
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  controller.error!,
                  style: const TextStyle(
                    color: NezApp.primaryText,
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Dismiss error',
                onPressed: controller.dismissError,
                icon: const Icon(Icons.close, size: 16),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
