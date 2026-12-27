import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/window/nez_window_service.dart';

class NezOrb extends StatefulWidget {
  const NezOrb({super.key, required this.onExpand});

  final VoidCallback onExpand;

  @override
  State<NezOrb> createState() => _NezOrbState();
}

class _NezOrbState extends State<NezOrb> with TickerProviderStateMixin {
  static const double _orbSize = 82;
  static const Color _orbAccent = Color(0xFFC94F46);
  static const Color _orbHighlight = Color(0xFFE0786D);

  final math.Random _random = math.Random();

  late final AnimationController _breathingController;
  late final AnimationController _gazeController;
  late final AnimationController _blinkController;

  Timer? _blinkTimer;
  Timer? _gazeTimer;

  Offset _gazeFrom = Offset.zero;
  Offset _gazeTarget = Offset.zero;
  double _eyeDriftFrom = 0;
  double _eyeDriftTarget = 0;
  double _attentionFrom = 0;
  double _attentionTarget = 0;

  bool _isHovered = false;
  bool _isPressed = false;
  bool _animationsEnabled = true;

  @override
  void initState() {
    super.initState();

    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);

    _gazeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: 1,
    );

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 125),
    );

    _scheduleNextBlink();
    _scheduleNextGaze();
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _gazeTimer?.cancel();

    _breathingController.dispose();
    _gazeController.dispose();
    _blinkController.dispose();

    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final animationsEnabled = !MediaQuery.disableAnimationsOf(context);
    if (animationsEnabled == _animationsEnabled) return;

    _animationsEnabled = animationsEnabled;

    if (animationsEnabled) {
      _breathingController.repeat(reverse: true);
      _scheduleNextBlink();
      _scheduleNextGaze();
    } else {
      _blinkTimer?.cancel();
      _gazeTimer?.cancel();
      _breathingController
        ..stop()
        ..value = 0;
      _gazeController
        ..stop()
        ..value = 1;
      _blinkController
        ..stop()
        ..value = 0;
      _gazeFrom = Offset.zero;
      _gazeTarget = Offset.zero;
      _eyeDriftFrom = 0;
      _eyeDriftTarget = 0;
      _attentionFrom = 0;
      _attentionTarget = 0;
    }
  }

  Offset get _currentGaze {
    final progress = Curves.easeInOutCubic.transform(_gazeController.value);

    return Offset.lerp(_gazeFrom, _gazeTarget, progress)!;
  }

  double get _currentEyeDrift {
    final progress = Curves.easeInOutCubic.transform(_gazeController.value);
    return _eyeDriftFrom + (_eyeDriftTarget - _eyeDriftFrom) * progress;
  }

  double get _currentAttention {
    final progress = Curves.easeInOutCubic.transform(_gazeController.value);
    return _attentionFrom + (_attentionTarget - _attentionFrom) * progress;
  }

  void _animateLook(
    Offset target, {
    double eyeDrift = 0,
    double attention = 0,
  }) {
    if (!_animationsEnabled) return;

    _gazeFrom = _currentGaze;
    _gazeTarget = Offset(
      target.dx.clamp(-1.0, 1.0),
      target.dy.clamp(-1.0, 1.0),
    );
    _eyeDriftFrom = _currentEyeDrift;
    _eyeDriftTarget = eyeDrift;
    _attentionFrom = _currentAttention;
    _attentionTarget = attention;

    _gazeController.forward(from: 0);
  }

  void _scheduleNextBlink() {
    _blinkTimer?.cancel();

    final delay = 2800 + _random.nextInt(3200);

    _blinkTimer = Timer(Duration(milliseconds: delay), () async {
      if (!mounted || !_animationsEnabled) return;

      await _blinkController.forward(from: 0);
      if (!mounted || !_animationsEnabled) return;

      await _blinkController.reverse();
      if (!mounted || !_animationsEnabled) return;

      if (_random.nextDouble() < 0.13) {
        await Future.delayed(const Duration(milliseconds: 170));
        if (!mounted || !_animationsEnabled) return;

        await _blinkController.forward(from: 0);
        if (!mounted || !_animationsEnabled) return;

        await _blinkController.reverse();
      }

      if (mounted && _animationsEnabled) {
        _scheduleNextBlink();
      }
    });
  }

  void _scheduleNextGaze() {
    _gazeTimer?.cancel();

    final delay = 2400 + _random.nextInt(3000);

    _gazeTimer = Timer(Duration(milliseconds: delay), () {
      if (!mounted || !_animationsEnabled) return;

      if (!_isHovered) {
        _animateLook(
          Offset(
            (_random.nextDouble() * 2 - 1) * 0.85,
            (_random.nextDouble() * 2 - 1) * 0.7,
          ),
          eyeDrift: (_random.nextDouble() * 2 - 1) * 0.12,
          attention: _random.nextDouble() < 0.16 ? 0.3 : 0,
        );
      }

      if (_animationsEnabled) {
        _scheduleNextGaze();
      }
    });
  }

  void _setHovered(bool value) {
    if (_isHovered == value) return;

    setState(() {
      _isHovered = value;
    });

    if (!value) {
      _animateLook(Offset.zero);
    }
  }

  void _setPressed(bool value) {
    if (_isPressed == value) return;

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final interactionScale = _isPressed
        ? 0.96
        : _isHovered
        ? 1.035
        : 1.0;

    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Center(
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              onEnter: (_) => _setHovered(true),
              onExit: (_) {
                _setHovered(false);
                _setPressed(false);
              },
              child: Listener(
                onPointerDown: (_) => _setPressed(true),
                onPointerUp: (_) => _setPressed(false),
                onPointerCancel: (_) => _setPressed(false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onExpand,
                  onPanStart: (_) {
                    unawaited(NezWindowService.startDragging());
                  },
                  child: AnimatedScale(
                    scale: interactionScale,
                    duration: _animationsEnabled
                        ? const Duration(milliseconds: 190)
                        : Duration.zero,
                    curve: Curves.easeOutCubic,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _breathingController,
                        _gazeController,
                        _blinkController,
                      ]),
                      builder: (context, child) {
                        return CustomPaint(
                          size: const Size(_orbSize, _orbSize),
                          painter: _NezCharacterPainter(
                            breathing: _breathingController.value,
                            gaze: _currentGaze,
                            eyeDrift: _currentEyeDrift,
                            attention: _currentAttention,
                            blink: _blinkController.value,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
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
                    hoverColor: _orbAccent.withValues(alpha: 0.18),
                    splashColor: _orbHighlight.withValues(alpha: 0.2),
                    highlightColor: _orbAccent.withValues(alpha: 0.24),
                    child: Ink(
                      width: 29,
                      height: 29,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF302126),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.13),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.78),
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

class _NezCharacterPainter extends CustomPainter {
  const _NezCharacterPainter({
    required this.breathing,
    required this.gaze,
    required this.eyeDrift,
    required this.attention,
    required this.blink,
  });

  final double breathing;
  final Offset gaze;
  final double eyeDrift;
  final double attention;
  final double blink;

  static const Color _surface = Color(0xFF292124);
  static const Color _burgundy = Color(0xFF48252C);
  static const Color _red = Color(0xFFC94F46);
  static const Color _highlight = Color(0xFFE0786D);
  static const Color _blue = Color(0xFF397A9B);
  static const Color _deepBlue = Color(0xFF174A67);
  static const Color _eyeWhite = Color(0xFFF1E9E6);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final breath = Curves.easeInOut.transform(breathing);

    final radius = size.width * (0.405 + breath * 0.008);

    final breathingGlow = 0.15 + breath * 0.07;

    // Warmer red ambient glow.
    canvas.drawCircle(
      center,
      radius + 8,
      Paint()
        ..color = _red.withValues(alpha: breathingGlow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // Restrained blue reflected light.
    canvas.drawCircle(
      center.translate(7, 8),
      radius * 0.9,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.75, 0.65),
          radius: 1,
          colors: [
            _blue.withValues(alpha: 0.14),
            _deepBlue.withValues(alpha: 0.055),
            Colors.transparent,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Sphere shadow.
    canvas.drawCircle(
      center.translate(0, 3),
      radius + 1,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.48)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );

    // Main sphere with brighter burgundy and crimson tones.
    final spherePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.38, -0.48),
        radius: 1.3,
        colors: [
          Color(0xFF89515A),
          Color(0xFF653640),
          _burgundy,
          _surface,
          Color(0xFF171316),
        ],
        stops: [0, 0.25, 0.52, 0.8, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, spherePaint);

    // Crimson surface reflection.
    canvas.drawCircle(
      center.translate(-radius * 0.35, -radius * 0.05),
      radius * 0.78,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _highlight.withValues(alpha: 0.20),
            _red.withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    // Fine outer rim.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _highlight.withValues(alpha: 0.32),
    );

    // Surface highlight.
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-radius * 0.24, -radius * 0.56),
        width: radius * 0.55,
        height: radius * 0.16,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.065)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    _drawEyes(canvas, center, radius);
  }

  void _drawEyes(Canvas canvas, Offset center, double radius) {
    final eyeOffsetX = radius * 0.29;
    final eyeCenterY = center.dy - radius * 0.015;

    final eyeHeight = math
        .max(
          1.8,
          radius *
              0.42 *
              (1 - attention * 0.28) *
              (1 - Curves.easeInOut.transform(blink) * 0.96),
        )
        .toDouble();

    final eyeWidth = radius * 0.205;

    // Keep gaze movement subtle by shifting the eyes themselves.
    final gazeOffset = Offset(gaze.dx * 1.2, gaze.dy * 1.1);

    _drawEye(
      canvas,
      Offset(center.dx - eyeOffsetX - eyeDrift * 0.55, eyeCenterY) +
          gazeOffset +
          Offset(-eyeDrift * 1.25, 0),
      eyeWidth,
      eyeHeight,
      -0.10,
    );

    _drawEye(
      canvas,
      Offset(center.dx + eyeOffsetX + eyeDrift * 0.55, eyeCenterY) +
          gazeOffset +
          Offset(eyeDrift * 1.25, 0),
      eyeWidth,
      eyeHeight,
      0.10,
    );
  }

  void _drawEye(
    Canvas canvas,
    Offset center,
    double width,
    double height,
    double rotation,
  ) {
    canvas.save();

    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    final eyeRect = Rect.fromCenter(
      center: Offset.zero,
      width: width,
      height: height,
    );

    final eyeRRect = RRect.fromRectAndRadius(
      eyeRect,
      Radius.circular(width / 2),
    );

    // Soft shadow beneath the eye.
    canvas.drawRRect(
      eyeRRect.shift(const Offset(0, 1.1)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // Clean white eye. No iris, pupils, dots, or internal markings.
    canvas.drawRRect(
      eyeRRect,
      Paint()
        ..color = _eyeWhite
        ..style = PaintingStyle.fill,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NezCharacterPainter oldDelegate) {
    return oldDelegate.breathing != breathing ||
        oldDelegate.gaze != gaze ||
        oldDelegate.eyeDrift != eyeDrift ||
        oldDelegate.attention != attention ||
        oldDelegate.blink != blink;
  }
}
