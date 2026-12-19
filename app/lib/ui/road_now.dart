import 'package:flutter/material.dart';

import '../data/app_info.dart';
import '../data/roads.dart';
import 'icons.dart';
import 'look.dart';
import '../data/language.dart';
import 'insets.dart';

TextStyle _style(Palette p, double size, FontWeight w, {bool soft = false}) =>
    TextStyle(
      fontFamily: 'Nunito',
      fontSize: size,
      fontWeight: w,
      color: soft ? p.inkSoft : p.ink,
      height: 1.3,
    );

/// Rubriken: varningstriangeln och vad det gäller.
Widget _headline(RoadReport report, Palette p, double icon, double size) => Row(
  children: [
    GlyphIcon(report.severe ? Glyph.warningStrong : Glyph.warning, size: icon),
    const SizedBox(width: 10),
    Expanded(
      child: Text(report.headline, style: _style(p, size, FontWeight.w800)),
    ),
  ],
);

/// När Trafikverket satte väglaget: "sedan 06:26", "sedan igår 22:10".
String? _since(DateTime? t, DateTime now) {
  if (t == null) return null;
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(t.year, t.month, t.day)).inDays;
  return tr.roadsSince(
    days <= 0
        ? 'today'
        : days == 1
        ? 'yesterday'
        : 'other',
    hhmm(t),
    weekdayIn(t),
  );
}

/// En vägsträcka: väg och sträcka, sedan väglag, varning, orsak och sedan
/// när.
List<Widget> _stretch(RoadStretch s, Palette p, DateTime now) => [
  Text('${s.road} ${s.place}', style: _style(p, 15, FontWeight.w800)),
  Text(
    [?s.label, ?s.warning, ?s.cause, ?_since(s.since, now)].join(' · '),
    style: _style(p, 13.5, FontWeight.w600, soft: true),
  ),
];

/// Källraderna, en per källa; Vejdirektoratets länkar till vd.dk, som deras
/// villkor ber om. Står både i rutan och i bladet: licenserna vill ha källan
/// vid datan, och i Danmark och Norge (bara stationer) går rutan inte att
/// öppna (2026-12-12).
List<Widget> _sources(RoadReport report, Palette p, double size) => [
  for (final source in report.sourceLinks)
    source.url == null
        ? Text(source.text, style: _style(p, size, FontWeight.w600, soft: true))
        : InkWell(
            onTap: () => openLink(source.url!),
            child: Text(
              source.text,
              style: _style(
                p,
                size,
                FontWeight.w600,
                soft: true,
              ).copyWith(decoration: TextDecoration.underline),
            ),
          ),
];

/// Vägvädret när det finns något att varna för: en varningstriangel och en
/// rubrik, de drabbade vägsträckorna (högst tre, sedda från [place]) och
/// närmaste mätstation. Finns det fler sträckor går rutan att trycka på och
/// visar då alla i ett blad.
class RoadNow extends StatelessWidget {
  const RoadNow(this.report, this.place, this.now, this.p, {super.key});

  final RoadReport report;

  /// Ortens namn, så att sträckorna från orten skrivs från den.
  final String place;
  final DateTime now;
  final Palette p;

  @override
  Widget build(BuildContext context) {
    final all = report.stretchesFrom(place);
    final shown = all.take(3).toList();
    final more = all.length - shown.length;
    final measured = report.measured;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _headline(report, p, 34, 17),
        for (final s in shown) ...[
          const SizedBox(height: 8),
          ..._stretch(s, p, now),
        ],
        if (more > 0) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Text(tr.roadsMore(more), style: _style(p, 13.5, FontWeight.w800)),
              Icon(Icons.chevron_right_rounded, color: p.ink, size: 20),
            ],
          ),
        ],
        if (measured != null) ...[
          const SizedBox(height: 8),
          Text(measured, style: _style(p, 13.5, FontWeight.w700, soft: true)),
        ],
        const SizedBox(height: 8),
        ..._sources(report, p, 12.5),
      ],
    );
    return Semantics(
      button: more > 0,
      label: [
        report.headline,
        for (final s in shown) '${s.road} ${s.place}: ${s.text}',
        if (more > 0) tr.roadsMore(more),
        ?measured,
        ...report.sourceLines,
        if (more > 0) tr.warningTapForMore,
      ].join('. '),
      excludeSemantics: true,
      child: more == 0
          ? body
          : InkWell(
              onTap: () => showRoads(context, report, place, now, p),
              borderRadius: BorderRadius.circular(17),
              child: body,
            ),
    );
  }
}

/// Alla sträckor i ett blad underifrån, som SMHI:s varningar.
void showRoads(
  BuildContext context,
  RoadReport report,
  String place,
  DateTime now,
  Palette p,
) {
  final sheet = p.dark ? const Color(0xFF1F2850) : const Color(0xFFF7FAFD);
  final measured = report.measured;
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
          _headline(report, p, 40, 20),
          for (final s in report.stretchesFrom(place)) ...[
            const SizedBox(height: 14),
            ..._stretch(s, p, now),
          ],
          if (measured != null) ...[
            const SizedBox(height: 18),
            Text(measured, style: _style(p, 14, FontWeight.w700, soft: true)),
          ],
          const SizedBox(height: 24),
          ..._sources(report, p, 13),
        ],
      ),
    ),
  );
}
