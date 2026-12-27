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
    return Container(
      width: 440,
      height: 640,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.48),
            blurRadius: 30,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: _primaryRed.withValues(alpha: 0.045),
            blurRadius: 32,
            spreadRadius: -5,
          ),
        ],
      ),
      child: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          return Column(
            children: [
              _buildEntrance(
                animation: _headerAnimation,
                begin: const Offset(0, -0.025),
                child: _buildHeader(),
              ),
              Expanded(
                child: _buildEntrance(
                  animation: _contentAnimation,
                  child: widget.controller.messages.isEmpty
                      ? _buildWelcome()
                      : _buildMessages(),
                ),
              ),
              if (widget.controller.error != null) _buildError(),
              _buildEntrance(
                animation: _composerAnimation,
                begin: const Offset(0, 0.04),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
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
          color: _surface,
          border: Border(bottom: BorderSide(color: _border)),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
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
            const Spacer(),
            ConnectionStatus(
              status: widget.controller.backendStatus,
              onRetry: widget.controller.checkConnection,
              compact: true,
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Collapse to orb',
              onPressed: widget.onCollapse,
              style: IconButton.styleFrom(foregroundColor: _secondaryText),
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
            IconButton(
              tooltip: 'Quit Nez',
              onPressed: NezWindowService.quit,
              style: IconButton.styleFrom(foregroundColor: _secondaryText),
              icon: const Icon(Icons.close_rounded, size: 19),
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

  Widget _buildMessages() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      itemCount:
          widget.controller.messages.length +
          (widget.controller.isSending ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == widget.controller.messages.length) {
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

        return MessageBubble(message: widget.controller.messages[index]);
      },
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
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
