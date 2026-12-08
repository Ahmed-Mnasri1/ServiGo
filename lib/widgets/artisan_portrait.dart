import 'package:flutter/material.dart';

/// A friendly illustrated portrait of a worker (cap, uniform, smile).
///
/// The look (skin, hair, beard) is chosen from [seed], so each artisan always
/// gets the same face. Drawn with code: sharp at every size, no image file.
class ArtisanPortrait extends StatelessWidget {
  const ArtisanPortrait({
    super.key,
    required this.seed,
    required this.uniform,
    this.size = 56,
    this.background,
  });

  final String seed;

  /// Color of the cap and the work clothes.
  final Color uniform;
  final double size;

  /// Color behind the worker. Defaults to a soft tint of [uniform].
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _PortraitPainter(seed, uniform, background)),
    );
  }
}

class _PortraitPainter extends CustomPainter {
  _PortraitPainter(this.seed, this.uniform, this.background);

  final String seed;
  final Color uniform;
  final Color? background;

  static const _skins = [
    Color(0xFFF2CBA7),
    Color(0xFFE3B088),
    Color(0xFFC98E65),
    Color(0xFFA06A46),
  ];
  static const _hairs = [
    Color(0xFF2A1F17),
    Color(0xFF3E2C20),
    Color(0xFF141414),
    Color(0xFF55402F),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final h = seed.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0x7fffffff);
    final skin = _skins[h % 4];
    final hair = _hairs[(h ~/ 4) % 4];
    final beard = (h ~/ 16) % 3 == 0;
    final skinShade = Color.lerp(skin, Colors.black, 0.14)!;
    final uniformDark = Color.lerp(uniform, Colors.black, 0.25)!;

    Paint fill(Color c) => Paint()..color = c;
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;

    // Background.
    final bg = background ?? Color.lerp(uniform, Colors.white, 0.78)!;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(bg, Colors.white, 0.45)!, bg],
        ).createShader(Offset.zero & size),
    );

    // Shoulders / uniform.
    final body = Path()
      ..moveTo(0.06 * s, 1.03 * s)
      ..cubicTo(0.06 * s, 0.79 * s, 0.26 * s, 0.70 * s, 0.5 * s, 0.70 * s)
      ..cubicTo(0.74 * s, 0.70 * s, 0.94 * s, 0.79 * s, 0.94 * s, 1.03 * s)
      ..close();
    canvas.drawPath(body, fill(uniform));
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      Rect.fromLTWH(0, 0.88 * s, s, 0.03 * s),
      fill(const Color(0xFFFFB400)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0.93 * s, s, 0.03 * s),
      fill(const Color(0xFFFFB400)),
    );
    canvas.restore();

    // Neck and collar.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0.435 * s, 0.56 * s, 0.13 * s, 0.2 * s),
        Radius.circular(0.04 * s),
      ),
      fill(skinShade),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.40 * s, 0.70 * s)
        ..lineTo(0.5 * s, 0.82 * s)
        ..lineTo(0.60 * s, 0.70 * s)
        ..close(),
      fill(skinShade),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.37 * s, 0.705 * s)
        ..lineTo(0.5 * s, 0.84 * s)
        ..lineTo(0.43 * s, 0.70 * s)
        ..close(),
      fill(uniformDark),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.63 * s, 0.705 * s)
        ..lineTo(0.5 * s, 0.84 * s)
        ..lineTo(0.57 * s, 0.70 * s)
        ..close(),
      fill(uniformDark),
    );

    // Ears and head.
    canvas.drawCircle(Offset(0.325 * s, 0.46 * s), 0.038 * s, fill(skinShade));
    canvas.drawCircle(Offset(0.675 * s, 0.46 * s), 0.038 * s, fill(skinShade));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0.5 * s, 0.45 * s),
        width: 0.35 * s,
        height: 0.4 * s,
      ),
      fill(skin),
    );

    // Beard (lower face), drawn under the mouth.
    if (beard) {
      final b = Path()
        ..moveTo(0.335 * s, 0.47 * s)
        ..quadraticBezierTo(0.35 * s, 0.645 * s, 0.5 * s, 0.65 * s)
        ..quadraticBezierTo(0.65 * s, 0.645 * s, 0.665 * s, 0.47 * s)
        ..quadraticBezierTo(0.5 * s, 0.53 * s, 0.335 * s, 0.47 * s)
        ..close();
      canvas.drawPath(b, fill(hair.withValues(alpha: 0.9)));
    }

    // Eyes, eyebrows, nose.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0.43 * s, 0.47 * s),
        width: 0.032 * s,
        height: 0.042 * s,
      ),
      fill(const Color(0xFF1C1C1C)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0.57 * s, 0.47 * s),
        width: 0.032 * s,
        height: 0.042 * s,
      ),
      fill(const Color(0xFF1C1C1C)),
    );
    canvas.drawLine(
      Offset(0.395 * s, 0.43 * s),
      Offset(0.46 * s, 0.425 * s),
      stroke(hair, 0.014 * s),
    );
    canvas.drawLine(
      Offset(0.54 * s, 0.425 * s),
      Offset(0.605 * s, 0.43 * s),
      stroke(hair, 0.014 * s),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.5 * s, 0.47 * s)
        ..quadraticBezierTo(0.525 * s, 0.52 * s, 0.495 * s, 0.53 * s),
      stroke(skinShade, 0.011 * s),
    );

    // Smile with teeth.
    final smile = Path()
      ..moveTo(0.435 * s, 0.56 * s)
      ..quadraticBezierTo(0.5 * s, 0.625 * s, 0.565 * s, 0.56 * s)
      ..quadraticBezierTo(0.5 * s, 0.575 * s, 0.435 * s, 0.56 * s)
      ..close();
    canvas.drawPath(smile, fill(Colors.white));
    canvas.drawPath(smile, stroke(const Color(0xFF8A3B2E), 0.008 * s));

    // Cap.
    final dome = Path()
      ..moveTo(0.315 * s, 0.39 * s)
      ..cubicTo(0.30 * s, 0.13 * s, 0.70 * s, 0.13 * s, 0.685 * s, 0.39 * s)
      ..close();
    canvas.drawPath(dome, fill(uniform));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0.305 * s, 0.36 * s, 0.39 * s, 0.048 * s),
        Radius.circular(0.02 * s),
      ),
      fill(uniformDark),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0.5 * s, 0.415 * s),
        width: 0.46 * s,
        height: 0.045 * s,
      ),
      fill(uniformDark),
    );
    canvas.drawCircle(
      Offset(0.5 * s, 0.27 * s),
      0.036 * s,
      fill(const Color(0xFFFF8A00)),
    );
    canvas.drawCircle(Offset(0.5 * s, 0.27 * s), 0.014 * s, fill(Colors.white));
  }

  @override
  bool shouldRepaint(covariant _PortraitPainter old) =>
      old.seed != seed ||
      old.uniform != uniform ||
      old.background != background;
}
