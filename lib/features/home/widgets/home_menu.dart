// Home screen menu buttons, per `contrato.home-menu.md`. Renders the two
// weathered wood/rusted-metal barricade-plank (SETTINGS) and rusted
// warning-sign (PLAY) menu buttons on top of the already-implemented
// `HomeBackground`/`HomeTitle`, without touching either.
//
// PLAY's `onTap` is an intentional placeholder pending a gameplay screen
// (contrato.home-menu.md §3.2) — it does not navigate anywhere yet. SETTINGS
// performs real navigation to `SettingsScreen`.
//
// No business logic, no HUD/XP/background/title edits — only static
// layout/typography/navigation wiring belongs here.

import 'package:flutter/material.dart';

import '../../settings/screens/settings_screen.dart';

/// A single menu button entry: its label, tap handler, and whether it should
/// be rendered as the visually-emphasized primary action.
@immutable
class HomeMenuEntry {
  const HomeMenuEntry({
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isPrimary;
}

/// Menu button column for the home screen. Self-positioned in the lower half
/// of the screen so it can be dropped as a `Stack` sibling on top of
/// `HomeBackground`/`HomeTitle` without needing any changes to their APIs.
class HomeMenu extends StatelessWidget {
  const HomeMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = <HomeMenuEntry>[
      HomeMenuEntry(
        label: 'PLAY',
        isPrimary: true,
        // TODO(gameplay): wire up real navigation once a gameplay screen
        // exists (contrato.home-menu.md §3.2). Intentional no-op for now.
        onTap: () {},
      ),
      HomeMenuEntry(
        label: 'SETTINGS',
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
      ),
    ];

    return Align(
      alignment: const Alignment(0, 0.6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in entries) ...[
            _BarricadeMenuButton(entry: entry),
            if (entry != entries.last) const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

/// The one reusable barricade/warning-sign plate builder that every
/// [HomeMenuEntry] is rendered through — not a hardcoded widget per button.
class _BarricadeMenuButton extends StatelessWidget {
  const _BarricadeMenuButton({required this.entry});

  final HomeMenuEntry entry;

  // Placeholder TextStyles (Flutter built-in) standing in for a future custom
  // pixel-art font — must be replaced once a pixel-art font asset is
  // imported (contrato.home-menu.md §3.3). Reuses the same "jagged,
  // zero-blur, irregularly-offset shadow" technique as
  // `HomeTitle._titleStyle` (fewer offsets since this is body-sized text).
  static const TextStyle _woodLabelStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    letterSpacing: 2,
    color: Color(0xFFE7DCC0), // bone/parchment fill
    shadows: [
      Shadow(offset: Offset(1, -1), color: Color(0xFF241C12)),
      Shadow(offset: Offset(-1, 1), color: Color(0xFF241C12)),
      Shadow(offset: Offset(1, 1), color: Color(0xFF241C12)),
    ],
  );
  static const TextStyle _signLabelStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    letterSpacing: 2,
    color: Color(0xFFF5E6A8), // warning-cream/yellow fill
    shadows: [
      Shadow(offset: Offset(1, -1), color: Color(0xFF1A0D06)),
      Shadow(offset: Offset(-1, 1), color: Color(0xFF1A0D06)),
      Shadow(offset: Offset(1, 1), color: Color(0xFF1A0D06)),
    ],
  );

  // Placeholder plate colors — flat fill + border stand in for a future
  // pixel-art barricade-plank/warning-sign asset. The primary (PLAY) plate
  // uses a rusted orange-red warning-sign scheme (contrato.home-menu.md §6:
  // urgent accent replacing the old gold tint) while the non-primary
  // (SETTINGS) plate uses a plain weathered-wood scheme.
  static const Color _woodFill = Color(0xFF5A4530);
  static const Color _woodBorder = Color(0xFF241C12);
  static const Color _signFill = Color(0xFF8B3A1E);
  static const Color _signBorder = Color(0xFF3A1408);

  // Jagged, zero-blur, irregularly-offset `BoxShadow`s applied to the plate
  // container's edge — the same worn/decayed-edge technique `HomeTitle` uses
  // on text (via `Shadow`), reused here on a `BoxDecoration` (via
  // `BoxShadow`) for visual consistency between title and buttons.
  static const List<BoxShadow> _weatheredEdgeShadow = [
    BoxShadow(offset: Offset(2, -1), color: Color(0x66241C12)),
    BoxShadow(offset: Offset(-1, 2), color: Color(0x663A1408)),
    BoxShadow(offset: Offset(1, 2), color: Color(0x66241C12)),
  ];

  @override
  Widget build(BuildContext context) {
    final fill = entry.isPrimary ? _signFill : _woodFill;
    final border = entry.isPrimary ? _signBorder : _woodBorder;
    final labelStyle = entry.isPrimary ? _signLabelStyle : _woodLabelStyle;

    // Bolt-head color pair: rust-orange rivets for the warning sign (PLAY),
    // plain gray/steel nails for the wood plank (SETTINGS).
    final boltFill = entry.isPrimary
        ? const Color(0xFF6B2A12)
        : const Color(0xFF3A3A38);
    final boltHighlight = entry.isPrimary
        ? const Color(0xFFB8592A)
        : const Color(0xFF8A8A82);

    final plate = Stack(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          decoration: BoxDecoration(
            color: fill,
            border: Border.all(color: border, width: 3),
            borderRadius: BorderRadius.circular(2),
            boxShadow: _weatheredEdgeShadow,
          ),
          child: Text(entry.label, style: labelStyle),
        ),
        Positioned(
          top: 6,
          left: 6,
          child: _BoltHead(fill: boltFill, highlight: boltHighlight),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: _BoltHead(fill: boltFill, highlight: boltHighlight),
        ),
        Positioned(
          bottom: 6,
          left: 6,
          child: _BoltHead(fill: boltFill, highlight: boltHighlight),
        ),
        Positioned(
          bottom: 6,
          right: 6,
          child: _BoltHead(fill: boltFill, highlight: boltHighlight),
        ),
      ],
    );

    return Semantics(
      button: true,
      label: entry.label,
      child: Tooltip(
        message: entry.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(onTap: entry.onTap, child: plate),
        ),
      ),
    );
  }
}

/// A small nail/rivet head accent rendered near each corner of a
/// [_BarricadeMenuButton] plate. Placeholder flat-shape stand-in for a future
/// pixel-art nail/bolt sprite (same pattern the contract already tolerates
/// for other placeholders).
class _BoltHead extends StatelessWidget {
  const _BoltHead({required this.fill, required this.highlight});

  final Color fill;
  final Color highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [highlight, fill]),
      ),
    );
  }
}
