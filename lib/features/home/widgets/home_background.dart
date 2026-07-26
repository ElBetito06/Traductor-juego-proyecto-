// Static, placeholder pixel-art-style background for the home screen, per
// `contrato.home-background.md` v0.3. It composes seven named layers (sky,
// celestial body, fog, ruins skyline, wasteland, dead trees, graveyard
// ground) back-to-front to render a zombie-apocalypse dusk scene.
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
        const FogLayer(),
        const RuinsSkylineLayer(),
        const WastelandLayer(),
        const DeadTreesLayer(),
        const GraveyardGroundLayer(),
        ?child,
      ],
    );
  }
}

/// Base toxic dusk sky color/gradient, the backmost layer.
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
          colors: [Color(0xFF3E4536), Color(0xFF6E7A46), Color(0xFFB98A52)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

/// Pale, blood-tinted moon, fixed near the upper-left corner.
// Placeholder: flat-color circle stand-in for a future pixel-art moon.
class CelestialBody extends StatelessWidget {
  const CelestialBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0xFFEFDAD5), Color(0xFFA85C56)],
        ),
      ),
    );
  }
}

/// Low smog/toxic haze drifting over the sky.
// Placeholder: flat-color haze bands stand in for a future pixel-art fog
// asset.
class FogLayer extends StatelessWidget {
  const FogLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _FogPainter());
  }
}

class _FogPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = false
      ..color = const Color(0xFF9AA36B).withValues(alpha: 0.35);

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
  bool shouldRepaint(covariant _FogPainter oldDelegate) => false;
}

/// Ruined city skyline, far background.
// Placeholder: flat-color building silhouettes stand in for a future
// pixel-art ruined-city-skyline asset.
class RuinsSkylineLayer extends StatelessWidget {
  const RuinsSkylineLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _RuinsSkylinePainter());
  }
}

class _RuinsSkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final farPaint = Paint()..color = const Color(0xFF2E3324);
    final nearPaint = Paint()..color = const Color(0xFF3F4630);
    final windowPaint = Paint()..color = const Color(0xFFD9A544);

    final bottom = size.height * 0.55;

    const xFractions = [0.05, 0.24, 0.42, 0.62, 0.82];
    const widthFractions = [0.16, 0.14, 0.2, 0.15, 0.18];
    const topFractions = [0.34, 0.25, 0.42, 0.3, 0.48];
    const hasNotch = [false, true, false, true, false];
    const hasWindows = [true, false, true, true, false];

    for (var i = 0; i < xFractions.length; i++) {
      final paint = i.isEven ? farPaint : nearPaint;
      final left = size.width * xFractions[i];
      final width = size.width * widthFractions[i];
      final top = size.height * topFractions[i];

      canvas.drawRect(Rect.fromLTRB(left, top, left + width, bottom), paint);

      if (hasNotch[i]) {
        final notchWidth = width * 0.35;
        final notchHeight = (bottom - top) * 0.08;
        canvas.drawRect(
          Rect.fromLTWH(
            left + width - notchWidth,
            top,
            notchWidth,
            notchHeight,
          ),
          Paint()..color = const Color(0xFF3E4536),
        );
      }

      if (hasWindows[i]) {
        final windowSize = size.width * 0.006;
        const windowXFractions = [0.25, 0.6];
        const windowYFractions = [0.3, 0.6];
        for (var wx = 0; wx < windowXFractions.length; wx++) {
          for (var wy = 0; wy < windowYFractions.length; wy++) {
            final wLeft = left + width * windowXFractions[wx];
            final wTop = top + (bottom - top) * windowYFractions[wy];
            canvas.drawRect(
              Rect.fromLTWH(wLeft, wTop, windowSize, windowSize),
              windowPaint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RuinsSkylinePainter oldDelegate) => false;
}

/// Barren wasteland ground shape, foreground silhouette.
// Placeholder: flat-color rolling silhouette stands in for a future
// pixel-art wasteland-ground asset.
class WastelandLayer extends StatelessWidget {
  const WastelandLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _WastelandPainter());
  }
}

class _WastelandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF6B5A3E);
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
  bool shouldRepaint(covariant _WastelandPainter oldDelegate) => false;
}

/// Bare, twisted dead trees placed over the wasteland.
// Placeholder: flat-color trunk + branch strokes stand in for a future
// pixel-art dead-tree asset.
class DeadTreesLayer extends StatelessWidget {
  const DeadTreesLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _DeadTreesPainter());
  }
}

class _DeadTreesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final trunkPaint = Paint()..color = const Color(0xFF352C22);
    final branchPaint = Paint()
      ..color = const Color(0xFF352C22)
      ..strokeWidth = size.width * 0.006
      ..strokeCap = StrokeCap.round;

    const xFractions = [0.1, 0.3, 0.5, 0.7, 0.88];
    const yFractions = [0.68, 0.62, 0.7, 0.6, 0.66];
    const branchAngles = [
      [-0.9, -0.3, 0.4],
      [-0.7, 0.2, 0.8],
      [-1.0, -0.2, 0.5, 1.0],
      [-0.6, 0.1, 0.7],
      [-0.8, -0.1, 0.6],
    ];

    for (var i = 0; i < xFractions.length; i++) {
      final baseX = size.width * xFractions[i];
      final baseY = size.height * yFractions[i];
      final trunkWidth = size.width * 0.02;
      final trunkHeight = size.height * 0.08;

      canvas.drawRect(
        Rect.fromLTWH(baseX - trunkWidth / 2, baseY, trunkWidth, trunkHeight),
        trunkPaint,
      );

      final branchLength = size.width * 0.045;
      final topX = baseX;
      final topY = baseY;
      for (final angle in branchAngles[i]) {
        final endX = topX + branchLength * angle;
        final endY = topY - branchLength * (1 - angle.abs() * 0.4);
        canvas.drawLine(Offset(topX, topY), Offset(endX, endY), branchPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DeadTreesPainter oldDelegate) => false;
}

/// Cracked ground/graveyard detail, frontmost layer.
// Placeholder: flat-color strip with cracks and tombstones stands in for a
// future pixel-art graveyard-ground asset.
class GraveyardGroundLayer extends StatelessWidget {
  const GraveyardGroundLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.infinite, painter: _GraveyardGroundPainter());
  }
}

class _GraveyardGroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final groundPaint = Paint()..color = const Color(0xFF55483D);
    final crackPaint = Paint()
      ..color = const Color(0xFF2E2620)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.004;
    final tombstonePaint = Paint()..color = const Color(0xFF8B8B85);
    final tombstoneBorderPaint = Paint()
      ..color = const Color(0xFF5B5B55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.003;

    final stripTop = size.height * 0.88;

    canvas.drawRect(
      Rect.fromLTWH(0, stripTop, size.width, size.height - stripTop),
      groundPaint,
    );

    const crackXFractions = [0.12, 0.35, 0.55, 0.9];
    for (final xf in crackXFractions) {
      final x = size.width * xf;
      final crackHeight = size.height * 0.05;
      final path = Path()
        ..moveTo(x, stripTop + crackHeight * 0.1)
        ..lineTo(x + size.width * 0.02, stripTop + crackHeight * 0.5)
        ..lineTo(x - size.width * 0.01, stripTop + crackHeight * 0.8)
        ..lineTo(x + size.width * 0.015, size.height - crackHeight * 0.1);
      canvas.drawPath(path, crackPaint);
    }

    const tombstoneXFractions = [0.25, 0.75];
    for (final xf in tombstoneXFractions) {
      final width = size.width * 0.05;
      final height = size.height * 0.06;
      final left = size.width * xf - width / 2;
      final top = stripTop - height * 0.6;

      final rrect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, width, height),
        topLeft: Radius.circular(width * 0.3),
        topRight: Radius.circular(width * 0.3),
      );
      canvas.drawRRect(rrect, tombstonePaint);
      canvas.drawRRect(rrect, tombstoneBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GraveyardGroundPainter oldDelegate) => false;
}
