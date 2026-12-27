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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Material(
        type: MaterialType.transparency,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          reverseDuration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: _buildTransition,
          child: _isExpanded
              ? NezCompanionPanel(
                  key: const ValueKey('nez-panel'),
                  controller: _controller,
                  onCollapse: _collapse,
                )
              : NezOrb(key: const ValueKey('nez-orb'), onExpand: _expand),
        ),
      ),
    );
  }
}
