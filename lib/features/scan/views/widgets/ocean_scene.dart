import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

const _tau = math.pi * 2;

/// t = animation value من 0 إلى 1 (دورة 24 ثانية)
class OceanScene extends StatelessWidget {
  final Animation<double> t;
  const OceanScene({super.key, required this.t});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: t,
        builder: (_, _) => SizedBox.expand(
          child: CustomPaint(painter: SceneBackPainter(t.value)),
        ),
      );
}

class SceneBackPainter extends CustomPainter {
  final double t;
  SceneBackPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    _water(canvas, w, h);
    _rays(canvas, w, h);
    _jellies(canvas, w, h);
    _dolphins(canvas, w, h);
    _seaweed(canvas, w, h);
    _sand(canvas, w, h);
    _corals(canvas, w, h);
    _crabs(canvas, w, h);
  }

  // ---------------- الخلفية ----------------
  void _water(Canvas c, double w, double h) {
    final r = Rect.fromLTWH(0, 0, w, h);
    c.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3DBDEE), Color(0xFF1B88C9), Color(0xFF0E5C9E)],
        ).createShader(r),
    );
  }

  void _rays(Canvas c, double w, double h) {
    final r = Rect.fromLTWH(0, 0, w, h * .8);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white.withValues(alpha: .18), Colors.white.withValues(alpha: 0)],
      ).createShader(r);
    for (var i = 0; i < 6; i++) {
      final sway = math.sin(t * _tau + i) * .04;
      final x0 = w * (0.02 + i * 0.19);
      final p = Path()
        ..moveTo(x0, 0)
        ..lineTo(x0 + w * .10, 0)
        ..lineTo(x0 + w * (.26 + sway), h * .8)
        ..lineTo(x0 + w * (.10 + sway), h * .8)
        ..close();
      c.drawPath(p, paint);
    }
  }

  // ---------------- عشب ورمل وشعاب ----------------
  void _seaweed(Canvas c, double w, double h) {
    final base = h * .88;
    const xs = [0.03, 0.08, 0.92, 0.97, 0.15, 0.85];
    for (var i = 0; i < xs.length; i++) {
      final x = w * xs[i];
      final len = h * (0.14 + 0.05 * (i % 3));
      final path = Path()..moveTo(x, base);
      const seg = 6;
      for (var s = 1; s <= seg; s++) {
        final p = s / seg;
        path.lineTo(
            x + math.sin(t * _tau * 2 + i + p * 3) * 14 * p, base - len * p);
      }
      c.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF3DBE5A).withValues(alpha: .9),
      );
    }
  }

  void _sand(Canvas c, double w, double h) {
    final top = h * .84;
    final path = Path()
      ..moveTo(0, top + 10)
      ..quadraticBezierTo(w * .25, top - 14, w * .5, top + 4)
      ..quadraticBezierTo(w * .78, top + 22, w, top - 4)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final r = Rect.fromLTWH(0, top - 20, w, h - top + 20);
    c.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6E2AE), Color(0xFFD9B97A)],
        ).createShader(r),
    );
    // أصداف
    const shells = [
      [0.20, 0.90], [0.55, 0.935], [0.80, 0.90], [0.36, 0.96], [0.66, 0.97]
    ];
    for (final s in shells) {
      final p = Offset(w * s[0], h * s[1]);
      c.drawOval(Rect.fromCenter(center: p, width: 22, height: 14),
          Paint()..color = const Color(0xFFFFF4E2));
      c.drawArc(Rect.fromCenter(center: p, width: 16, height: 10), math.pi,
          math.pi, false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = const Color(0xFFE2C9A0));
    }
  }

  void _corals(Canvas c, double w, double h) {
    void ball(Offset o, double r, Color col) {
      final p = Paint()..color = col;
      for (var i = 0; i < 7; i++) {
        final a = i * 0.9;
        c.drawCircle(o + Offset(math.cos(a) * r * .8, math.sin(a) * r * .5),
            r * .55, p);
      }
      c.drawCircle(o, r * .7, p);
    }

    ball(Offset(w * .07, h * .88), 34, const Color(0xFFB04FD6));
    ball(Offset(w * .93, h * .87), 30, const Color(0xFFE67FB4));
    ball(Offset(w * .32, h * .955), 20, const Color(0xFFFF9A52));

    final br = Paint()
      ..color = const Color(0xFFFF8A3D)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    _branch(c, Offset(w * .20, h * .90), -math.pi / 2, 26, 4, br);
    _branch(c, Offset(w * .78, h * .92), -math.pi / 2, 22, 4,
        br..color = const Color(0xFFFFB347));
  }

  void _branch(Canvas c, Offset p, double a, double len, int d, Paint paint) {
    if (d == 0) return;
    final e = p + Offset(math.cos(a), math.sin(a)) * len;
    paint.strokeWidth = d * 2.6;
    c.drawLine(p, e, paint);
    _branch(c, e, a - .5, len * .74, d - 1, paint);
    _branch(c, e, a + .5, len * .74, d - 1, paint);
  }

  // ---------------- القناديل ----------------
  void _jellies(Canvas c, double w, double h) {
    const js = [
      [0.78, 0.28, 34.0, 0.0],
      [0.18, 0.42, 22.0, 1.7],
      [0.52, 0.16, 18.0, 3.1],
    ];
    for (final j in js) {
      final x = w * j[0] + math.sin(t * _tau + j[3]) * 18;
      final y = h * j[1] + math.sin(t * _tau * 2 + j[3]) * 14;
      _jelly(c, Offset(x, y), j[2], t * _tau * 12 + j[3]);
    }
  }

  void _jelly(Canvas c, Offset pos, double r, double ph) {
    final pulse = 1 + .12 * math.sin(ph);
    final tp = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .09
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFA06B).withValues(alpha: .75);
    for (var k = -3; k <= 3; k++) {
      final x0 = pos.dx + k * r * .26;
      final path = Path()..moveTo(x0, pos.dy);
      for (var s = 1; s <= 5; s++) {
        final p = s / 5;
        path.lineTo(x0 + math.sin(ph * .7 + p * 4 + k) * r * .18 * p,
            pos.dy + p * r * 2.2);
      }
      c.drawPath(path, tp);
    }
    final bell = Rect.fromCenter(
        center: pos, width: r * 2, height: r * 2 * pulse);
    c.drawArc(
      bell,
      math.pi,
      math.pi,
      true,
      Paint()
        ..shader = const RadialGradient(
                colors: [Color(0xFFFFD79A), Color(0xFFFF8A3D)])
            .createShader(bell),
    );
    c.drawCircle(pos + Offset(-r * .35, -r * .35 * pulse), r * .12,
        Paint()..color = Colors.white.withValues(alpha: .6));
  }

  // ---------------- الدلافين ----------------
  void _dolphins(Canvas c, double w, double h) {
    const ds = [
      [1.0, 0.22, 1.0, 0.0],
      [-1.0, 0.46, 0.8, 0.5],
    ];
    for (final d in ds) {
      final dir = d[0], sc = d[2] * .9;
      final prog = (t * 2 + d[3]) % 1.0;
      final x = dir > 0 ? -.2 * w + prog * 1.4 * w : 1.2 * w - prog * 1.4 * w;
      final y = h * d[1] + math.sin(prog * _tau * 2) * h * .05;
      final slope = math.cos(prog * _tau * 2) * .35 +
          math.sin(t * _tau * 12) * .04;
      c.save();
      c.translate(x, y);
      c.scale(dir * sc, sc);
      c.rotate(slope);
      _dolphin(c);
      c.restore();
    }
  }

  void _dolphin(Canvas c) {
    final body = Path()
      ..moveTo(55, 0)
      ..cubicTo(40, -22, 0, -30, -35, -12)
      ..cubicTo(-50, -6, -60, -10, -72, -24)
      ..lineTo(-62, -2)
      ..lineTo(-74, 18)
      ..cubicTo(-58, 10, -48, 10, -35, 10)
      ..cubicTo(-5, 24, 35, 18, 55, 0)
      ..close();
    c.drawPath(body, Paint()..color = const Color(0xFF2F6FB5));

    final belly = Path()
      ..moveTo(52, 2)
      ..cubicTo(35, 18, -5, 22, -33, 9)
      ..cubicTo(-5, 8, 30, 6, 52, 2)
      ..close();
    c.drawPath(belly, Paint()..color = const Color(0xFFEAF4FF));

    final fin = Paint()..color = const Color(0xFF245C9C);
    c.drawPath(
        Path()
          ..moveTo(-5, -26)
          ..lineTo(-24, -44)
          ..lineTo(-26, -14)
          ..close(),
        fin);
    c.drawPath(
        Path()
          ..moveTo(15, 8)
          ..lineTo(0, 30)
          ..lineTo(26, 12)
          ..close(),
        fin);
    c.drawCircle(const Offset(36, -6), 2.8, Paint()..color = Colors.black87);
    c.drawCircle(const Offset(37, -7), .9, Paint()..color = Colors.white);
  }

  // ---------------- السراطين ----------------
  void _crabs(Canvas c, double w, double h) {
    const cs = [
      [0.25, 0.915, 1.0, 0.0],
      [0.50, 0.95, 0.8, 1.3],
      [0.72, 0.925, 0.9, 2.4],
    ];
    for (final k in cs) {
      final x = w * k[0] + math.sin(t * _tau + k[3]) * w * .10;
      _crab(c, Offset(x, h * k[1]), k[2], t * _tau * 40 + k[3] * 40);
    }
  }

  void _crab(Canvas c, Offset pos, double s, double ph) {
    c.save();
    c.translate(pos.dx, pos.dy);
    c.scale(s);
    final wig = math.sin(ph);
    final leg = Paint()
      ..color = const Color(0xFFE2452F)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final body = Paint()..color = const Color(0xFFF05A3A);

    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        final y0 = i * 5.0 - 2;
        c.drawLine(Offset(side * 12, y0),
            Offset(side * 23, y0 + 8 + wig * 3 * (i.isEven ? 1 : -1)), leg);
      }
      c.drawLine(Offset(side * 12, -4), Offset(side * 19, -11), leg);
      c.drawCircle(Offset(side * 21, -13 + wig * 2), 6, body);
    }
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 32, height: 22), body);
    c.drawOval(Rect.fromCenter(center: const Offset(0, 4), width: 24, height: 10),
        Paint()..color = const Color(0xFFFFB067));
    for (final side in [-1.0, 1.0]) {
      c.drawLine(Offset(side * 5, -9), Offset(side * 6, -15), leg);
      c.drawCircle(Offset(side * 6, -17), 4, Paint()..color = Colors.white);
      c.drawCircle(Offset(side * 6, -17), 2, Paint()..color = Colors.black);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant SceneBackPainter old) => old.t != t;
}