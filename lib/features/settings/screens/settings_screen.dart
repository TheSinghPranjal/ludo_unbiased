import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ludo_unbiased/app/theme/app_theme.dart';
import 'package:ludo_unbiased/app/widgets/fade_slide_in.dart';
import 'package:ludo_unbiased/app/widgets/glossy_segmented.dart';
import 'package:ludo_unbiased/features/game/services/audio_service.dart';
import 'package:ludo_unbiased/features/game/widgets/game_backdrop.dart';
import 'package:ludo_unbiased/features/settings/models/app_settings.dart';
import 'package:ludo_unbiased/features/settings/providers/settings_providers.dart';
import 'package:ludo_unbiased/l10n/l10n.dart';

const _display = 'Fredoka';
const _body = 'Nunito';

/// Section accents, the same in both themes.
const _orange = Color(0xFFFF9A1F);
const _blue = Color(0xFF1F73DB);
const _purple = Color(0xFF8B4DFF);
const _green = Color(0xFF2E9B3A);

/// Settings: appearance, language, sound, music, vibration and help.
/// Every change applies at once and is saved.
class SettingsScreen extends ConsumerWidget {
  /// Creates the screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final sc = context.scene;
    final s = ref.watch(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    void tick() {
      ref.read(audioServiceProvider).play(Sfx.uiTap);
      ref.read(hapticsProvider).tick();
    }

    final sections = <Widget>[
      _Section(
        icon: Icons.palette_rounded,
        accent: _orange,
        title: l.appearance,
        child: Column(
          children: [
            GlossySegmented<ThemeMode>(
              key: const Key('themeMode'),
              height: 54,
              values: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark],
              selected: s.themeMode,
              label: (m) => switch (m) {
                ThemeMode.system => l.themeSystem,
                ThemeMode.light => l.themeLight,
                ThemeMode.dark => l.themeDark,
              },
              leading: (m, fg, size) => Icon(
                switch (m) {
                  ThemeMode.system => Icons.settings_rounded,
                  ThemeMode.light => Icons.wb_sunny_rounded,
                  ThemeMode.dark => Icons.dark_mode_rounded,
                },
                size: size + 2,
                // The sun stays sunny until it is chosen.
                color: m == ThemeMode.light && m != s.themeMode ? _orange : fg,
              ),
              onChanged: (m) {
                tick();
                ctl.setThemeMode(m);
              },
            ),
            const SizedBox(height: 10),
            Text(
              l.appearanceHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _body,
                fontSize: 14,
                color: sc.onPill.withValues(alpha: .65),
              ),
            ),
          ],
        ),
      ),
      _Section(
        icon: Icons.language_rounded,
        accent: _blue,
        title: l.language,
        child: _WhiteCard(
          children: [
            for (final code in supportedLanguageCodes)
              _LanguageTile(
                code: code,
                selected: code == s.languageCode,
                onTap: () {
                  tick();
                  ctl.setLanguage(code);
                },
              ),
          ],
        ),
      ),
      _Section(
        icon: Icons.music_note_rounded,
        accent: _purple,
        title: l.soundAndVibration,
        child: _WhiteCard(
          children: [
            _Toggle(
              key: const Key('soundToggle'),
              icon: Icons.volume_up_rounded,
              offIcon: Icons.volume_off_rounded,
              accent: _blue,
              title: l.soundEffects,
              subtitle: l.soundEffectsHint,
              value: s.sound,
              onChanged: (on) {
                ctl.setSound(on: on);
                // Plays only when turned on: a sample of what was enabled.
                ref.read(audioServiceProvider).play(Sfx.uiTap);
              },
            ),
            _Toggle(
              key: const Key('musicToggle'),
              icon: Icons.music_note_rounded,
              offIcon: Icons.music_off_rounded,
              accent: _purple,
              title: l.music,
              subtitle: l.musicHint,
              value: s.music,
              onChanged: (on) => ctl.setMusic(on: on),
            ),
            _Toggle(
              key: const Key('vibrationToggle'),
              icon: Icons.vibration_rounded,
              offIcon: Icons.phone_android_rounded,
              accent: _green,
              title: l.vibration,
              subtitle: l.vibrationHint,
              value: s.vibration,
              onChanged: (on) {
                ctl.setVibration(on: on);
                // A sample buzz confirms vibration works.
                if (on) ref.read(hapticsProvider).reward();
              },
            ),
          ],
        ),
      ),
      _Section(
        icon: Icons.menu_book_rounded,
        accent: _green,
        title: l.help,
        child: _WhiteCard(
          children: [
            _Row(
              key: const Key('howToPlayTile'),
              leading: const _IconTile(
                icon: Icons.menu_book_rounded,
                accent: _green,
              ),
              title: l.howToPlay,
              subtitle: l.howToPlayHint,
              trailing: Icon(
                Icons.chevron_right_rounded,
                size: 30,
                color: sc.onPill.withValues(alpha: .5),
              ),
              onTap: () {
                tick();
                unawaited(context.push<void>('/how-to-play'));
              },
            ),
          ],
        ),
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: sc.skyTop,
        body: Stack(
          children: [
            Positioned.fill(child: GameBackdrop(colors: sc)),
            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    children: [
                      _Header(
                        title: l.settings,
                        onBack: () {
                          tick();
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/');
                          }
                        },
                      ),
                      Expanded(
                        child: _Panel(
                          // A handful of sections: built together so they
                          // enter together, and never replay while scrolling.
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              12,
                              14,
                              12,
                              24 + MediaQuery.paddingOf(context).bottom,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (i, section) in sections.indexed)
                                  FadeSlideIn.staggered(
                                    index: i,
                                    child: section,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Back button, the gear-and-title, and pawns standing either side.
class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    final mode = Theme.of(context).brightness == Brightness.dark
        ? 'dark'
        : 'light';
    Widget pawn(String color, double size) => Image.asset(
      'assets/images/tokens/token_${color}_idle_$mode.png',
      width: size * .62,
      height: size,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    return SizedBox(
      height: 104,
      child: Stack(
        children: [
          // Pawns peeking up from behind the panel.
          Positioned(
            left: 52,
            bottom: -6,
            child: Row(
              children: [pawn('blue', 54), pawn('red', 62)],
            ),
          ),
          Positioned(
            right: 8,
            bottom: -6,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                pawn('yellow', 58),
                pawn('green', 54),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Image.asset(
                    'assets/images/dice/dice_face_5_$mode.png',
                    width: 46,
                    height: 46,
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            top: 12,
            child: Semantics(
              button: true,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              child: GestureDetector(
                key: const Key('settingsBack'),
                onTap: onBack,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: s.pill,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: s.shadow,
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 36,
                    color: s.onGhost,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 72,
            right: 72,
            top: 14,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Gear(size: 40, light: s.goldLight, dark: s.goldDark),
                  const SizedBox(width: 8),
                  Semantics(header: true, child: _StrokedTitle(title)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Gear extends StatelessWidget {
  const _Gear({required this.size, required this.light, required this.dark});

  final double size;
  final Color light;
  final Color dark;

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: (r) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [light, dark],
    ).createShader(r),
    child: Icon(Icons.settings_rounded, size: size, color: Colors.white),
  );
}

class _StrokedTitle extends StatelessWidget {
  const _StrokedTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    const size = 38.0;
    TextStyle base() => const TextStyle(
      fontFamily: _display,
      fontWeight: FontWeight.w700,
      fontSize: size,
      height: 1.1,
    );
    return Stack(
      children: [
        Text(
          text,
          style: base().copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size * .18
              ..strokeJoin = StrokeJoin.round
              ..color = s.titleStroke,
          ),
        ),
        Text(
          text,
          style: base().copyWith(
            color: s.titleFill2,
            shadows: [Shadow(color: s.shadow, offset: const Offset(0, 3))],
          ),
        ),
      ],
    );
  }
}

/// The frosted sheet the sections sit on.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: dark
            ? s.pill.withValues(alpha: .94)
            : const Color(0xFFF2F5FD).withValues(alpha: .96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: s.shadow, blurRadius: 16)],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// A tinted section: a coloured icon, a title and its contents.
class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.accent,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Color.lerp(s.pill, accent, dark ? .12 : .06),
        border: Border.all(color: accent.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Row(
              children: [
                ShaderMask(
                  shaderCallback: (r) => LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color.lerp(accent, Colors.white, .35)!, accent],
                  ).createShader(r),
                  child: Icon(icon, size: 34, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: _display,
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                        color: dark ? s.onPill : s.titleStroke,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// A white card of rows separated by hairlines.
class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    return Container(
      decoration: BoxDecoration(
        color: s.pill,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: s.shadow.withValues(alpha: .15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 76,
                endIndent: 14,
                color: s.onPill.withValues(alpha: .08),
              ),
            c,
          ],
        ],
      ),
    );
  }
}

/// A tappable row: leading art, title, optional subtitle, trailing control.
class _Row extends StatelessWidget {
  const _Row({
    required this.leading,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.highlight,
    this.titleWeight = FontWeight.w700,
    super.key,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Color? highlight;
  final FontWeight titleWeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(
            color: highlight ?? Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              SizedBox(width: 48, child: Center(child: leading)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: _display,
                        fontWeight: titleWeight,
                        fontSize: 19,
                        color: s.onPill,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontFamily: _body,
                          fontSize: 14,
                          color: s.onPill.withValues(alpha: .6),
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// An icon on a soft rounded square in its accent colour.
class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.accent, super.key});

  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: accent.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: accent, size: 28),
  );
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    // Each language is listed in its own script, whatever the app's locale.
    final name = lookupAppLocalizations(Locale(code)).languageName;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: _Row(
        key: Key('lang_$code'),
        highlight: selected ? Color.lerp(s.pill, s.buttonTop, .16) : null,
        leading: _Flag(code: code),
        title: name,
        titleWeight: selected ? FontWeight.w700 : FontWeight.w600,
        trailing: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, a) =>
              ScaleTransition(scale: a, child: child),
          child: selected
              ? Icon(
                  Icons.check_circle_rounded,
                  key: const ValueKey(true),
                  size: 32,
                  color: s.buttonBottom,
                )
              : const SizedBox(key: ValueKey(false), width: 32),
        ),
        onTap: selected ? null : onTap,
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.offIcon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final IconData icon;
  final IconData offIcon;
  final Color accent;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.scene;
    return Semantics(
      toggled: value,
      child: _Row(
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(scale: a, child: child),
          ),
          child: _IconTile(
            key: ValueKey(value),
            icon: value ? icon : offIcon,
            accent: value ? accent : s.onPill.withValues(alpha: .45),
          ),
        ),
        title: title,
        subtitle: subtitle,
        trailing: ExcludeSemantics(
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: s.buttonBottom,
            activeThumbColor: Colors.white,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: s.onPill.withValues(alpha: .22),
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        onTap: () => onChanged(!value),
      ),
    );
  }
}

/// A small rounded flag for each language, drawn so it looks the same on
/// every device (emoji flags vary by platform).
class _Flag extends StatelessWidget {
  const _Flag({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 40,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: context.scene.shadow.withValues(alpha: .3),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: CustomPaint(painter: _FlagPainter(code)),
      ),
    ),
  );
}

class _FlagPainter extends CustomPainter {
  _FlagPainter(this.code);

  final String code;

  static const _navy = Color(0xFF012169);
  static const _red = Color(0xFFC8102E);
  static const _white = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = Offset.zero & size;
    Paint fill(int c) => Paint()..color = Color(c);
    void bands(List<int> colors, {bool vertical = false}) {
      for (final (i, c) in colors.indexed) {
        canvas.drawRect(
          vertical
              ? Rect.fromLTWH(w * i / colors.length, 0, w / colors.length, h)
              : Rect.fromLTWH(0, h * i / colors.length, w, h / colors.length),
          fill(c),
        );
      }
    }

    switch (code) {
      case 'en':
        canvas.drawRect(r, Paint()..color = _navy);
        final diag = Paint();
        for (final (c, k) in const [(_white, 1.0), (_red, .4)]) {
          diag
            ..color = c
            ..strokeWidth = h * .2 * k;
          canvas
            ..drawLine(Offset.zero, Offset(w, h), diag)
            ..drawLine(Offset(0, h), Offset(w, 0), diag);
        }
        for (final (c, k) in const [(_white, .34), (_red, .2)]) {
          final p = Paint()..color = c;
          canvas
            ..drawRect(
              Rect.fromCenter(center: r.center, width: w, height: h * k),
              p,
            )
            ..drawRect(
              Rect.fromCenter(center: r.center, width: h * k, height: h),
              p,
            );
        }
      case 'hi':
        bands([0xFFFF9933, 0xFFFFFFFF, 0xFF138808]);
        canvas
          ..drawCircle(
            r.center,
            h * .13,
            Paint()
              ..color = const Color(0xFF000080)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.2,
          )
          ..drawCircle(r.center, h * .04, fill(0xFF000080));
      case 'es':
        canvas
          ..drawRect(r, fill(0xFFAA151B))
          ..drawRect(Rect.fromLTWH(0, h * .25, w, h * .5), fill(0xFFF1BF00));
      case 'fr':
        bands([0xFF0055A4, 0xFFFFFFFF, 0xFFEF4135], vertical: true);
      case 'pt':
        canvas
          ..drawRect(r, fill(0xFF009C3B))
          ..drawPath(
            Path()
              ..moveTo(w * .5, h * .12)
              ..lineTo(w * .92, h * .5)
              ..lineTo(w * .5, h * .88)
              ..lineTo(w * .08, h * .5)
              ..close(),
            fill(0xFFFFDF00),
          )
          ..drawCircle(r.center, h * .22, fill(0xFF002776));
      default:
        canvas.drawRect(r, Paint()..color = _white);
    }
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.code != code;
}
