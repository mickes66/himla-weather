import 'package:flutter/material.dart';

import '../data/warnings.dart';
import 'icons.dart';
import 'look.dart';
import '../data/language.dart';
import 'insets.dart';

Clock get _clock => const Clock();

/// Rutans färg efter nivån (som SMHI:s gul, orange och röd, ljusa).
Color warningTint(WarningLevel level) => switch (level) {
  WarningLevel.yellow => const Color(0xFFFFE680),
  WarningLevel.orange => const Color(0xFFFFB866),
  WarningLevel.red => const Color(0xFFFF8F85),
};

/// Den inre rutans tjocka kant: SMHI:s färger, mättade.
Color warningEdge(WarningLevel level) => switch (level) {
  WarningLevel.yellow => const Color(0xFFF2C21B),
  WarningLevel.orange => const Color(0xFFF08A24),
  WarningLevel.red => const Color(0xFFE0382E),
};

/// Dygn från idag till [t]: 0 idag, 1 imorgon … Avrundat: dygnen kring
/// sommartiden är 23 och 25 timmar.
int _days(DateTime t, DateTime now) =>
    (DateTime(
              t.year,
              t.month,
              t.day,
            ).difference(DateTime(now.year, now.month, now.day)).inHours /
            24)
        .round();

/// "idag", "imorgon" eller veckodagen.
String _day(DateTime t, DateTime now) => switch (_days(t, now)) {
  0 => tr.dayToday,
  1 => tr.dayTomorrow,
  _ => weekdayIn(t),
};

/// När varningen gäller: "Gäller nu till 18:00", "Gäller nu till imorgon
/// 05:00", "Idag 18:00 – imorgon 05:00", "Gäller tills vidare". Samma som
/// WarningCheck.timeText i Android (notisen).
String warningTime(Warning w, DateTime now) {
  final end = w.end;
  if (!w.start.isAfter(now)) {
    if (end == null) return tr.warnUntilFurther;
    return tr.warnNowUntil(
      _days(end, now) == 0 ? _clock.format(end) : _at(end, now),
    );
  }
  final text = end == null
      ? tr.warnFrom(_at(w.start, now))
      : _range(w.start, end, now);
  return text[0].toUpperCase() + text.substring(1);
}

/// "tisdag 00:00", "idag 18:00", med hårda mellanslag så att dag och tid
/// står ihop på en rad ("Gäller nu till måndag" / "00:00" såg klumpigt ut,
/// 2026-12-12; finskans "tiistaina klo 00:00" hålls också ihop).
String _at(DateTime t, DateTime now) =>
    tr.warnDayTime(_day(t, now), _clock.format(t)).replaceAll(' ', '\u00A0');

/// "tisdag 00:00 – torsdag 00:00", "idag 18:00–21:00".
String _range(DateTime start, DateTime end, DateTime now) {
  final from = _at(start, now);
  return _days(end, now) == _days(start, now)
      ? tr.warnRangeSameDay(from, _clock.format(end))
      : tr.warnRange(from, _at(end, now));
}

/// När en ihopslagen varning gäller igen efter ett uppehåll: "Igen tisdag
/// 00:00 – torsdag 00:00" (tills vidare: bara när den börjar); null när den
/// gäller i ett sträck. Samma som WarningCheck.againText i Android.
String? warningAgain(Warning w, DateTime now) {
  final later = w.spans.skip(1);
  if (later.isEmpty) return null;
  return tr.warnAgain(
    [
      for (final (from, to) in later)
        to == null ? _at(from, now) : _range(from, to, now),
    ].join(', '),
  );
}

/// En varning från SMHI i en inre ruta med tjock kant i varningens färg:
/// triangeln, nivå och vad, område och tid, början av texten och "Läs mer"
/// (trycket öppnar hela texten).
class WarningNow extends StatelessWidget {
  const WarningNow(this.warning, this.now, this.p, {super.key});

  final Warning warning;
  final DateTime now;
  final Palette p;

  TextStyle _style(double size, FontWeight w, {bool soft = false}) => TextStyle(
    fontFamily: 'Nunito',
    fontSize: size,
    fontWeight: w,
    color: soft ? p.inkSoft : p.ink,
    height: 1.3,
  );

  @override
  Widget build(BuildContext context) {
    final w = warning;
    final summary = w.summary;
    final again = warningAgain(w, now);
    return Semantics(
      button: true,
      label:
          '${w.levelName}: ${w.event}. ${w.area}. ${warningTime(w, now)}. '
          '${again == null ? '' : '$again. '}${tr.warningTapForMore}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => showWarning(context, w, now, p),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: warningEdge(w.level), width: 4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GlyphIcon(
                    w.level == WarningLevel.yellow
                        ? Glyph.warning
                        : Glyph.warningStrong,
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${w.levelName}: ${w.event}',
                      style: _style(17, FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${w.area} · ${warningTime(w, now)}',
                style: _style(13.5, FontWeight.w700, soft: true),
              ),
              if (again != null)
                Text(again, style: _style(13.5, FontWeight.w700, soft: true)),
              if (summary != null) ...[
                const SizedBox(height: 6),
                Text(
                  summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _style(14.5, FontWeight.w600),
                ),
              ],
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(tr.readMore, style: _style(14.5, FontWeight.w800)),
                    Icon(Icons.chevron_right_rounded, color: p.ink, size: 22),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hela varningen i ett blad underifrån: SMHI:s alla rubriker och texter.
void showWarning(BuildContext context, Warning w, DateTime now, Palette p) {
  final sheet = p.dark ? const Color(0xFF1F2850) : const Color(0xFFF7FAFD);
  TextStyle style(double size, FontWeight weight, {bool soft = false}) =>
      TextStyle(
        fontFamily: 'Nunito',
        fontSize: size,
        fontWeight: weight,
        color: soft ? p.inkSoft : p.ink,
        height: 1.4,
      );
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: sheet,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(24, 0, 24, bottomRoom(context)),
        children: [
          Row(
            children: [
              GlyphIcon(
                w.level == WarningLevel.yellow
                    ? Glyph.warning
                    : Glyph.warningStrong,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${w.levelName}: ${w.event}',
                  style: style(20, FontWeight.w800),
                ),
              ),
            ],
          ),
          // Ihopslagna varningar (FMI:s dygn): varje del med sitt område,
          // sin tid och sina texter.
          for (final (i, part)
              in (w.parts.isEmpty ? [w] : w.parts).indexed) ...[
            SizedBox(height: i == 0 ? 8 : 30),
            Text(
              '${part.area} · ${warningTime(part, now)}',
              style: style(15, FontWeight.w700, soft: true),
            ),
            for (final (code, title, text) in part.sections)
              // "Var?" (WHERE) säger ofta bara området igen.
              if (code != 'WHERE' ||
                  text.replaceAll('.', '').trim() != part.area) ...[
                const SizedBox(height: 18),
                Text(title, style: style(15, FontWeight.w800)),
                const SizedBox(height: 4),
                Text(text, style: style(15.5, FontWeight.w600)),
              ],
          ],
          const SizedBox(height: 24),
          Text(
            tr.warningSource(w.source),
            style: style(13, FontWeight.w600, soft: true),
          ),
        ],
      ),
    ),
  );
}
