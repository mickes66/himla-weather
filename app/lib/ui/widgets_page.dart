import 'package:flutter/material.dart';

import '../app_name.dart';
import '../data/app_settings.dart';
import '../data/follow.dart';
import 'home_widgets.dart';
import 'look.dart';
import 'settings_page.dart';
import '../data/language.dart';
import 'insets.dart';

/// Sidan Widgetar (menyn): widgetarnas utseende och de fem widgetarna med
/// storlek och innehåll, och Lägg till som ber hemskärmen lägga ut dem. Går
/// det inte står det hur man gör från hemskärmen.
class WidgetsPage extends StatefulWidget {
  const WidgetsPage({super.key, required this.sky});

  /// Himlens palett just nu; sidan följer inställningen Tema.
  final Palette sky;

  @override
  State<WidgetsPage> createState() => _WidgetsPageState();
}

class _WidgetsPageState extends State<WidgetsPage> {
  WidgetTheme _theme = WidgetTheme.sky;
  WidgetOpacity _opacity = WidgetOpacity.glass;

  /// Följ med i bakgrunden (Inställningar); null utan Android.
  bool? _follow;

  @override
  void initState() {
    super.initState();
    homeWidgetTheme().then((t) {
      if (mounted) setState(() => _theme = t);
    });
    homeWidgetOpacity().then((o) {
      if (mounted) setState(() => _opacity = o);
    });
    _loadFollow();
  }

  Future<void> _loadFollow() async {
    final on = await Follow.isOn();
    if (mounted) setState(() => _follow = on);
  }

  static List<(String, String, int, int, String)> get _kinds => [
    ('small', tr.widgetSmall, 2, 2, tr.widgetSmallText),
    ('strip', tr.widgetStrip, 4, 1, tr.widgetStripText),
    ('medium', tr.widgetMedium, 4, 2, tr.widgetMediumText),
    ('days', tr.widgetDays, 4, 2, tr.widgetDaysText),
    ('large', tr.widgetLarge, 4, 3, tr.widgetLargeText),
  ];

  @override
  Widget build(BuildContext context) {
    final p = widget.sky.forAppearance(AppSettings.current.appearance);
    final background = p.dark
        ? const Color(0xFF12172C)
        : const Color(0xFFF2F5FA);
    final card = p.dark ? Colors.white.withValues(alpha: 0.07) : Colors.white;
    final accent = p.dark ? const Color(0xFFFFC46B) : const Color(0xFF3D6A96);
    TextStyle style(double size, FontWeight w, {bool soft = false}) =>
        TextStyle(
          fontFamily: 'Nunito',
          fontSize: size,
          fontWeight: w,
          color: soft ? p.inkSoft : p.ink,
          height: 1.4,
        );

    // Valen som knappar, som i Inställningar.
    Widget pills<T>(
      List<(T, String)> options,
      T value,
      ValueChanged<T> onChanged,
    ) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (option, label) in options)
          Semantics(
            selected: option == value,
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onChanged(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: option == value ? accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent, width: 1.5),
                ),
                child: Text(
                  label,
                  style: style(15, FontWeight.w800).copyWith(
                    color: option == value
                        ? (p.dark ? const Color(0xFF12172C) : Colors.white)
                        : p.ink,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    Future<void> add(String kind) async {
      if (await pinHomeWidget(kind)) return;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr.widgetCannotAdd)));
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        title: Text(tr.menuWidgets, style: style(20, FontWeight.w800)),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomRoom(context)),
        children: [
          Text(tr.widgetIntro, style: style(15, FontWeight.w600, soft: true)),
          // Var widgetarna gäller, och vägen till Följ med i bakgrunden.
          if (_follow case final follow?) ...[
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsPage(sky: widget.sky),
                  ),
                );
                _loadFollow();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      follow
                          ? Icons.near_me_rounded
                          : Icons.location_on_outlined,
                      color: accent,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        follow ? tr.widgetFollowOn : tr.widgetFollowOff,
                        style: style(15, FontWeight.w600, soft: true),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(tr.widgetLook, style: style(17, FontWeight.w800)),
          Text(switch (_theme) {
            WidgetTheme.sky => tr.setThemeSkyHint,
            WidgetTheme.light => tr.setThemeLightHint,
            WidgetTheme.dark => tr.setThemeDarkHint,
          }, style: style(14, FontWeight.w600, soft: true)),
          const SizedBox(height: 8),
          pills(
            [
              (WidgetTheme.sky, tr.setThemeSky),
              (WidgetTheme.light, tr.setThemeLight),
              (WidgetTheme.dark, tr.setThemeDark),
            ],
            _theme,
            (t) {
              setState(() => _theme = t);
              setHomeWidgetTheme(t);
            },
          ),
          const SizedBox(height: 20),
          Text(tr.widgetBackground, style: style(17, FontWeight.w800)),
          Text(switch (_opacity) {
            WidgetOpacity.solid => tr.widgetSolidHint,
            WidgetOpacity.glass => tr.widgetGlassHint,
            WidgetOpacity.clear => tr.widgetClearHint,
            WidgetOpacity.none => tr.widgetNoneHint,
          }, style: style(14, FontWeight.w600, soft: true)),
          const SizedBox(height: 8),
          pills(
            [
              (WidgetOpacity.solid, tr.widgetSolid),
              (WidgetOpacity.glass, tr.widgetGlass),
              (WidgetOpacity.clear, tr.widgetClear),
              (WidgetOpacity.none, tr.widgetNone),
            ],
            _opacity,
            (o) {
              setState(() => _opacity = o);
              setHomeWidgetOpacity(o);
            },
          ),
          for (final (kind, name, w, h, text) in _kinds) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Förhandsbilden med exempelväder på appens språk, samma
                  // som i telefonens widgetlista (scripts/widgetbilder).
                  Center(
                    child: Image.asset(
                      'assets/widgets/${Language.current}/$kind.webp',
                      height: kind == 'strip' ? 64 : 150,
                      fit: BoxFit.contain,
                      semanticLabel: tr.widgetExample(name),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$name  ·  $w×$h',
                              style: style(16, FontWeight.w800),
                            ),
                            Text(
                              text,
                              style: style(13.5, FontWeight.w600, soft: true),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => add(kind),
                        style: TextButton.styleFrom(foregroundColor: accent),
                        child: Text(
                          tr.widgetAdd,
                          style: style(
                            14.5,
                            FontWeight.w800,
                          ).copyWith(color: accent),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(tr.widgetFromHome, style: style(16, FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            tr.widgetFromHomeText(appName),
            style: style(14.5, FontWeight.w600, soft: true),
          ),
        ],
      ),
    );
  }
}
