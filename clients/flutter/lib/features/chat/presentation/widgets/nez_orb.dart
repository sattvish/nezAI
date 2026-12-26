import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/nez_app.dart';
import '../../../../core/window/nez_window_service.dart';

class NezOrb extends StatelessWidget {
  const NezOrb({super.key, required this.onExpand});

  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onExpand,
        onPanStart: (_) {
          unawaited(NezWindowService.startDragging());
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [
                  Color(0xFF354C55),
                  Color(0xFF1D2932),
                  Color(0xFF101820),
                ],
                stops: [0.0, 0.58, 1.0],
              ),
              border: Border.all(
                color: NezApp.aqua.withValues(alpha: 0.75),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: NezApp.aqua.withValues(alpha: 0.25),
                  blurRadius: 24,
                  spreadRadius: 3,
                ),
                const BoxShadow(
                  color: Colors.black54,
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: NezApp.aqua.withValues(alpha: 0.12),
                  ),
                ),
                const Icon(
                  Icons.bubble_chart_rounded,
                  color: NezApp.aqua,
                  size: 34,
                ),
                Positioned(
                  right: 13,
                  bottom: 13,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: NezApp.aqua,
                      boxShadow: [
                        BoxShadow(
                          color: NezApp.aqua.withValues(alpha: 0.7),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
