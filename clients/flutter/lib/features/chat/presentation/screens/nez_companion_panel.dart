import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/nez_app.dart';
import '../../../../core/window/nez_window_service.dart';
import '../../../chat/presentation/controllers/chat_controller.dart';
import '../../../chat/presentation/widgets/chat_composer.dart';
import '../../../chat/presentation/widgets/connection_status.dart';
import '../../../chat/presentation/widgets/message_bubble.dart';

class NezCompanionPanel extends StatelessWidget {
  const NezCompanionPanel({
    super.key,
    required this.controller,
    required this.onCollapse,
  });

  final ChatController controller;
  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 440,
      height: 640,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: NezApp.background,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF343B47), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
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
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
                child: ChatComposer(
                  isSending: controller.isSending,
                  onSend: controller.sendMessage,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return GestureDetector(
      onPanStart: (_) {
        unawaited(NezWindowService.startDragging());
      },
      child: Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: const BoxDecoration(
          color: NezApp.surface,
          border: Border(bottom: BorderSide(color: Color(0xFF2B313B))),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: NezApp.aqua.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bubble_chart_rounded,
                color: NezApp.aqua,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'nez',
              style: TextStyle(
                color: NezApp.primaryText,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            const Spacer(),
            ConnectionStatus(
              status: controller.backendStatus,
              onRetry: controller.checkConnection,
              compact: true,
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Collapse to orb',
              onPressed: onCollapse,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: NezApp.secondaryText,
              ),
            ),
            IconButton(
              tooltip: 'Quit Nez',
              onPressed: NezWindowService.quit,
              icon: const Icon(
                Icons.close_rounded,
                color: NezApp.secondaryText,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: NezApp.aqua.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.bubble_chart_rounded,
                color: NezApp.aqua,
                size: 30,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'What can I help with?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: NezApp.primaryText,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ask Nez anything. Your assistant runs locally on your machine.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: NezApp.secondaryText,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      itemCount: controller.messages.length + (controller.isSending ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == controller.messages.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: NezApp.aqua,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Nez is thinking...',
                  style: TextStyle(color: NezApp.secondaryText, fontSize: 12),
                ),
              ],
            ),
          );
        }

        return MessageBubble(message: controller.messages[index]);
      },
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                controller.error!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: NezApp.primaryText, fontSize: 11),
              ),
            ),
            IconButton(
              tooltip: 'Dismiss error',
              onPressed: controller.dismissError,
              icon: const Icon(Icons.close, size: 15),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
