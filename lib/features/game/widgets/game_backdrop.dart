import 'package:flutter/material.dart';
import 'package:ludo_unbiased/app/theme/scene_colors.dart';

/// The illustrated sky-garden scene behind the Game and Settings screens.
/// At night a deep-blue wash dims it, keeping the art but matching the theme.
class GameBackdrop extends StatelessWidget {
  /// Creates the backdrop.
  const GameBackdrop({required this.colors, super.key});

  /// Scene colours for the current theme.
  final SceneColors colors;

  /// The background art.
  static const asset = 'assets/backgrounds/garden_bg.jpg';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Fallback colour while the image decodes.
          ColoredBox(color: colors.skyBottom),
          Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            excludeFromSemantics: true,
            gaplessPlayback: true,
          ),
          if (dark)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.skyTop.withValues(alpha: .82),
                    colors.skyBottom.withValues(alpha: .6),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
