import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/window/nez_window_service.dart';
import '../../../chat/presentation/controllers/chat_controller.dart';
import '../../../chat/data/services/chat_api_service.dart';
import '../widgets/nez_orb.dart';
import 'nez_companion_panel.dart';

class NezShell extends StatefulWidget {
  const NezShell({super.key, required this.chatService});

  final ChatService chatService;

  @override
  State<NezShell> createState() => _NezShellState();
}

class _NezShellState extends State<NezShell> {
  static const Color _statusBackground = Color(0xFF302126);
  static const Color _statusBorder = Color(0xFF493139);
  static const Color _statusText = Color(0xFFF1E9E6);

  late final ChatController _controller;

  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();

    _controller = ChatController(widget.chatService);
    unawaited(_controller.initialize());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _orbStatus {
    if (_controller.error != null) {
      return 'Something went wrong';
    }

    if (_controller.backendStatus == BackendStatus.offline) {
      return 'Offline';
    }

    if (_controller.backendStatus == BackendStatus.checking) {
      return 'Starting...';
    }

    if (_controller.isSending) {
      return _controller.isWaitingForResponse ? 'Thinking...' : 'Responding...';
    }

    return 'Ready';
  }

  Future<void> _expand() async {
    try {
      await NezWindowService.setMode('panel');

      if (!mounted) return;

      setState(() {
        _isExpanded = true;
      });
    } catch (error) {
      debugPrint('Could not expand Nez window: $error');
    }
  }

  Future<void> _collapse() async {
    try {
      await NezWindowService.setMode('orb');

      if (!mounted) return;

      setState(() {
        _isExpanded = false;
      });
    } catch (error) {
      debugPrint('Could not collapse Nez window: $error');
    }
  }

  Widget _buildTransition(Widget child, Animation<double> animation) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    final slideAnimation = Tween<Offset>(
      begin: const Offset(0.018, 0.025),
      end: Offset.zero,
    ).animate(curvedAnimation);

    return FadeTransition(
      opacity: curvedAnimation,
      child: SlideTransition(position: slideAnimation, child: child),
    );
  }

  Widget _buildOrbStatus() {
    final status = _orbStatus;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: Container(
        key: ValueKey(status),
        constraints: const BoxConstraints(maxWidth: 136),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _statusBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _statusBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _statusText,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.1,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }

  Widget _buildOrbView() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 30,
              child: NezOrb(onExpand: _expand),
            ),
            Positioned(
              bottom: 7,
              left: 0,
              right: 0,
              child: Center(child: _buildOrbStatus()),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Material(
        type: MaterialType.transparency,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          reverseDuration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: _buildTransition,
          child: _isExpanded
              ? NezCompanionPanel(
                  key: const ValueKey('nez-panel'),
                  controller: _controller,
                  onCollapse: _collapse,
                )
              : _buildOrbView(),
        ),
      ),
    );
  }
}
