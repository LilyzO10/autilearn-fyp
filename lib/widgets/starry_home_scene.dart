import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A small, original night-garden illustration for the AutiLearn welcome tab.
/// It borrows the movement and palette of painted night skies without using
/// the supplied painting as a full-screen image.
class StarryHomeScene extends StatelessWidget {
  final Widget child;

  const StarryHomeScene({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: CustomPaint(
        painter: _NightGardenPainter(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0x668AA6C6), width: 1.2),
            borderRadius: BorderRadius.circular(34),
          ),
          child: child,
        ),
      ),
    );
  }
}

class StarryBeginButton extends StatelessWidget {
  final VoidCallback onPressed;

  const StarryBeginButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Play and begin learning',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            height: 66,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFE89B), Color(0xFFF2CB62)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFFFF5D7), width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x26344262),
                  blurRadius: 0,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CustomPaint(size: Size(24, 24), painter: _PlayGlyph()),
                const SizedBox(width: 12),
                const Text(
                  'PLAY',
                  style: TextStyle(
                    color: Color(0xFF263657),
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(width: 10),
                const CustomPaint(size: Size(18, 18), painter: _SmallStar()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayGlyph extends CustomPainter {
  const _PlayGlyph();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF34486A);
    final path = Path()
      ..moveTo(size.width * .31, size.height * .17)
      ..quadraticBezierTo(size.width * .25, size.height * .12,
          size.width * .25, size.height * .25)
      ..lineTo(size.width * .25, size.height * .75)
      ..quadraticBezierTo(size.width * .25, size.height * .9,
          size.width * .39, size.height * .82)
      ..lineTo(size.width * .81, size.height * .56)
      ..quadraticBezierTo(size.width * .94, size.height * .49,
          size.width * .81, size.height * .42)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PlayGlyph oldDelegate) => false;
}

class _SmallStar extends CustomPainter {
  const _SmallStar();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFB8862F);
    final path = Path()
      ..moveTo(size.width * .5, 0)
      ..quadraticBezierTo(size.width * .57, size.height * .42,
          size.width, size.height * .5)
      ..quadraticBezierTo(size.width * .57, size.height * .58,
          size.width * .5, size.height)
      ..quadraticBezierTo(size.width * .43, size.height * .58, 0,
          size.height * .5)
      ..quadraticBezierTo(size.width * .43, size.height * .42,
          size.width * .5, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SmallStar oldDelegate) => false;
}

class _NightGardenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF354C70), Color(0xFF263A5B), Color(0xFF1F3150)],
        ).createShader(rect),
    );

    canvas.drawCircle(
      Offset(w * .77, h * .25),
      w * .26,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF7E96B7).withValues(alpha: .25),
            const Color(0xFF7E96B7).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(
          center: Offset(w * .77, h * .25),
          radius: w * .26,
        )),
    );

    _paintBrushSwirl(canvas, w * .12, h * .26, .72);
    _paintBrushSwirl(canvas, w * .83, h * .17, .52);
    _paintStars(canvas, w, h);
    _paintHills(canvas, w, h);
  }

  void _paintBrushSwirl(
    Canvas canvas,
    double cx,
    double cy,
    double scale,
  ) {
    for (var i = 0; i < 3; i++) {
      final inset = i * 9.0;
      final path = Path()
        ..moveTo(cx - 54 * scale + inset, cy + 18 * scale)
        ..cubicTo(
          cx - 22 * scale,
          cy - 27 * scale - inset,
          cx + 37 * scale,
          cy - 22 * scale - inset,
          cx + 43 * scale,
          cy + 7 * scale,
        )
        ..cubicTo(
          cx + 50 * scale,
          cy + 37 * scale,
          cx + 12 * scale,
          cy + 51 * scale,
          cx - 6 * scale,
          cy + 28 * scale,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = (i.isEven
                  ? const Color(0xFF91A9C7)
                  : const Color(0xFF6583A7))
              .withValues(alpha: .26 - i * .035)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintStars(Canvas canvas, double w, double h) {
    final points = [
      Offset(w * .17, h * .18),
      Offset(w * .32, h * .32),
      Offset(w * .72, h * .12),
      Offset(w * .88, h * .36),
      Offset(w * .67, h * .49),
      Offset(w * .12, h * .48),
    ];
    final paint = Paint()..color = const Color(0xFFEBCB79);
    for (var i = 0; i < points.length; i++) {
      final radius = i.isEven ? 2.4 : 1.7;
      canvas.drawCircle(points[i], radius, paint);
      if (i == 0 || i == 3) {
        final center = points[i];
        final sparkle = Paint()
          ..color = const Color(0x88F4DB9B)
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(center.dx, center.dy - 6),
          Offset(center.dx, center.dy + 6),
          sparkle,
        );
        canvas.drawLine(
          Offset(center.dx - 6, center.dy),
          Offset(center.dx + 6, center.dy),
          sparkle,
        );
      }
    }
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * .84, h * .45), radius: 13),
      -math.pi * .35,
      math.pi * 1.55,
      false,
      Paint()
        ..color = const Color(0xFFE5D3A6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  void _paintHills(Canvas canvas, double w, double h) {
    final farHill = Path()
      ..moveTo(0, h * .83)
      ..cubicTo(w * .2, h * .72, w * .37, h * .8, w * .52, h * .84)
      ..cubicTo(w * .72, h * .89, w * .86, h * .73, w, h * .79)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFF344966));

    final nearHill = Path()
      ..moveTo(0, h * .9)
      ..cubicTo(w * .22, h * .83, w * .39, h * .92, w * .59, h * .91)
      ..cubicTo(w * .77, h * .9, w * .89, h * .82, w, h * .88)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = const Color(0xFF283B55));

    // A simple, organic cypress silhouette anchors the landscape.
    final tree = Path()
      ..moveTo(w * .12, h * .96)
      ..cubicTo(w * .1, h * .82, w * .17, h * .77, w * .14, h * .67)
      ..cubicTo(w * .2, h * .75, w * .19, h * .8, w * .23, h * .87)
      ..cubicTo(w * .22, h * .81, w * .28, h * .77, w * .29, h * .74)
      ..cubicTo(w * .3, h * .84, w * .27, h * .9, w * .31, h * .96)
      ..close();
    canvas.drawPath(tree, Paint()..color = const Color(0xFF20334B));
  }

  @override
  bool shouldRepaint(covariant _NightGardenPainter oldDelegate) => false;
}
