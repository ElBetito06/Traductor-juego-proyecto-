// Home screen menu buttons, per `contrato.home-menu.md`. Renders the two
// stone-plate menu buttons (PLAY, SETTINGS) on top of the already-implemented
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
            _StoneMenuButton(entry: entry),
            if (entry != entries.last) const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

/// The one reusable "stone plate" button builder that every [HomeMenuEntry]
/// is rendered through — not a hardcoded widget per button.
class _StoneMenuButton extends StatelessWidget {
  const _StoneMenuButton({required this.entry});

  final HomeMenuEntry entry;

  // Placeholder TextStyle (Flutter built-in) standing in for a future custom
  // pixel-art font — must be replaced once a pixel-art font asset is
  // imported (contrato.home-title.md §3.2), reusing HomeTitle's same
  // shadow/highlight pair for visual consistency.
  static const TextStyle _labelStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    letterSpacing: 2,
    color: Color(0xFFD8D2C4), // stone/metal placeholder color
    shadows: [
      Shadow(offset: Offset(2, 2), color: Color(0xFF3B3626)), // engraved depth
      Shadow(
        offset: Offset(-1, -1),
        color: Color(0xFFFFF6E0),
      ), // carved highlight
    ],
  );

  // Placeholder plate colors — flat fill + border stand in for a future
  // pixel-art stone/gold plate asset. The primary (PLAY) plate uses a
  // warmer/gold tint so it reads as visually emphasized.
  static const Color _plateFill = Color(0xFF6B5D4F);
  static const Color _plateBorder = Color(0xFF3B3626);
  static const Color _primaryPlateFill = Color(0xFF8A6A2F);
  static const Color _primaryPlateBorder = Color(0xFF5C4419);

  @override
  Widget build(BuildContext context) {
    final plate = Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      decoration: BoxDecoration(
        color: entry.isPrimary ? _primaryPlateFill : _plateFill,
        border: Border.all(
          color: entry.isPrimary ? _primaryPlateBorder : _plateBorder,
          width: 3,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(entry.label, style: _labelStyle),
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
