// Static, placeholder pixel-art-style background for the home screen, per
// `contrato.home-background.md`. It composes seven named layers (sky,
// celestial body, clouds, mountains, hills, trees, grass) back-to-front.
//
// No Flame, no business logic, no title/buttons/HUD here — those belong to
// other contracts. This widget only renders visuals and passes through an
// optional `child` slot so future content can be placed on top without
// changing this API.

import 'package:flutter/material.dart';

/// Reusable static background for the home screen. Renders seven named
/// visual layers back-to-front, then paints [child] on top (if provided) so
/// future title/buttons/HUD contracts can build on top of it.
class HomeBackground extends StatelessWidget {
  const HomeBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const SkyLayer(),
        const Positioned(top: 32, left: 24, child: CelestialBody()),
        const CloudsLayer(),
        const MountainsLayer(),
        const HillsLayer(),
        const TreesLayer(),
        const GrassLayer(),
        ?child,
      ],
    );
  }
}

/// Base sky color/gradient, the backmost layer.
// Placeholder: flat gradient stand-in for a future pixel-art sky asset.
class SkyLayer extends StatelessWidget {
  const SkyLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6EC6FF), Color(0xFFBBE4FA)],
        ),
      ),
    );
  }
}

/// Sun or moon, fixed near the upper-left corner.
// Placeholder: flat-color circle stand-in for a future pixel-art sun/moon.
class CelestialBody extends StatelessWidget {
  const CelestialBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFFFE066),
      ),
    );
  }
}

/// Pixelated clouds over the sky.
// Placeholder: blocky flat-color clusters stand in for a future pixel-art
// cloud asset.
class CloudsLayer extends StatelessWidget {
  const CloudsLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _CloudsPainter());
  }
}

class _CloudsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = false
      ..color = Colors.white.withValues(alpha: 0.9);

    const clusterXFractions = [0.15, 0.55, 0.8];
    const clusterYFractions = [0.08, 0.14, 0.22];

    for (var i = 0; i < clusterXFractions.length; i++) {
      final cx = size.width * clusterXFractions[i];
      final cy = size.height * clusterYFractions[i];
      final unit = size.width * 0.06;

      canvas.drawRect(Rect.fromLTWH(cx, cy, unit * 2, unit), paint);
      canvas.drawRect(
        Rect.fromLTWH(cx + unit * 0.6, cy - unit * 0.5, unit * 1.6, unit),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(cx - unit * 0.6, cy + unit * 0.3, unit * 1.4, unit * 0.8),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CloudsPainter oldDelegate) => false;
}

/// Snow-capped purple mountains, far background.
// Placeholder: flat-color triangular silhouettes stand in for a future
// pixel-art mountain asset.
class MountainsLayer extends StatelessWidget {
  const MountainsLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _MountainsPainter());
  }
}

class _MountainsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final farPaint = Paint()..color = const Color(0xFF7E6AA8);
    final midPaint = Paint()..color = const Color(0xFF6B5591);
    final snowPaint = Paint()..color = Colors.white;

    final top = size.height * 0.25;
    final bottom = size.height * 0.55;

    _drawPeak(
      canvas,
      apex: Offset(size.width * 0.2, top),
      baseLeft: Offset(size.width * -0.05, bottom),
      baseRight: Offset(size.width * 0.45, bottom),
      paint: farPaint,
      snowPaint: snowPaint,
    );
    _drawPeak(
      canvas,
      apex: Offset(size.width * 0.55, top + size.height * 0.03),
      baseLeft: Offset(size.width * 0.3, bottom),
      baseRight: Offset(size.width * 0.85, bottom),
      paint: midPaint,
      snowPaint: snowPaint,
    );
    _drawPeak(
      canvas,
      apex: Offset(size.width * 0.85, top + size.height * 0.05),
      baseLeft: Offset(size.width * 0.65, bottom),
      baseRight: Offset(size.width * 1.05, bottom),
      paint: farPaint,
      snowPaint: snowPaint,
    );
  }

  void _drawPeak(
    Canvas canvas, {
    required Offset apex,
    required Offset baseLeft,
    required Offset baseRight,
    required Paint paint,
    required Paint snowPaint,
  }) {
    final path = Path()
      ..moveTo(apex.dx, apex.dy)
      ..lineTo(baseRight.dx, baseRight.dy)
      ..lineTo(baseLeft.dx, baseLeft.dy)
      ..close();
    canvas.drawPath(path, paint);

    final capHeight = (baseLeft.dy - apex.dy) * 0.15;
    final t = capHeight / (baseLeft.dy - apex.dy);
    final capLeft = Offset.lerp(apex, baseLeft, t)!;
    final capRight = Offset.lerp(apex, baseRight, t)!;
    final capPath = Path()
      ..moveTo(apex.dx, apex.dy)
      ..lineTo(capRight.dx, capRight.dy)
      ..lineTo(capLeft.dx, capLeft.dy)
      ..close();
    canvas.drawPath(capPath, snowPaint);
  }

  @override
  bool shouldRepaint(covariant _MountainsPainter oldDelegate) => false;
}

/// Green hills, foreground ground shape.
// Placeholder: flat-color rolling silhouette stands in for a future
// pixel-art hills asset.
class HillsLayer extends StatelessWidget {
  const HillsLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _HillsPainter());
  }
}

class _HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF6FAE5B);
    final top = size.height * 0.55;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, top + size.height * 0.05)
      ..quadraticBezierTo(
        size.width * 0.25,
        top - size.height * 0.05,
        size.width * 0.5,
        top,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        top + size.height * 0.08,
        size.width,
        top - size.height * 0.02,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HillsPainter oldDelegate) => false;
}

/// Trees placed over the hills.
// Placeholder: flat-color trunk + canopy blobs stand in for a future
// pixel-art tree asset.
class TreesLayer extends StatelessWidget {
  const TreesLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _TreesPainter());
  }
}

class _TreesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final trunkPaint = Paint()..color = const Color(0xFF6B4423);
    final canopyPaint = Paint()..color = const Color(0xFF3F7D34);

    const xFractions = [0.1, 0.3, 0.5, 0.7, 0.88];
    const yFractions = [0.68, 0.62, 0.7, 0.6, 0.66];

    for (var i = 0; i < xFractions.length; i++) {
      final baseX = size.width * xFractions[i];
      final baseY = size.height * yFractions[i];
      final trunkWidth = size.width * 0.02;
      final trunkHeight = size.height * 0.08;
      final canopyRadius = size.width * 0.035;

      canvas.drawRect(
        Rect.fromLTWH(baseX - trunkWidth / 2, baseY, trunkWidth, trunkHeight),
        trunkPaint,
      );
      canvas.drawCircle(
        Offset(baseX, baseY - canopyRadius * 0.6),
        canopyRadius,
        canopyPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TreesPainter oldDelegate) => false;
}

/// Grass/ground detail, frontmost layer.
// Placeholder: flat-color strip with simple tufts stands in for a future
// pixel-art grass asset.
class GrassLayer extends StatelessWidget {
  const GrassLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _GrassPainter());
  }
}

class _GrassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF4C8C3B);
    final stripTop = size.height * 0.88;

    canvas.drawRect(
      Rect.fromLTWH(0, stripTop, size.width, size.height - stripTop),
      paint,
    );

    const tuftCount = 12;
    final tuftWidth = size.width / tuftCount;
    final tuftHeight = size.height * 0.02;

    for (var i = 0; i < tuftCount; i++) {
      final x = tuftWidth * i + tuftWidth / 2;
      final path = Path()
        ..moveTo(x - tuftWidth * 0.2, stripTop)
        ..lineTo(x + tuftWidth * 0.2, stripTop)
        ..lineTo(x, stripTop - tuftHeight)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrassPainter oldDelegate) => false;
}
