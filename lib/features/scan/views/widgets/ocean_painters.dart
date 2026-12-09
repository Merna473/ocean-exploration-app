import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Procedural bathymetry terrain (rainbow height-map look)
class BathymetryPainter extends CustomPainter {
  static const _rows = 48;
  static const _cols = 90;

   static const _stops = <double>[0.00, 0.18, 0.36, 0.52, 0.68, 0.84, 1.00];

  static const _rampColors = <Color>[
    Color(0xFF0A1F5C),
    Color(0xFF1565C0),
    Color(0xFF26C6DA),
    Color(0xFF2ECC71),
    Color(0xFFFFD60A),
    Color(0xFFFF8F00),
    Color(0xFFE53935),
  ];

  static Color _color(double h) {
    for (var i = 0; i < _stops.length - 1; i++) {
      if (h <= _stops[i + 1]) {
        final t = (h - _stops[i]) / (_stops[i + 1] - _stops[i]);
        return Color.lerp(
          _rampColors[i],
          _rampColors[i + 1],
          t.clamp(0.0, 1.0),
        )!;
      }
    }
    return _rampColors.last;
  }
  static double _g(double u, double z, double cu, double cz, double s) =>
      math.exp(-((u - cu) * (u - cu) + (z - cz) * (z - cz)) / (2 * s * s));

  static double _height(double u, double z) {
    final env = _g(u, z, .25, .45, .22) +
        _g(u, z, .72, .78, .20) +
        _g(u, z, .50, .20, .18) * .6 +
        _g(u, z, .95, .90, .15) * .8;
    final n = ((math.sin(u * 23 + z * 7) +
                    math.sin(u * 11 - z * 17) * .8 +
                    math.sin(u * 41 + z * 29) * .5) /
                2.3) *
            .5 +
        .5;
    return (env * (.55 + .45 * n) + n * .08).clamp(0.0, 1.0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    for (var r = 0; r < _rows; r++) {
      final z = r / (_rows - 1); // 0 = far, 1 = near
      final baseY = h * (0.22 + 0.72 * z);
      final amp = h * (0.10 + 0.42 * z);

      final colors = <Color>[];
      final stops = <double>[];
      final path = Path()..moveTo(0, h);
      final top = Path();

      for (var c = 0; c <= _cols; c++) {
        final u = c / _cols;
        final hg = _height(u, z);
        final x = u * w;
        final y = baseY - hg * amp;
        path.lineTo(x, y);
        c == 0 ? top.moveTo(x, y) : top.lineTo(x, y);
        colors.add(_color(hg));
        stops.add(u);
      }
      path
        ..lineTo(w, h)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(colors: colors, stops: stops)
              .createShader(Rect.fromLTWH(0, 0, w, h)),
      );
      // depth fog on far rows
      canvas.drawPath(
        path,
        Paint()..color = const Color(0xFF041B38).withValues(alpha: (1 - z) * .55),
      );
      // ridge highlight
      canvas.drawPath(
        top,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: .10 + z * .12),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Simple research vessel
class ShipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 150;
    canvas.scale(s);
    final hull = Path()
      ..moveTo(0, 40)
      ..lineTo(150, 34)
      ..lineTo(136, 62)
      ..lineTo(12, 62)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFF12304F));
    canvas.drawRect(const Rect.fromLTWH(6, 52, 138, 3),
        Paint()..color = const Color(0xFFE53935));

    final white = Paint()..color = Colors.white;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(22, 22, 92, 20), const Radius.circular(3)),
        white);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(52, 8, 42, 16), const Radius.circular(3)),
        white);
    final win = Paint()..color = const Color(0xFF1B3A5C);
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(Rect.fromLTWH(28.0 + i * 14, 28, 8, 5), win);
    }
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(73, 8), const Offset(73, -8), line);
    canvas.drawCircle(const Offset(73, -10), 6, white);
    canvas.drawLine(const Offset(100, 22), const Offset(112, 2), line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Animated sonar waves inside a cone
class SonarPainter extends CustomPainter {
  final double t;
  SonarPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, 8);
    final maxR = size.height * 1.05;
    const half = 0.52;

    final cone = Path()
      ..moveTo(origin.dx, origin.dy)
      ..lineTo(origin.dx - math.tan(half) * maxR, maxR)
      ..lineTo(origin.dx + math.tan(half) * maxR, maxR)
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF5CC8FF).withValues(alpha: .40),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, maxR)),
    );

    canvas.drawOval(
      Rect.fromCenter(center: origin, width: 46, height: 12),
      Paint()..color = const Color(0xFFDDEBFF),
    );

    const count = 7;
    for (var i = 0; i < count; i++) {
      final p = (t + i / count) % 1.0;
      canvas.drawArc(
        Rect.fromCircle(center: origin, radius: p * maxR),
        math.pi / 2 - half,
        half * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF4FC3FF).withValues(alpha: (1 - p) * .9),
      );
    }

    // dashed echo arrows
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: .85)
      ..strokeWidth = 1.6;
    for (final dx in [-0.18, 0.12]) {
      var y = maxR * .45;
      while (y < maxR * .92) {
        canvas.drawLine(Offset(origin.dx + dx * size.width, y),
            Offset(origin.dx + dx * size.width, y + 6), dash);
        y += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant SonarPainter old) => old.t != t;
}