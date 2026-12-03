import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;

import '../models/buddy_kind.dart';
import '../rive_buddy_config.dart';

/// The animated companion. Everything is painted, so there are no image
/// assets to load and the motion stays smooth on low-end tablets.
///
/// The four documented states map like this:
/// * idle       - [BuddyMood.idle] and not talking: breathing, blinking,
///                a slow look around, a tail sway and a little wave now and
///                then.
/// * speaking   - [talking] true: the mouth moves with the voice and the
///                body gives a small greeting bounce.
/// * celebrating- [BuddyMood.celebrating]: a soft hop, waving arms, floating
///                stars and happy eyes.
/// * guiding    - [BuddyMood.guiding]: one arm points, the head tilts and the
///                attention ring breathes.
///
/// All motion is eased and slow. Nothing flashes, shakes or jumps abruptly.
class LearningBuddyView extends StatefulWidget {
  final BuddyKind kind;
  final BuddyMood mood;
  final bool talking;
  final double size;

  const LearningBuddyView({
    super.key,
    required this.kind,
    this.mood = BuddyMood.idle,
    this.talking = false,
    this.size = 96,
  });

  @override
  State<LearningBuddyView> createState() => _LearningBuddyViewState();
}

class _LearningBuddyViewState extends State<LearningBuddyView>
    with TickerProviderStateMixin {
  /// One slow six-second life loop drives breathing, blinking, looking and
  /// the occasional wave, so all the small movements feel related.
  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  late final AnimationController _mouth = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  /// A one-shot reaction used for a greeting bounce or a celebration hop.
  late final AnimationController _react = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.talking) {
      _mouth.repeat(reverse: true);
      _react.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant LearningBuddyView old) {
    super.didUpdateWidget(old);
    if (widget.talking && !_mouth.isAnimating) {
      _mouth.repeat(reverse: true);
      _react.forward(from: 0);
    } else if (!widget.talking && _mouth.isAnimating) {
      _mouth.stop();
      _mouth.value = 0;
    }
    if (widget.mood != old.mood && widget.mood != BuddyMood.idle) {
      _react.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _life.dispose();
    _mouth.dispose();
    _react.dispose();
    super.dispose();
  }

  /// A soft blink: three short windows in the six-second loop, the last two
  /// close together like a real double blink.
  double _blink(double t) {
    var value = 0.0;
    for (final point in const [0.10, 0.55, 0.585]) {
      final d = (t - point).abs() / 0.028;
      if (d < 1) value = math.max(value, 1 - d);
    }
    return value;
  }

  /// A bell-shaped window, used for the idle wave.
  double _window(double t, double start, double end) {
    if (t < start || t > end) return 0;
    final p = (t - start) / (end - start);
    return math.sin(p * math.pi);
  }

  @override
  Widget build(BuildContext context) {
    return _RiveBuddy(
      kind: widget.kind,
      mood: widget.mood,
      talking: widget.talking,
      size: widget.size,
      fallback: _paintedBuddy(context),
    );
  }

  Widget _paintedBuddy(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_life, _mouth, _react]),
      builder: (context, _) {
        final t = _life.value;
        final breathe = math.sin(t * 2 * math.pi);
        final react = Curves.easeOutCubic.transform(_react.value);
        final hop = widget.mood == BuddyMood.celebrating
            ? -math.sin(react * math.pi) * 5.5
            : -math.sin(react * math.pi) * 1.6;
        final wave = _window(t, 0.76, 0.94);
        return Transform.translate(
          offset: Offset(0, hop + breathe * 0.9),
          child: Transform.scale(
            scale: 1 + breathe * 0.014,
            child: Transform.rotate(
              angle: math.sin(t * 2 * math.pi) * 0.012,
              child: SizedBox.square(
                dimension: widget.size,
                child: CustomPaint(
                  painter: _BuddyPainter(
                    kind: widget.kind,
                    mood: widget.mood,
                    t: t,
                    mouthOpen:
                        widget.talking ? 0.25 + _mouth.value * 0.75 : 0,
                    blink: _blink(t),
                    look: math.sin(t * 2 * math.pi) * 0.55,
                    wave: wave,
                    react: react,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The Rive version of the companion: two hand-drawn artboards with idle,
/// speak and cheer animations. If the asset is missing or cannot be decoded,
/// the painted buddy is used instead, so the app never shows an empty box.
class _RiveBuddy extends StatefulWidget {
  final BuddyKind kind;
  final BuddyMood mood;
  final bool talking;
  final double size;
  final Widget fallback;

  const _RiveBuddy({
    required this.kind,
    required this.mood,
    required this.talking,
    required this.size,
    required this.fallback,
  });

  @override
  State<_RiveBuddy> createState() => _RiveBuddyState();
}

class _RiveBuddyState extends State<_RiveBuddy> {
  late final Future<bool> _ready = _load();

  Future<bool> _load() async {
    if (!RiveBuddyConfig.enabled) return false;
    try {
      await rive.RiveFile.asset('assets/rive/buddies.riv');
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.data != true) return widget.fallback;
        final artboard =
            widget.kind == BuddyKind.rexy ? 'Rexy' : 'Bleep';
        final animation = widget.mood == BuddyMood.celebrating
            ? 'cheer'
            : (widget.talking ? 'speak' : 'idle');
        return SizedBox.square(
          dimension: widget.size,
          child: rive.RiveAnimation.asset(
            'assets/rive/buddies.riv',
            artboard: artboard,
            animations: [animation],
            fit: BoxFit.contain,
            key: ValueKey('$artboard-$animation'),
          ),
        );
      },
    );
  }
}

class _BuddyPainter extends CustomPainter {
  final BuddyKind kind;
  final BuddyMood mood;
  final double t;
  final double mouthOpen;
  final double blink;
  final double look;
  final double wave;
  final double react;

  _BuddyPainter({
    required this.kind,
    required this.mood,
    required this.t,
    required this.mouthOpen,
    required this.blink,
    required this.look,
    required this.wave,
    required this.react,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.save();
    canvas.scale(s / 100);
    if (mood == BuddyMood.celebrating) {
      _glow(canvas, const Color(0xFFFFC93C));
    }
    if (mood == BuddyMood.guiding) _ring(canvas);
    _shadow(canvas);
    if (kind == BuddyKind.rexy) {
      _paintRexy(canvas);
    } else {
      _paintBleep(canvas);
    }
    if (mood == BuddyMood.celebrating) _celebrationStars(canvas);
    canvas.restore();
  }

  // ------------------------------------------------------------- helpers

  Paint _fill(Color color) => Paint()..color = color;

  Paint _gradient(Rect rect, List<Color> colors) => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    ).createShader(rect);

  Paint _outline(Color color, [double width = 2]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round;

  Paint _limb(Color color, [double width = 7]) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  void _shadow(Canvas canvas) {
    final lift = mood == BuddyMood.celebrating
        ? 0.72
        : (0.9 + math.sin(t * 4 * math.pi) * 0.08);
    canvas.drawOval(
      Rect.fromCenter(
          center: const Offset(50, 95), width: 46 * lift, height: 8 * lift),
      _fill(const Color(0x16202A44)),
    );
  }

  void _glow(Canvas canvas, Color color) {
    final rect = Rect.fromCircle(center: const Offset(50, 52), radius: 46);
    canvas.drawCircle(
      const Offset(50, 52),
      46,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: .24), color.withValues(alpha: 0)],
        ).createShader(rect),
    );
  }

  void _ring(Canvas canvas) {
    final pulse = 0.5 + 0.5 * math.sin(t * 8 * math.pi);
    canvas.drawCircle(
      const Offset(50, 54),
      38 + pulse * 2.5,
      Paint()
        ..color = kind.accent.withValues(alpha: .10 + pulse * .06)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  void _celebrationStars(Canvas canvas) {
    const spots = [
      Offset(10, 26),
      Offset(90, 26),
      Offset(13, 68),
      Offset(87, 64),
    ];
    for (var i = 0; i < spots.length; i++) {
      // Stars keep drifting up and fading in a loop, so the celebration looks
      // alive for as long as the mood lasts instead of flashing once.
      final phase = ((t * 2) + i * 0.25) % 1.0;
      final rise = -phase * 10;
      final alpha = math.sin(phase * math.pi) * 0.9;
      _star(canvas, spots[i] + Offset(0, rise), 7.5,
          const Color(0xFFFFC93C), alpha);
    }
  }

  void _star(Canvas canvas, Offset c, double r, Color color, double opacity) {
    if (opacity <= 0) return;
    final paint = Paint()..color = color.withValues(alpha: opacity);
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final radius = i.isEven ? r : r * .42;
      final angle = -math.pi / 2 + i * math.pi / 4;
      final p = c + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _limbWithHand(
      Canvas canvas, Color color, Color outline, Offset shoulder, Offset hand) {
    canvas.drawLine(shoulder, hand, _limb(outline, 10));
    canvas.drawLine(shoulder, hand, _limb(color, 7));
    canvas.drawCircle(hand, 3.6, _fill(color));
    canvas.drawCircle(hand, 3.6, _outline(outline, 1.4));
  }

  // --------------------------------------------------------------- Rexy

  void _paintRexy(Canvas canvas) {
    const outline = Color(0xFF3F7C64);
    const green = Color(0xFF7FC8A9);
    const greenLight = Color(0xFFA9E2C7);
    const greenDark = Color(0xFF62B293);
    const belly = Color(0xFFFFF4DA);
    const bellySpot = Color(0xFFF0DFB8);
    const blush = Color(0xFFF3A2AC);
    const ink = Color(0xFF2C3A46);

    final happy = mood == BuddyMood.celebrating;
    final guiding = mood == BuddyMood.guiding;

    // Tail, swaying around its base.
    final tailWag = math.sin(t * 2 * math.pi * 2) * 0.18 + (happy ? 0.12 : 0);
    canvas.save();
    canvas.translate(30, 72);
    canvas.rotate(tailWag);
    final tail = Path()
      ..moveTo(2, -6)
      ..quadraticBezierTo(-16, -10, -26, 2)
      ..quadraticBezierTo(-20, 12, 0, 8)
      ..close();
    canvas.drawPath(tail,
        _gradient(const Rect.fromLTWH(-28, -10, 30, 24), [greenDark, green]));
    canvas.drawPath(tail, _outline(outline, 1.8));
    canvas.restore();

    // Back arm (behind the body).
    _limbWithHand(canvas, greenDark, outline, const Offset(28, 54),
        const Offset(18, 66));

    // Body.
    final bodyRect = Rect.fromLTWH(26, 44, 46, 40);
    final body = RRect.fromRectAndRadius(bodyRect, const Radius.circular(20));
    canvas.drawRRect(body, _gradient(bodyRect, [greenLight, green, greenDark]));
    canvas.drawRRect(body, _outline(outline, 2));

    // Belly with soft spots.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(48, 67), width: 24, height: 22),
      _fill(belly),
    );
    for (final spot in const [Offset(44, 62), Offset(51, 70), Offset(45, 73)]) {
      canvas.drawCircle(spot, 1.6, _fill(bellySpot));
    }

    // Feet, in front of the body so they read at small sizes.
    for (final dx in [32.0, 50.0]) {
      final foot = RRect.fromRectAndRadius(
          Rect.fromLTWH(dx, 81, 16, 11), const Radius.circular(5));
      canvas.drawRRect(foot, _fill(greenDark));
      canvas.drawRRect(foot, _outline(outline, 1.6));
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(dx + 4.0 + i * 4, 90), 1.5, _fill(belly));
      }
    }

    // Spikes, tips poking above the head, bases hidden behind it.
    for (var i = 0; i < 4; i++) {
      final x = 44.0 + i * 6;
      final tip = i == 0 || i == 3 ? 6.0 : 4.0;
      final spike = Path()
        ..moveTo(x - 4, 20)
        ..quadraticBezierTo(x, tip, x + 4, 20)
        ..close();
      canvas.drawPath(spike, _fill(greenDark));
      canvas.drawPath(spike, _outline(outline, 1.4));
    }

    // Head, gently tilted.
    final headTilt = math.sin(t * 2 * math.pi) * 0.035 + (guiding ? 0.05 : 0);
    canvas.save();
    canvas.translate(56, 30);
    canvas.rotate(headTilt);
    canvas.translate(-56, -30);
    final headRect = Rect.fromCircle(center: const Offset(56, 30), radius: 20);
    canvas.drawCircle(
        const Offset(56, 30), 20, _gradient(headRect, [greenLight, green]));
    canvas.drawCircle(const Offset(56, 30), 20, _outline(outline, 2));

    // Short round snout, kept clear of the eyes.
    final snoutRect =
        Rect.fromCenter(center: const Offset(69, 37), width: 16, height: 10.5);
    canvas.drawOval(snoutRect, _fill(const Color(0xFFAEE3C9)));
    canvas.drawOval(snoutRect, _outline(outline, 1.5));
    canvas.drawCircle(const Offset(66.5, 35.5), 0.9, _fill(outline));
    canvas.drawCircle(const Offset(70.5, 35.5), 0.9, _fill(outline));

    // Cheeks.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(45, 37), width: 6, height: 4),
      _fill(blush.withValues(alpha: .45)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(63, 42), width: 5, height: 3.6),
      _fill(blush.withValues(alpha: .40)),
    );

    _rexyFace(canvas, ink, happy);

    // Mouth.
    if (mouthOpen > 0.05 || happy) {
      final h = happy ? 4.2 : 2.0 + mouthOpen * 3.0;
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(69, 40.5), width: 7.5, height: h),
        _fill(ink),
      );
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(69, 41.4 + h * .15), width: 4, height: h * .32),
        _fill(const Color(0xFFF08A9C)),
      );
    } else {
      final smile = Path()
        ..moveTo(65, 40)
        ..quadraticBezierTo(69, 43.4, 73, 40);
      canvas.drawPath(smile, _outline(ink, 1.6));
    }
    canvas.restore();

    // Front arm: waves in idle, points when guiding, waves both when happy.
    if (happy) {
      _limbWithHand(canvas, greenDark, outline, const Offset(70, 54),
          Offset(84, 34 + math.sin(t * 10 * math.pi) * 2.5));
      _limbWithHand(canvas, greenDark, outline, const Offset(28, 54),
          Offset(16, 34 + math.sin(t * 10 * math.pi + 1) * 2.5));
    } else if (guiding) {
      _limbWithHand(canvas, greenDark, outline, const Offset(70, 54),
          Offset(87, 30 + math.sin(t * 4 * math.pi) * 1.2));
      canvas.drawCircle(
          const Offset(89, 28), 4.2, _fill(const Color(0xFFFFC93C)));
      canvas.drawCircle(
          const Offset(89, 28), 4.2, _outline(const Color(0xFFE0A92E), 1));
    } else {
      _limbWithHand(
          canvas,
          greenDark,
          outline,
          const Offset(70, 54),
          Offset(81 + wave * 2, 66 - wave * 26));
    }
  }

  void _rexyFace(Canvas canvas, Color ink, bool happy) {
    const eyeY = 27.0;
    const eyes = [50.0, 60.0];
    if (happy) {
      for (final dx in eyes) {
        final arc = Path()
          ..moveTo(dx - 4, eyeY + 1)
          ..quadraticBezierTo(dx, eyeY - 3.4, dx + 4, eyeY + 1);
        canvas.drawPath(arc, _outline(ink, 2.2));
      }
    } else if (blink > .55) {
      for (final dx in eyes) {
        canvas.drawLine(
            Offset(dx - 4, eyeY), Offset(dx + 4, eyeY), _outline(ink, 2));
      }
    } else {
      for (final dx in eyes) {
        canvas.drawCircle(Offset(dx, eyeY), 5, _fill(Colors.white));
        canvas.drawCircle(Offset(dx, eyeY), 5, _outline(ink, 1.2));
        canvas.drawCircle(
          Offset(dx + look * 1.4, eyeY + 0.5),
          2.5,
          _fill(ink),
        );
        canvas.drawCircle(
          Offset(dx + look * 1.4 - 0.8, eyeY - 0.8),
          0.9,
          _fill(Colors.white),
        );
      }
    }
    // Eyebrows: raised when happy, slightly lowered when concentrating.
    final browLift = happy ? -1.8 : (mood == BuddyMood.guiding ? -0.8 : 0.0);
    for (final dx in eyes) {
      final arc = Path()
        ..moveTo(dx - 4.2, eyeY - 7.5 + browLift)
        ..quadraticBezierTo(
            dx, eyeY - 9.9 + browLift, dx + 4.2, eyeY - 7.5 + browLift);
      canvas.drawPath(arc, _outline(ink.withValues(alpha: .75), 1.5));
    }
  }

  // -------------------------------------------------------------- Bleep

  void _paintBleep(Canvas canvas) {
    const outline = Color(0xFF4A5FA8);
    const bodyLight = Color(0xFFC7D2FA);
    const body = Color(0xFFA9B8F0);
    const bodyDark = Color(0xFF8C9EE4);
    const plate = Color(0xFFF3F5FF);
    const screen = Color(0xFF2B3658);
    const glow = Color(0xFF9FE8FF);
    const accent = Color(0xFF6F8BEB);
    const warm = Color(0xFFFFC93C);

    final happy = mood == BuddyMood.celebrating;

    // Hover jets.
    for (final dx in [42.0, 58.0]) {
      final flicker = 0.7 + math.sin(t * 12 * math.pi + dx) * 0.3;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(dx, 88), width: 6, height: 7 * flicker),
        _fill(glow.withValues(alpha: .35)),
      );
    }

    // Back arm.
    _limbWithHand(canvas, bodyDark, outline, const Offset(32, 56),
        const Offset(22, 68));

    // Body.
    final bodyRect = Rect.fromLTWH(30, 44, 40, 38);
    final bodyRRect =
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(14));
    canvas.drawRRect(bodyRRect, _gradient(bodyRect, [bodyLight, body]));
    canvas.drawRRect(bodyRRect, _outline(outline, 2));

    // Chest plate with a chasing light.
    final plateRect = Rect.fromLTWH(37, 51, 26, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(plateRect, const Radius.circular(7)),
      _fill(Colors.white.withValues(alpha: .85)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plateRect, const Radius.circular(7)),
      _outline(outline, 1.3),
    );
    final step = ((t * 6) % 3).floor();
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(42 + i * 8, 58),
        2.3,
        _fill(i == step ? warm : accent.withValues(alpha: .30)),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(42, 64, 16, 3.2), const Radius.circular(2)),
      _fill(accent.withValues(alpha: .35)),
    );

    // Head.
    final headRect = Rect.fromLTWH(28, 15, 44, 31);
    final head = RRect.fromRectAndRadius(headRect, const Radius.circular(12));
    canvas.drawRRect(head, _gradient(headRect, [Colors.white, plate]));
    canvas.drawRRect(head, _outline(outline, 2));

    // Ear pods.
    for (final dx in [26.0, 74.0]) {
      canvas.drawCircle(Offset(dx, 31), 4.6, _fill(accent));
      canvas.drawCircle(Offset(dx, 31), 4.6, _outline(outline, 1.4));
      canvas.drawCircle(
          Offset(dx, 31), 1.8, _fill(Colors.white.withValues(alpha: .8)));
    }

    // Screen with a slow scan line.
    final screenRect = Rect.fromLTWH(33, 20, 34, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(screenRect, const Radius.circular(7)),
      _fill(screen),
    );
    final scanY = screenRect.top + (t * 4 % 1) * screenRect.height;
    canvas.drawRect(
      Rect.fromLTWH(screenRect.left + 2, scanY, screenRect.width - 4, 1),
      _fill(glow.withValues(alpha: .10)),
    );

    _bleepFace(canvas, glow, happy);

    // Antenna, swaying with the body.
    final sway = math.sin(t * 2 * math.pi * 1.5) * 0.10 + (happy ? 0.18 : 0);
    canvas.save();
    canvas.translate(50, 16);
    canvas.rotate(sway);
    canvas.drawLine(Offset.zero, const Offset(0, -7), _limb(outline, 4));
    canvas.drawLine(Offset.zero, const Offset(0, -7), _limb(bodyDark, 2.2));
    final pulse = 0.75 + math.sin(t * 6 * math.pi) * 0.25;
    if (mood == BuddyMood.guiding || happy) {
      canvas.drawCircle(
        const Offset(0, -10),
        7 + pulse * 2,
        _fill(warm.withValues(alpha: .22)),
      );
    }
    canvas.drawCircle(const Offset(0, -10), 3.4, _fill(warm));
    canvas.drawCircle(const Offset(0, -10), 3.4, _outline(outline, 1.2));
    canvas.restore();

    // Front arm: points when guiding, waves when happy.
    if (happy) {
      _limbWithHand(canvas, bodyDark, outline, const Offset(68, 56),
          Offset(84, 36 + math.sin(t * 10 * math.pi) * 2.5));
      _limbWithHand(canvas, bodyDark, outline, const Offset(32, 56),
          Offset(16, 36 + math.sin(t * 10 * math.pi + 1) * 2.5));
    } else if (mood == BuddyMood.guiding) {
      _limbWithHand(canvas, bodyDark, outline, const Offset(68, 56),
          Offset(87, 33 + math.sin(t * 4 * math.pi) * 1.2));
      canvas.drawCircle(const Offset(89, 31), 4, _fill(warm));
      canvas.drawCircle(const Offset(89, 31), 4, _outline(outline, 1));
    } else {
      _limbWithHand(
          canvas,
          bodyDark,
          outline,
          const Offset(68, 56),
          Offset(79 + wave * 2, 68 - wave * 24));
    }
  }

  void _bleepFace(Canvas canvas, Color glow, bool happy) {
    const eyeY = 29.0;
    if (happy) {
      for (final dx in [43.0, 57.0]) {
        final arc = Path()
          ..moveTo(dx - 3.4, eyeY + 0.8)
          ..quadraticBezierTo(dx, eyeY - 3, dx + 3.4, eyeY + 0.8);
        canvas.drawPath(arc, _outline(glow, 1.8));
      }
    } else if (blink > .55) {
      for (final dx in [43.0, 57.0]) {
        canvas.drawLine(
            Offset(dx - 3, eyeY), Offset(dx + 3, eyeY), _outline(glow, 2));
      }
    } else {
      for (final dx in [43.0, 57.0]) {
        final r = RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(dx + look * 1.2, eyeY), width: 5.6, height: 6.6),
          const Radius.circular(2.4),
        );
        canvas.drawRRect(r, _fill(glow));
      }
    }
    // Mouth: a little bar that talks with the voice.
    final h = happy ? 4.4 : 1.4 + mouthOpen * 3.4;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(50, 35.6), width: 8.5, height: h),
        const Radius.circular(2),
      ),
      _fill(glow),
    );
  }

  @override
  bool shouldRepaint(covariant _BuddyPainter old) =>
      old.kind != kind ||
      old.mood != mood ||
      old.t != t ||
      old.blink != blink ||
      old.mouthOpen != mouthOpen ||
      old.look != look ||
      old.wave != wave ||
      old.react != react;
}
