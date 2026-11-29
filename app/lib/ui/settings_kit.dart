import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import 'look.dart';
import 'whole_words.dart';

/// Utseendet och byggstenarna som Inställningar och Notiser delar: färger
/// efter Ljust/mörkt, rubriker, brytare och val bland knappar.
class SettingsKit {
  SettingsKit(Palette sky)
    : p = sky.forAppearance(AppSettings.current.appearance);

  final Palette p;

  Color get background =>
      p.dark ? const Color(0xFF12172C) : const Color(0xFFF2F5FA);

  Color get accent =>
      p.dark ? const Color(0xFFFFC46B) : const Color(0xFF3D6A96);

  TextStyle style(double size, FontWeight w, {bool soft = false}) => TextStyle(
    fontFamily: 'Nunito',
    fontSize: size,
    fontWeight: w,
    color: soft ? p.inkSoft : p.ink,
    height: 1.3,
  );

  AppBar appBar(String title) => AppBar(
    backgroundColor: background,
    foregroundColor: p.ink,
    surfaceTintColor: Colors.transparent,
    title: Text(title, style: style(20, FontWeight.w800)),
  );

  Widget heading(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
    child: Text(
      text.toUpperCase(),
      style: style(14, FontWeight.w800, soft: true),
    ),
  );

  Widget toggle(
    String title,
    String text,
    bool value,
    ValueChanged<bool> onChanged,
  ) => SwitchListTile(
    title: WholeWords(title, style: style(17, FontWeight.w800)),
    subtitle: Text(text, style: style(14, FontWeight.w600, soft: true)),
    value: value,
    activeThumbColor: Colors.white,
    activeTrackColor: accent,
    onChanged: onChanged,
  );

  /// En knapp i ett val: fylld när den är vald. Ser ut som förut (38 dp
  /// hög), men trycket fångas 48 dp högt: Androids minsta mått för något
  /// man trycker på (AI-testrundan 2026-11-29).
  Widget chip(String label, bool on, VoidCallback onTap) => Semantics(
    selected: on,
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: on ? accent : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent, width: 1.5),
            ),
            child: Text(
              label,
              style: style(15, FontWeight.w800).copyWith(
                color: on
                    ? (p.dark ? const Color(0xFF12172C) : Colors.white)
                    : p.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  /// Rubrik, förklaring och knappar i rad.
  Widget chips(
    String title,
    String text,
    List<Widget> buttons, {
    bool indent = false,
  }) => Padding(
    padding: EdgeInsets.fromLTRB(indent ? 40 : 16, 10, 16, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: style(indent ? 16 : 17, FontWeight.w800)),
        Text(text, style: style(14, FontWeight.w600, soft: true)),
        const SizedBox(height: 3),
        Wrap(spacing: 8, children: buttons),
      ],
    ),
  );

  /// Ett val bland några.
  Widget choice<T>(
    String title,
    String text,
    List<(T, String)> options,
    T value,
    ValueChanged<T> onChanged, {
    bool indent = false,
  }) => chips(title, text, [
    for (final (option, label) in options)
      chip(label, option == value, () => onChanged(option)),
  ], indent: indent);
}
