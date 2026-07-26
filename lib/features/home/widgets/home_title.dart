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
  // pixel-art/decayed font — must be replaced once a real pixel-art font
  // asset is imported (contrato.home-title.md v0.2 §3.2). For now, the
  // blood/rust decayed look (dark red fill, jagged black outline, irregular
  // worn edges) is faked with a dark-red fill plus an irregularly-offset,
  // zero-blur `shadows` set: several near-black offsets (jagged outline)
  // followed by a couple of downward, translucent dark-red offsets (a short
  // dripping-blood trail below the baseline).
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w900,
    letterSpacing: 4,
    color: Color(0xFF8A1414), // dark blood-red fill
    shadows: [
      // Jagged black outline: unevenly-spaced, zero-blur offsets (not a
      // clean symmetric ring) so it reads as worn/irregular.
      Shadow(offset: Offset(2, -1), color: Color(0xFF120C0A)),
      Shadow(offset: Offset(-1, 2), color: Color(0xFF120C0A)),
      Shadow(offset: Offset(3, 1), color: Color(0xFF120C0A)),
      Shadow(offset: Offset(-2, -2), color: Color(0xFF120C0A)),
      Shadow(offset: Offset(1, 3), color: Color(0xFF120C0A)),
      Shadow(offset: Offset(-3, 1), color: Color(0xFF120C0A)),
      Shadow(offset: Offset(2, 2), color: Color(0xFF120C0A)),
      // Dripping-blood trail: further downward, translucent dark-red
      // offsets, painted furthest back.
      Shadow(offset: Offset(1, 6), color: Color(0x994A0A0A)),
      Shadow(offset: Offset(-2, 9), color: Color(0x664A0A0A)),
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
