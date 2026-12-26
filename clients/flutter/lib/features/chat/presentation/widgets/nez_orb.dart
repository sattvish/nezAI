import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/nez_app.dart';
import '../../../../core/window/nez_window_service.dart';

class NezOrb extends StatelessWidget {
  const NezOrb({super.key, required this.onExpand});

  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Main draggable and clickable orb.
          Center(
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
                      center: Alignment(-0.28, -0.32),
                      radius: 1.15,
                      colors: [
                        Color(0xFF405E68),
                        Color(0xFF263B45),
                        Color(0xFF17242D),
                      ],
                      stops: [0.0, 0.58, 1.0],
                    ),
                    border: Border.all(
                      color: NezApp.aqua.withValues(alpha: 0.72),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: NezApp.aqua.withValues(alpha: 0.13),
                        blurRadius: 34,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: NezApp.aqua.withValues(alpha: 0.10),
                        blurRadius: 18,
                        spreadRadius: 0,
                      ),
                      const BoxShadow(
                        color: Colors.black38,
                        blurRadius: 14,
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
                          color: NezApp.aqua.withValues(alpha: 0.10),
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
                                color: NezApp.aqua.withValues(alpha: 0.65),
                                blurRadius: 8,
                                spreadRadius: 1,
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
          ),

          // Independent close button.
          Positioned(
            top: 7,
            right: 7,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Tooltip(
                message: 'Close Nez',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      unawaited(NezWindowService.quit());
                    },
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 29,
                      height: 29,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF202A32),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.24),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
