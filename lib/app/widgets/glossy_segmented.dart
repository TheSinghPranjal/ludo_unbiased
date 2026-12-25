import 'package:flutter/material.dart';
import 'package:ludo_unbiased/app/theme/app_theme.dart';

const _display = 'Fredoka';

/// A glossy segmented toggle: the selected segment is blue with a check.
class GlossySegmented<T> extends StatelessWidget {
  /// Creates the toggle.
  const GlossySegmented({
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.leading,
    this.height = 48,
    this.glow = false,
    super.key,
  });

  /// The options, in order.
  final List<T> values;

  /// The selected option.
  final T selected;

  /// Text for each option.
  final String Function(T) label;

  /// Optional icon before each label, given its colour and size.
  final Widget Function(T value, Color color, double size)? leading;

  /// Called with a newly chosen option.
  final ValueChanged<T> onChanged;

  /// Height of the bar.
  final double height;

  /// A gold rim and glow (for the screen's main choice).
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    final radius = BorderRadius.circular(height / 2);
    final idle = Color.lerp(s.pill, s.buttonTop, .1)!;
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: idle,
        border: Border.all(
          color: glow ? s.goldLight : s.onGhost.withValues(alpha: .18),
          width: glow ? 2.5 : 1.5,
        ),
        boxShadow: [
          if (glow)
            BoxShadow(
              color: s.goldLight.withValues(alpha: .45),
              blurRadius: 14,
            ),
          BoxShadow(color: s.shadow, blurRadius: 6, offset: const Offset(0, 3)),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Row(
          children: [
            for (final (n, v) in values.indexed) ...[
              if (n > 0)
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: s.onGhost.withValues(alpha: .15),
                ),
              Expanded(child: _segment(context, v, idle)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, T v, Color idle) {
    final s = context.scene;
    final on = v == selected;
    final fg = on ? s.onButton : s.onGhost;
    final size = height >= 56 ? 24.0 : 17.0;
    return Semantics(
      button: true,
      selected: on,
      label: label(v),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: on ? null : () => onChanged(v),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: on
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [s.buttonTop, s.buttonBottom],
                  )
                : null,
          ),
          child: ExcludeSemantics(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (on) ...[
                        Icon(Icons.check_rounded, color: fg, size: size),
                        const SizedBox(width: 6),
                      ],
                      if (leading != null) ...[
                        leading!(v, fg, size),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        label(v),
                        style: TextStyle(
                          fontFamily: _display,
                          fontWeight: FontWeight.w700,
                          fontSize: size,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
