import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/window/nez_window_service.dart';
import '../../../chat/presentation/controllers/chat_controller.dart';
import '../../../chat/presentation/widgets/chat_composer.dart';
import '../../../chat/presentation/widgets/connection_status.dart';
import '../../../chat/presentation/widgets/message_bubble.dart';

class NezCompanionPanel extends StatefulWidget {
  const NezCompanionPanel({
    super.key,
    required this.controller,
    required this.onCollapse,
  });

  final ChatController controller;
  final VoidCallback onCollapse;

  @override
  State<NezCompanionPanel> createState() => _NezCompanionPanelState();
}

class _NezCompanionPanelState extends State<NezCompanionPanel>
    with SingleTickerProviderStateMixin {
  static const Color _background = Color(0xFF181316);
  static const Color _surface = Color(0xFF24191E);
  static const Color _raisedSurface = Color(0xFF342128);
  static const Color _primaryRed = Color(0xFFC94F46);
  static const Color _highlightRed = Color(0xFFE0786D);
  static const Color _primaryText = Color(0xFFF1E9E6);
  static const Color _secondaryText = Color(0xFFBDAEAD);
  static const Color _border = Color(0xFF493139);

  late final AnimationController _entranceController;
  late final Animation<double> _headerAnimation;
  late final Animation<double> _contentAnimation;
  late final Animation<double> _composerAnimation;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _headerAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
    );

    _contentAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.12, 0.82, curve: Curves.easeOutCubic),
    );

    _composerAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.28, 1.0, curve: Curves.easeOutCubic),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Widget _buildEntrance({
    required Animation<double> animation,
    required Widget child,
    Offset begin = const Offset(0, 0.035),
  }) {
    final slide = Tween<Offset>(
      begin: begin,
      end: Offset.zero,
    ).animate(animation);

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(position: slide, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        // The native window shrinks to orb dimensions before AnimatedSwitcher
        // finishes removing the outgoing panel. Do not lay out panel content
        // inside that temporary, unusably small window.
        if (width < 220 || height < 220) {
          return const SizedBox.expand();
        }

        final compactHeader = width < 400;
        final compactWelcome = height < 380;
        final compactSpacing = width < 420 || height < 480;

        return SizedBox(
          width: width,
          height: height,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _border, width: 1),
            ),
            child: AnimatedBuilder(
              animation: widget.controller,
              builder: (context, _) {
                return Column(
                  children: [
                    _buildEntrance(
                      animation: _headerAnimation,
                      begin: const Offset(0, -0.025),
                      child: _buildHeader(compact: compactHeader),
                    ),
                    Expanded(
                      child: _buildEntrance(
                        animation: _contentAnimation,
                        child: widget.controller.messages.isEmpty
                            ? _buildWelcome(compact: compactWelcome)
                            : _buildMessages(compact: compactSpacing),
                      ),
                    ),
                    if (widget.controller.error != null && height >= 300)
                      _buildError(compact: compactSpacing),
                    _buildEntrance(
                      animation: _composerAnimation,
                      begin: const Offset(0, 0.04),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          compactSpacing ? 8 : 12,
                          compactSpacing ? 6 : 8,
                          compactSpacing ? 8 : 12,
                          compactSpacing ? 8 : 14,
                        ),
                        child: ChatComposer(
                          isSending: widget.controller.isSending,
                          onSend: widget.controller.sendMessage,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader({required bool compact}) {
    return GestureDetector(
      onPanStart: (_) {
        unawaited(NezWindowService.startDragging());
      },
      child: Container(
        height: compact ? 54 : 62,
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 15),
        decoration: const BoxDecoration(
          color: _surface,
          border: Border(bottom: BorderSide(color: _border)),
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 28 : 32,
              height: compact ? 28 : 32,
              decoration: BoxDecoration(
                color: _raisedSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _primaryRed.withValues(alpha: 0.38)),
              ),
              child: const Icon(
                Icons.bubble_chart_rounded,
                color: _highlightRed,
                size: 21,
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 10),
              const Text(
                'nez',
                style: TextStyle(
                  color: _primaryText,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
            const Spacer(),
            if (!compact) ...[
              ConnectionStatus(
                status: widget.controller.backendStatus,
                onRetry: widget.controller.checkConnection,
                compact: true,
              ),
              const SizedBox(width: 4),
            ],
            IconButton(
              tooltip: 'Collapse to orb',
              onPressed: widget.onCollapse,
              style: IconButton.styleFrom(
                foregroundColor: _secondaryText,
                minimumSize: Size(compact ? 40 : 48, compact ? 40 : 48),
                padding: EdgeInsets.all(compact ? 6 : 8),
                visualDensity: compact
                    ? VisualDensity.compact
                    : VisualDensity.standard,
                hoverColor: _primaryRed.withValues(alpha: 0.12),
                highlightColor: _primaryRed.withValues(alpha: 0.18),
              ),
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            IconButton(
              tooltip: 'Quit Nez',
              onPressed: NezWindowService.quit,
              style: IconButton.styleFrom(
                foregroundColor: _secondaryText,
                minimumSize: Size(compact ? 40 : 48, compact ? 40 : 48),
                padding: EdgeInsets.all(compact ? 6 : 8),
                visualDensity: compact
                    ? VisualDensity.compact
                    : VisualDensity.standard,
                hoverColor: _primaryRed.withValues(alpha: 0.12),
                highlightColor: _primaryRed.withValues(alpha: 0.18),
              ),
              icon: const Icon(Icons.close_rounded, size: 19),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome({required bool compact}) {
    if (compact) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'What can I help with?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _primaryText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: _raisedSurface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _primaryRed.withValues(alpha: 0.32)),
                boxShadow: [
                  BoxShadow(
                    color: _primaryRed.withValues(alpha: 0.10),
                    blurRadius: 20,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(
                Icons.bubble_chart_rounded,
                color: _highlightRed,
                size: 31,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'What can I help with?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _primaryText,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ask Nez anything. Your assistant runs locally on your machine.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _secondaryText,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages({required bool compact}) {
    final messages = widget.controller.messages;
    final visibleMessages = messages
        .where((message) => message.isUser || message.content.isNotEmpty)
        .toList();
    final showThinking = widget.controller.isWaitingForResponse;

    return ListView.builder(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 10 : 16,
      ),
      itemCount: visibleMessages.length + (showThinking ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == visibleMessages.length && showThinking) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _primaryRed,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Nez is thinking...',
                  style: TextStyle(color: _secondaryText, fontSize: 12),
                ),
              ],
            ),
          );
        }

        return MessageBubble(message: visibleMessages[index]);
      },
    );
  }

  Widget _buildError({required bool compact}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 8 : 12,
        0,
        compact ? 8 : 12,
        compact ? 4 : 6,
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _primaryRed.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: _primaryRed.withValues(alpha: 0.38)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: _highlightRed, size: 17),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.controller.error!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _primaryText, fontSize: 11),
              ),
            ),
            IconButton(
              tooltip: 'Dismiss error',
              onPressed: widget.controller.dismissError,
              style: IconButton.styleFrom(foregroundColor: _secondaryText),
              icon: const Icon(Icons.close, size: 15),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
