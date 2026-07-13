// Home screen title, per `contrato.home-title.md`. Renders the (provisional)
// game name, top-center, on top of the already-implemented `HomeBackground`.
//
// No business logic, no dependency on buttons/HUD — only static
// layout/typography/animation-tween wiring belongs here.

import 'package:flutter/material.dart';

/// Title/logo for the home screen. Self-positioned top-center so it can be
/// dropped as a `Stack` sibling on top of `HomeBackground` without needing
/// any changes to that widget's API.
class HomeTitle extends StatelessWidget {
  const HomeTitle({super.key});

  // Provisional game name. Final name is an open decision
  // (contrato.home-title.md §6) — this is a placeholder until then.
  static const String _placeholderText = 'JUEGO TRADUCTOR';

  // Placeholder TextStyle (Flutter built-in) standing in for a future custom
  // pixel-art font — must be replaced once a pixel-art font asset is
  // imported (contrato.home-title.md §3.2).
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w900,
    letterSpacing: 4,
    color: Color(0xFFD8D2C4), // stone/metal placeholder color
    shadows: [
      Shadow(offset: Offset(3, 3), color: Color(0xFF3B3626)), // engraved depth
      Shadow(
        offset: Offset(-2, -2),
        color: Color(0xFFFFF6E0),
      ), // carved highlight
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 32),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeIn,
          builder: (context, opacity, child) =>
              Opacity(opacity: opacity, child: child),
          child: const Text(_placeholderText, style: _titleStyle),
        ),
      ),
    );
  }
}
