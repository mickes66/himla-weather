import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data/moon.dart';
import '../../ui/look.dart';
import '../base.dart';
import 'weather_icons.dart';

/// Bakgrunden: himlens gradient efter väder och soltid, och vädret självt i
/// lugn rörelse: varma solstrålar som böljar, moln i två lager som glider åt
/// sidan, regn, snö, gulvita blixtar vid åska, månen och blinkande stjärnor
/// (och ibland ett stjärnfall) en klar natt, dimstråk. Klockan går fritt i
/// sekunder, så allt kan röra sig i sin egen takt utan skarvar. Stilla när
/// [animate] är av (bilder) eller telefonen ber om mindre rörelse; Flutter
/// pausar den när appen inte syns. Med [surface] övergår himlen i en jämn
/// färgton längre ner (B).
// Inte fri: se LICENSE-ARTWORK.

/// Himlen och vädret för SkyBackground (lib/ui/sky_scene.dart).
CustomPainter skyPainter(
  Palette p,
  Look look,
  ValueNotifier<double> time,
  double moonPhase,
  Season season,
  SkyLayer layer,
  Offset bodyAt, {
  Offset Function()? origin,
  required Size screen,
  bool figures = true,
}) => _Scene(
  p,
  look,
  time,
  moonPhase,
  season,
  layer,
  bodyAt,
  origin: origin,
  screen: screen,
  figures: figures,
);

/// Ett tal i 0…1 som upprepar sig.
double _frac(double x) => x - x.floorToDouble();

/// Molnens ton: vackert väder, mulet, oväder.
enum _Sky { fair, grey, overcast, storm }

/// Himlen i nattens anda: tydliga, tecknade former och klara kontraster.
class _Scene extends CustomPainter {
  _Scene(
    this.p,
    this.look,
    this.time,
    this.moonPhase,
    this.season,
    this.layer,
    this.bodyAt, {
    this.origin,
    required this.screen,
    this.figures = true,
  }) : super(repaint: time);

  final bool figures;

  final Palette p;
  final Look look;
  final ValueNotifier<double> time;
  final double moonPhase;
  final Season season;
  final SkyLayer layer;
  final Offset bodyAt;

  /// För framför-lagret: var på skärmen lagret ligger.
  final Offset Function()? origin;
  final Size screen;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    canvas.clipRect(Offset.zero & size);
    final wet = look.fall != Fall.none || look.thunder;
    if (layer == SkyLayer.front) {
      // Figurerna i skärmens koordinater, flyttade till där lagret ligger.
      final at = origin?.call() ?? Offset.zero;
      canvas.translate(-at.dx, -at.dy);
      if (figures) _figures(canvas, screen, t, wet);
      return;
    }
    final clearish = look.cover == Cover.clear || look.cover == Cover.partly;
    // Sol eller måne efter om solen är uppe, inte efter himlens ton: i
    // skymningen är himlen mörk fast solen ännu inte gått ner.
    if (!look.night && !wet && clearish && !look.fog) _sun(canvas, size, t);
    if (look.night && !wet && look.cover != Cover.overcast && !look.fog) {
      _stars(
        canvas,
        size,
        t,
        look.cover == Cover.clear ? 60 : 24,
        behind: clearish ? _skyBody(size) : null,
      );
      if (clearish) _moon(canvas, size, t);
      if (look.cover == Cover.clear) _shootingStar(canvas, size, t);
    }
    // Vid dimma syns bara dimman, inga moln.
    if ((look.cover != Cover.clear || wet) && !look.fog) {
      final overcast = look.cover == Cover.overcast;
      final kind = look.thunder || look.fall == Fall.rain
          ? _Sky.storm
          : overcast && !wet
          ? _Sky.overcast
          : wet
          ? _Sky.grey
          : _Sky.fair;
      final dense = wet || overcast || look.cover == Cover.mostly;
      _clouds(canvas, size, t, kind, dense: dense, full: overcast);
    }
    if (look.fog) _fog(canvas, size, t);
    switch (look.fall) {
      case Fall.drizzle:
        _rain(canvas, size, t, 45);
      case Fall.rain:
        _rain(canvas, size, t, look.thunder ? 110 : 95);
      case Fall.sleet:
        _rain(canvas, size, t, 40);
        _snow(canvas, size, t, 30);
      case Fall.snow:
        _snow(canvas, size, t, 60);
      case Fall.none:
        if (look.thunder) _rain(canvas, size, t, 50);
    }
    if (figures) {
      _ground(canvas, size, t);
      if (layer == SkyLayer.all) _figures(canvas, size, t, wet);
    }
    if (look.thunder) _lightning(canvas, size, t);
  }

  // ------------------------------------------------------------ årstiden

  /// Årstidens mark: snödrivor på vintern, en äng på sommaren.
  void _ground(Canvas canvas, Size size, double t) {
    switch (season) {
      case Season.winter:
        _snowGround(canvas, size, t);
      case Season.summer:
        _meadow(canvas, size, t);
      case Season.spring || Season.autumn:
        break;
    }
  }

  /// Årstidens figurer: löv på hösten, fåglar och blomblad på våren. Bara
  /// dagtid i fint väder (sol, halvklart). Kan ritas framför innehållet.
  void _figures(Canvas canvas, Size size, double t, bool wet) {
    final fine =
        !p.dark &&
        !look.night &&
        !wet &&
        !look.fog &&
        (look.cover == Cover.clear || look.cover == Cover.partly);
    if (!fine) return;
    switch (season) {
      case Season.autumn:
        _leaves(canvas, size, t);
      case Season.spring:
        _birds(canvas, size, t);
        _petals(canvas, size, t);
      case Season.winter || Season.summer:
        break;
    }
  }

  /// Ett löv: spetsig oval med stjälk och nerv.
  Path _leaf(double s) => Path()
    ..moveTo(0, -s)
    ..quadraticBezierTo(s * 0.75, -s * 0.2, 0, s)
    ..quadraticBezierTo(-s * 0.75, -s * 0.2, 0, -s)
    ..close();

  /// Höstlöv som dalar, vajar och snurrar (vänds som om de vore platta).
  void _leaves(Canvas canvas, Size size, double t) {
    const colors = [
      Color(0xFFE8742A),
      Color(0xFFF2B13C),
      Color(0xFFC94F2C),
      Color(0xFFD98E32),
      Color(0xFFB8432A),
    ];
    final r = Random(21);
    for (var i = 0; i < 6; i++) {
      final x0 = r.nextDouble();
      final y0 = r.nextDouble();
      final fall = 0.035 + r.nextDouble() * 0.03; // skärmhöjder per sekund
      final s = 9 + r.nextDouble() * 7;
      final phase = r.nextDouble() * 2 * pi;
      final color = colors[i % colors.length];
      final y = _frac(y0 + fall * t) * (size.height + 40) - 20;
      final x = _frac(x0 + t * 0.012) * size.width + sin(t * 0.9 + phase) * 26;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(sin(t * 0.7 + phase) * 1.2 + t * 0.3);
      canvas.scale(0.35 + 0.65 * cos(t * 1.3 + phase).abs(), 1);
      final leaf = _leaf(s);
      final dim = p.dark ? 0.55 : 1.0;
      canvas.drawPath(
        leaf,
        Paint()..color = color.withValues(alpha: 0.95 * dim),
      );
      canvas.drawPath(
        leaf,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFF7A3418).withValues(alpha: 0.6 * dim),
      );
      canvas.drawLine(
        Offset(0, -s * 0.7),
        Offset(0, s * 1.35),
        Paint()
          ..strokeWidth = 1
          ..color = const Color(0xFF7A3418).withValues(alpha: 0.55 * dim),
      );
      canvas.restore();
    }
  }

  /// Snö på marken: mjuka drivor längst ner som glittrar lite.
  void _snowGround(Canvas canvas, Size size, double t) {
    final h = size.height, w = size.width;
    final base = h - 62;
    double crest(double x) =>
        base -
        14 * sin(x / w * 2 * pi * 1.5 + 0.6) -
        7 * sin(x / w * 2 * pi * 3.3 + 1.7);
    final drift = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 6) {
      drift.lineTo(x, crest(x));
    }
    drift
      ..lineTo(w, h)
      ..close();
    // Blå skugga under kanten, så att drivan syns mot en ljus himmel.
    canvas.drawPath(
      drift.shift(const Offset(0, -3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = const Color(0xFF7FA3D6)
            .withValues(alpha: p.dark ? 0.12 : 0.22),
    );
    canvas.drawPath(
      drift,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: p.dark
              ? [const Color(0xFFC9D3EE), const Color(0xFF8E9AC2)]
              : [Colors.white, const Color(0xFFD3E1F3)],
        ).createShader(Rect.fromLTWH(0, base - 24, w, h - base + 24)),
    );
    canvas.drawPath(
      drift,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = (p.dark ? Colors.white : const Color(0xFFA9C2E2)).withValues(
          alpha: 0.5,
        ),
    );
    final r = Random(9);
    for (var i = 0; i < 14; i++) {
      final pos = Offset(r.nextDouble() * w, base + 8 + r.nextDouble() * 30);
      final glint = max(0.0, sin(2 * pi * (t / (2 + r.nextDouble() * 3)) + i));
      if (glint < 0.6) continue;
      final arm = 3.5 * glint;
      final paint = Paint()
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = (p.dark ? Colors.white : const Color(0xFF8DB4E6)).withValues(
          alpha: glint,
        );
      canvas.drawLine(pos - Offset(arm, 0), pos + Offset(arm, 0), paint);
      canvas.drawLine(pos - Offset(0, arm), pos + Offset(0, arm), paint);
    }
    final x = w - max(58.0, w * 0.15);
    // Ritad i 1,8 gånger sin grundstorlek, skalad kring fötterna.
    final foot = Offset(x, crest(x) + 4);
    canvas.save();
    canvas.translate(foot.dx, foot.dy);
    canvas.scale(1.8);
    canvas.translate(-foot.dx, -foot.dy);
    _snowman(canvas, foot, t);
    canvas.restore();
  }

  /// En snögubbe till höger på drivan: tre snöbollar, kolögon, morotsnäsa,
  /// halsduk och svart hatt. Blinkar ibland och halsduken vickar i vinden.
  /// I mörkt läge blåtonad som drivorna. [foot] är där den står.
  void _snowman(Canvas canvas, Offset foot, double t) {
    final dark = p.dark;
    // Mörkt läge: färgerna dras mot drivornas skuggblå så att den inte lyser.
    Color tone(Color c) =>
        dark ? Color.lerp(c, const Color(0xFF5E6890), 0.4)! : c;
    final snowTop = dark ? const Color(0xFFD3DCF3) : Colors.white;
    final snowLow = dark ? const Color(0xFF9AA6CC) : const Color(0xFFD6E3F4);
    final rim = (dark ? Colors.white : const Color(0xFF9DB8DC)).withValues(
      alpha: dark ? 0.45 : 0.9,
    );
    final coal = tone(const Color(0xFF26262E));

    // Skugga i snön där den står.
    canvas.drawOval(
      Rect.fromCenter(center: foot + const Offset(3, 1), width: 46, height: 9),
      Paint()
        ..color = const Color(0xFF7FA3D6).withValues(alpha: dark ? 0.2 : 0.3),
    );

    // Bollarna nerifrån; var och en sjunker in lite i den under.
    const radii = [17.0, 12.5, 9.5];
    final centers = <Offset>[];
    var y = foot.dy;
    for (final r in radii) {
      final c = Offset(foot.dx, y - r);
      centers.add(c);
      y = c.dy - r * 0.55;
    }
    for (var i = 0; i < radii.length; i++) {
      final c = centers[i], r = radii[i];
      final ball = Rect.fromCircle(center: c, radius: r);
      canvas.drawOval(
        ball,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.45, -0.5),
            radius: 1.1,
            colors: [snowTop, snowLow],
          ).createShader(ball),
      );
      canvas.drawOval(
        ball,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = rim,
      );
    }

    final body = centers[1], head = centers[2];
    final hr = radii[2];
    final dot = Paint()..color = coal;

    // Knappar av kol på mittenbollen.
    for (final dy in [-4.5, 1.0, 6.5]) {
      canvas.drawCircle(body + Offset(0, dy), 1.5, dot);
    }

    // Ögon: blinkar en kort stund ungefär var femte sekund (inte vid t = 0,
    // så att en stillastående himmel har öppna ögon).
    final blink = (t + 2) % 5.3 < 0.16;
    for (final dx in [-3.4, 3.0]) {
      final eye = head + Offset(dx, -2.2);
      if (blink) {
        canvas.drawLine(
          eye - const Offset(1.6, 0),
          eye + const Offset(1.6, 0),
          Paint()
            ..strokeWidth = 1.2
            ..strokeCap = StrokeCap.round
            ..color = coal,
        );
      } else {
        canvas.drawCircle(eye, 1.4, dot);
      }
    }
    // Leende av små kolbitar.
    for (var k = 0; k < 5; k++) {
      final a = pi * (0.25 + 0.125 * k);
      canvas.drawCircle(
        head + Offset(cos(a) * 4.2 - 0.4, 1.2 + sin(a) * 2.6),
        0.75,
        dot,
      );
    }
    // Morotsnäsan pekar in mot skärmen.
    final nose = head + const Offset(-0.6, 0.6);
    canvas.drawPath(
      Path()
        ..moveTo(nose.dx, nose.dy - 1.6)
        ..lineTo(nose.dx - 8, nose.dy + 0.8)
        ..lineTo(nose.dx, nose.dy + 1.6)
        ..close(),
      Paint()..color = tone(const Color(0xFFF08A2C)),
    );

    // Halsduken: ett band runt halsen och en flik som vickar i vinden.
    final scarf = tone(const Color(0xFFE5532D));
    final scarfDark = tone(const Color(0xFFB83E22));
    final neck = Offset(head.dx, head.dy + hr * 0.82);
    final sway = sin(t * 1.6) * 0.16 + sin(t * 2.9 + 1) * 0.05;
    canvas.save();
    canvas.translate(neck.dx + 5.5, neck.dy + 1);
    canvas.rotate(-0.12 + sway);
    final tail = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-2.4, 0, 4.8, 13),
      const Radius.circular(1.6),
    );
    canvas.drawRRect(tail, Paint()..color = scarfDark);
    // Fransar längst ner.
    for (final fx in [-1.6, 0.0, 1.6]) {
      canvas.drawLine(
        Offset(fx, 13),
        Offset(fx, 15.2),
        Paint()
          ..strokeWidth = 0.9
          ..strokeCap = StrokeCap.round
          ..color = scarfDark,
      );
    }
    canvas.restore();
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: neck, width: hr * 2.15, height: 5.2),
        const Radius.circular(2.6),
      ),
      Paint()..color = scarf,
    );
    canvas.drawLine(
      neck + Offset(-hr * 0.9, 0.4),
      neck + Offset(hr * 0.9, 0.4),
      Paint()
        ..strokeWidth = 0.9
        ..color = scarfDark.withValues(alpha: 0.7),
    );

    // Svart hatt, lite på sned.
    final hat = tone(const Color(0xFF1C1C24));
    canvas.save();
    canvas.translate(head.dx + 0.8, head.dy - hr * 0.72);
    canvas.rotate(0.1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -1.6, 22, 3.4),
        const Radius.circular(1.7),
      ),
      Paint()..color = hat,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -14, 14, 13),
        const Radius.circular(1.6),
      ),
      Paint()..color = hat,
    );
    // Hattbandet.
    canvas.drawRect(
      const Rect.fromLTWH(-7, -4.6, 14, 2.6),
      Paint()..color = scarfDark,
    );
    canvas.restore();
  }

  /// Små, gulliga fåglar sedda från sidan som flyger förbi då och då: en i
  /// taget, ibland två samtidigt (de två har olika långa varv). Några är
  /// blåmesar, några rödhakar; mitt på skärmen sjunger de en liten trudelutt.
  void _birds(Canvas canvas, Size size, double t) {
    const kinds = [
      // kropp, bröst, vinge, huvud
      (
        Color(0xFF6FA8E8),
        Color(0xFFFFD84A),
        Color(0xFF4A82CC),
        Color(0xFF3F74BF),
      ), // blåmes
      (
        Color(0xFFB98C66),
        Color(0xFFF2894A),
        Color(0xFF8E6A4C),
        Color(0xFFB98C66),
      ), // rödhake
    ];
    for (final (i, period, speed, y0, s) in [
      (0, 26.0, 42.0, 120.0, 1.3),
      (1, 41.0, 34.0, 200.0, 1.15),
    ]) {
      final span = size.width + 120;
      final along = (t + i * 13) % period; // sekunder in i varvet
      if (along * speed > span) continue; // mellan varven: ingen fågel
      final round = ((t + i * 13) / period).floor();
      final x = -60 + along * speed;
      final y = y0 - (sin(t * 3 + i * 2.1)).abs() * 8;
      final (body, breast, wingColor, head) = kinds[(round + i) % kinds.length];
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(s);
      _bird(canvas, body, breast, wingColor, head, sin(t * 11 + i * 1.7));
      canvas.restore();
      // Sjunger när den är ungefär mitt på skärmen.
      final singAt = (size.width * 0.35 + 60) / speed;
      final since = along - singAt;
      if (since > 0 && since < 2.4) {
        _song(canvas, Offset(x + 18 * s, y - 10 * s), since, round + i);
      }
    }
  }

  /// En liten trudelutt: tre tecknade noter av olika slag som poppar ut efter
  /// varandra och vickar uppåt medan de tonar bort.
  void _song(Canvas canvas, Offset from, double since, int seed) {
    const colors = [
      Color(0xFFFF8FB1),
      Color(0xFF6FB7FF),
      Color(0xFFFFC94A),
      Color(0xFF9B8CFF),
    ];
    final r = Random(seed);
    for (var k = 0; k < 3; k++) {
      // Slumpas före hoppet nedan, så att noterna inte byter form mellan bilderna.
      final kind = r.nextInt(3);
      final grow = 0.9 + 0.2 * r.nextDouble();
      final age = since - k * 0.35;
      if (age < 0 || age > 1.6) continue;
      final pop = min(1.0, age / 0.18); // poppar upp
      final fade = 1 - max(0.0, (age - 0.9) / 0.7).toDouble();
      final at =
          from + Offset(6 + k * 9 + sin(age * 6 + k) * 4, -age * 34 - k * 4);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(sin(age * 5 + k) * 0.25);
      canvas.scale(pop * grow);
      _note(canvas, kind, colors[(seed + k) % colors.length], fade);
      canvas.restore();
    }
  }

  /// En småfågel från sidan, mot höger, i en ruta runt origo; [flap] −1…1.
  void _bird(
    Canvas canvas,
    Color body,
    Color breast,
    Color wingColor,
    Color head,
    double flap,
  ) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF2E3A55);
    // Stjärt.
    final tail = Path()
      ..moveTo(-8, -1)
      ..lineTo(-17, -5)
      ..lineTo(-16, 2)
      ..close();
    canvas.drawPath(tail, Paint()..color = wingColor);
    canvas.drawPath(tail, line);
    // Kropp med bröst.
    final bodyRect = const Rect.fromLTRB(-11, -7, 9, 7);
    canvas.drawOval(bodyRect, Paint()..color = body);
    canvas.save();
    canvas.clipPath(Path()..addOval(bodyRect));
    canvas.drawOval(
      const Rect.fromLTRB(-4, -2, 12, 10),
      Paint()..color = breast,
    );
    canvas.restore();
    canvas.drawOval(bodyRect, line);
    // Huvud, öga, näbb.
    const headC = Offset(8, -6);
    canvas.drawCircle(headC, 5.2, Paint()..color = head);
    canvas.drawCircle(headC, 5.2, line);
    canvas.drawCircle(
      headC + const Offset(1.6, -0.6),
      1.4,
      Paint()..color = const Color(0xFF1E2433),
    );
    canvas.drawCircle(
      headC + const Offset(2.0, -1.1),
      0.5,
      Paint()..color = Colors.white,
    );
    final beak = Path()
      ..moveTo(12.6, -7)
      ..lineTo(17, -5.6)
      ..lineTo(12.4, -4.2)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFF2A33A));
    canvas.drawPath(beak, line);
    // Vingen flaxar runt axeln.
    canvas.save();
    canvas.translate(-1, -3);
    canvas.rotate(-0.35 - 0.75 * flap);
    final wing = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-6, -11, -13, -6)
      ..quadraticBezierTo(-8, 1, 0, 0)
      ..close();
    canvas.drawPath(wing, Paint()..color = wingColor);
    canvas.drawPath(wing, line);
    canvas.restore();
  }

  /// En tecknad not (ritad, inte ett tecken ur typsnittet): 0 åttondel,
  /// 1 två sammanbundna åttondelar, 2 fjärdedel. Färgad med mörk kontur.
  void _note(Canvas canvas, int kind, Color color, double alpha) {
    final fill = Paint()..color = color.withValues(alpha: alpha);
    final ink = Paint()
      ..color = const Color(0xFF2E3A55).withValues(alpha: 0.85 * alpha)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    void head(Offset c) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(-0.35);
      const oval = Rect.fromLTRB(-4, -2.9, 4, 2.9);
      canvas.drawOval(oval, fill);
      canvas.drawOval(oval, ink);
      canvas.restore();
    }

    final stem = Paint()
      ..color = const Color(0xFF2E3A55).withValues(alpha: 0.85 * alpha)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    switch (kind) {
      case 1:
        // Två noter med en balk.
        head(Offset.zero);
        head(const Offset(10, -2));
        canvas.drawLine(const Offset(3.6, -1), const Offset(3.6, -14), stem);
        canvas.drawLine(const Offset(13.6, -3), const Offset(13.6, -16), stem);
        final beam = Path()
          ..moveTo(3.6, -14)
          ..lineTo(13.6, -16)
          ..lineTo(13.6, -12.6)
          ..lineTo(3.6, -10.6)
          ..close();
        canvas.drawPath(beam, fill);
        canvas.drawPath(beam, ink);
      case 2:
        head(Offset.zero);
        canvas.drawLine(const Offset(3.6, -1), const Offset(3.6, -15), stem);
      default:
        head(Offset.zero);
        canvas.drawLine(const Offset(3.6, -1), const Offset(3.6, -15), stem);
        final flag = Path()
          ..moveTo(3.6, -15)
          ..quadraticBezierTo(10, -12, 8.5, -6)
          ..quadraticBezierTo(8, -10, 3.6, -11)
          ..close();
        canvas.drawPath(flag, fill);
        canvas.drawPath(flag, ink);
    }
  }

  /// Rosa blomblad som dalar på våren.
  void _petals(Canvas canvas, Size size, double t) {
    final r = Random(17);
    for (var i = 0; i < 4; i++) {
      final x0 = r.nextDouble();
      final y0 = r.nextDouble();
      final fall = 0.025 + r.nextDouble() * 0.025;
      final phase = r.nextDouble() * 2 * pi;
      final y = _frac(y0 + fall * t) * (size.height + 30) - 15;
      final x = _frac(x0 + t * 0.01) * size.width + sin(t * 1.1 + phase) * 18;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 0.8 + phase);
      canvas.scale(0.4 + 0.6 * cos(t * 1.6 + phase).abs(), 1);
      canvas.drawOval(
        const Rect.fromLTRB(-5, -3.2, 5, 3.2),
        Paint()
          ..color = const Color(0xFFF7B6CC)
              .withValues(alpha: p.dark ? 0.5 : 0.9),
      );
      canvas.restore();
    }
  }

  /// En äng längst ner: gräs och blommor som gungar i vinden.
  void _meadow(Canvas canvas, Size size, double t) {
    final h = size.height, w = size.width;
    final dim = p.dark ? 0.5 : 1.0;
    final r = Random(19);
    final grass = Paint()
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < w; x += 5) {
      final len = 14 + r.nextDouble() * 18;
      final sway = sin(t * 1.2 + x / 40) * 4;
      grass.color = Color.lerp(
        const Color(0xFF6CBF4A),
        const Color(0xFF3F8F3A),
        r.nextDouble(),
      )!.withValues(alpha: dim);
      canvas.drawLine(Offset(x, h), Offset(x + sway, h - len), grass);
    }
    const heads = [
      (Color(0xFFFFFFFF), Color(0xFFF9C23C)), // prästkrage
      (Color(0xFFE5483B), Color(0xFF2E2A2A)), // vallmo
      (Color(0xFF5B8DEF), Color(0xFF2F4FA8)), // blåklint
      (Color(0xFFFFD23F), Color(0xFFE79A1E)), // smörblomma
    ];
    for (var i = 0; i < 11; i++) {
      final x = (i + 0.5) * w / 11 + (r.nextDouble() - 0.5) * 18;
      final stem = 30 + r.nextDouble() * 28;
      final sway = sin(t * 1.1 + i * 0.9) * 0.12;
      final top = Offset(x + sin(sway) * stem, h - cos(sway) * stem);
      canvas.drawLine(
        Offset(x, h),
        top,
        Paint()
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF4E9A3E).withValues(alpha: dim),
      );
      final (petal, center) = heads[i % heads.length];
      final petalPaint = Paint()..color = petal.withValues(alpha: dim);
      final rr = 5.5 + r.nextDouble() * 2;
      for (var k = 0; k < 6; k++) {
        final a = k * pi / 3 + t * 0.2;
        canvas.drawCircle(
          top + Offset(cos(a), sin(a)) * rr,
          rr * 0.62,
          petalPaint,
        );
      }
      canvas.drawCircle(
        top,
        rr * 0.55,
        Paint()..color = center.withValues(alpha: dim),
      );
    }
  }

  /// Platsen för solen och månen: mellan ortnamnet och menyknappen.
  Offset _skyBody(Size size) => Offset(size.width * bodyAt.dx, bodyAt.dy);

  // ------------------------------------------------------------------ sol

  /// En tydlig, tecknad sol (samma krans som ikonen) som vrider sig sakta,
  /// med varma strålar och en glöd som andas bakom.
  void _sun(Canvas canvas, Size size, double t) {
    final c = _skyBody(size);
    // Låg sol i skymningen: svagare sken och kortare strålar.
    final low = p.dark ? 0.45 : 1.0;
    final glowR = 120 * (1 + 0.08 * sin(2 * pi * t / 6));
    canvas.drawCircle(
      c,
      glowR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF0B0).withValues(alpha: 0.85 * low),
            const Color(0xFFFFD36E).withValues(alpha: 0.3 * low),
            const Color(0xFFFFD36E).withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: c, radius: glowR)),
    );
    // Strålar ut från solen åt alla håll, som långsamt böljar.
    final reach = size.height * (p.dark ? 0.45 : 0.75);
    final shader = RadialGradient(
      colors: [
        const Color(0xFFFFE9A6).withValues(alpha: 0.5 * low),
        const Color(0xFFFFE9A6).withValues(alpha: 0),
      ],
    ).createShader(Rect.fromCircle(center: c, radius: reach));
    for (var i = 0; i < 10; i++) {
      final a = i * 2 * pi / 10 + t * 0.05 + sin(2 * pi * t / (9 + i)) * 0.05;
      final half = (3.0 + (i % 3)) * pi / 180;
      final pulse = 0.5 + 0.5 * sin(2 * pi * t / (6 + i * 0.7) + i);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(c.dx + cos(a - half) * reach, c.dy + sin(a - half) * reach)
          ..lineTo(c.dx + cos(a + half) * reach, c.dy + sin(a + half) * reach)
          ..close(),
        Paint()
          ..shader = shader
          ..color = Colors.white.withValues(alpha: 0.35 + 0.65 * pulse),
      );
    }
    drawSun(canvas, c, 26, turn: t * 0.12);
  }

  // ---------------------------------------------------------------- natt

  /// Stjärnor som blinkar; de största glittrar med ett litet kors.
  /// [behind]: månens mitt. Stjärnor där syns inte: månens mörka del är
  /// nästan genomskinlig, och en stjärna lyste mitt i den (2026-11-07).
  void _stars(Canvas canvas, Size size, double t, int n, {Offset? behind}) {
    final r = Random(7);
    final dot = Paint();
    final sparkle = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1;
    for (var i = 0; i < n; i++) {
      final pos = Offset(
        r.nextDouble() * size.width,
        r.nextDouble() * size.height * 0.6,
      );
      final radius = 0.6 + r.nextDouble() * 1.4;
      final period = 2.5 + r.nextDouble() * 4;
      final phase = r.nextDouble();
      // Månens radie (26) plus stjärnans längsta strålar.
      if (behind != null && (pos - behind).distance < 34) continue;
      final twinkle = 0.5 + 0.5 * sin(2 * pi * (t / period + phase));
      final alpha = 0.15 + 0.85 * twinkle * twinkle;
      dot.color = Colors.white.withValues(alpha: alpha);
      canvas.drawCircle(pos, radius, dot);
      if (radius > 1.6 && twinkle > 0.7) {
        final arm = radius * 4 * (twinkle - 0.7) / 0.3;
        sparkle.color = Colors.white.withValues(alpha: alpha * 0.8);
        canvas.drawLine(pos - Offset(arm, 0), pos + Offset(arm, 0), sparkle);
        canvas.drawLine(pos - Offset(0, arm), pos + Offset(0, arm), sparkle);
      }
    }
  }

  /// Månen i dagens fas: lila med hav och kratrar, ett lila sken, och
  /// den mörka delen syns svagt.
  void _moon(Canvas canvas, Size size, double t) {
    final c = _skyBody(size);
    const r = 26.0;
    final lit = (1 - cos(2 * pi * moonPhase)) / 2;
    final halo = (55 + 45 * lit) * (1 + 0.05 * sin(2 * pi * t / 8));
    canvas.drawCircle(
      c,
      halo,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFD9CCFF).withValues(alpha: 0.08 + 0.22 * lit),
            const Color(0xFFD9CCFF).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: halo)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()..color = const Color(0xFFD9CCFF).withValues(alpha: 0.1),
    );
    paintMoonSurface(canvas, litMoon(c, r, moonPhase), c, r);
  }

  /// Ett stjärnfall var tjugofemte sekund: en ljus strimma som slocknar.
  void _shootingStar(Canvas canvas, Size size, double t) {
    final n = (t / 25).floor();
    final s = t - n * 25;
    if (s > 0.9) return;
    final r = Random(n);
    final start = Offset(
      size.width * (0.15 + r.nextDouble() * 0.4),
      30 + r.nextDouble() * 120,
    );
    const dir = Offset(0.88, 0.47);
    final head = start + dir * (s / 0.9 * 220);
    final fade = 1 - s / 0.9;
    canvas.drawLine(
      head - dir * 70,
      head,
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.9 * fade),
          ],
        ).createShader(Rect.fromPoints(head - dir * 70, head)),
    );
  }

  // ----------------------------------------------------------------- moln

  /// En tecknad molnform: kupoler på en rundad botten.
  Path _cloudShape(Offset c, double s) {
    var shape = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: c + Offset(0, 14 * s),
            width: 150 * s,
            height: 40 * s,
          ),
          Radius.circular(20 * s),
        ),
      );
    for (final (dx, dy, r) in [
      (-44.0, 6.0, 26.0),
      (-12.0, -10.0, 36.0),
      (26.0, -4.0, 30.0),
      (52.0, 8.0, 20.0),
    ]) {
      shape = Path.combine(
        PathOperation.union,
        shape,
        Path()..addOval(
          Rect.fromCircle(center: c + Offset(dx, dy) * s, radius: r * s),
        ),
      );
    }
    return shape;
  }

  /// Tydliga moln i två lager som glider åt sidan: de bakre mindre och
  /// långsammare, de främre större. Ljus överkant, mörkare undersida.
  void _clouds(
    Canvas canvas,
    Size size,
    double t,
    _Sky kind, {
    required bool dense,
    bool full = false,
  }) {
    final w = size.width;
    final (top, bottom, rim) = switch ((kind, p.dark)) {
      (_Sky.fair, false) => (
        Colors.white,
        const Color(0xFFDDE8F5),
        Colors.white,
      ),
      (_Sky.grey, false) => (
        const Color(0xFFF0F3F8),
        const Color(0xFFB9C4D6),
        Colors.white,
      ),
      // Mulet: grå moln som täcker himlen, ingen sol bakom.
      (_Sky.overcast, false) => (
        const Color(0xFFD3D8E0),
        const Color(0xFF959FAF),
        const Color(0xFFEEF1F5),
      ),
      (_Sky.storm, false) => (
        const Color(0xFF7C86A3),
        const Color(0xFF454D68),
        const Color(0xFFA9B2CC),
      ),
      (_Sky.fair, true) => (
        const Color(0xFF6E779C),
        const Color(0xFF474E72),
        const Color(0xFF9AA3C8),
      ),
      (_Sky.grey, true) => (
        const Color(0xFF5E6790),
        const Color(0xFF3B4166),
        const Color(0xFF8D96BE),
      ),
      (_Sky.overcast, true) => (
        const Color(0xFF4A5064),
        const Color(0xFF2C303F),
        const Color(0xFF737A90),
      ),
      (_Sky.storm, true) => (
        const Color(0xFF4B4F70),
        const Color(0xFF26293F),
        const Color(0xFF7A80A6),
      ),
    };
    final layers = [
      // Mulet: ett bakre lager stora, långsamma moln som fyller himlen.
      if (full)
        (
          3.5,
          0.85,
          1.5,
          [
            (0.0, 30.0),
            (0.3, 90.0),
            (0.55, 20.0),
            (0.8, 110.0),
            (0.15, 250.0),
            (0.6, 280.0),
            (0.9, 400.0),
          ],
        ),
      (
        6.0,
        0.8,
        0.75,
        dense
            ? [(0.05, 60.0), (0.4, 120.0), (0.7, 40.0), (0.9, 330.0)]
            : [(0.1, 70.0), (0.65, 150.0)],
      ),
      (
        11.0,
        1.0,
        1.15,
        dense
            ? [(0.25, 210.0), (0.65, 160.0), (0.95, 450.0)]
            : [(0.4, 240.0), (0.9, 470.0)],
      ),
    ];
    final dpr = ui.PlatformDispatcher.instance.views.first.devicePixelRatio;
    for (final (speed, alpha, scale, rows) in layers) {
      final sprite = _cloudSprite(top, bottom, rim, alpha, scale, dpr);
      final w2 = 200 * scale, h2 = 130 * scale;
      for (final (start, y) in rows) {
        final span = w + 220 * scale;
        final c = Offset(
          -110 * scale + _frac(start + t * speed / span) * span,
          y,
        );
        canvas.drawImageRect(
          sprite,
          Rect.fromLTWH(
            0,
            0,
            sprite.width.toDouble(),
            sprite.height.toDouble(),
          ),
          Rect.fromCenter(center: c, width: w2, height: h2),
          Paint()..filterQuality = FilterQuality.medium,
        );
      }
    }
  }

  /// Färdigritade moln (skugga, toning, ljus kant), ett per ton, storlek och
  /// täthet: ritas en gång och flyttas sedan bara. Att rita om formen och
  /// suddet i varje bild gjorde att det hackade när man scrollade.
  static final _cloudSprites = <String, ui.Image>{};

  ui.Image _cloudSprite(
    Color top,
    Color bottom,
    Color rim,
    double alpha,
    double scale,
    double dpr,
  ) {
    final key =
        '${top.toARGB32()}-${bottom.toARGB32()}-${rim.toARGB32()}-$alpha-$scale-$dpr-${p.dark}';
    return _cloudSprites.putIfAbsent(key, () {
      final w = 200 * scale, h = 130 * scale;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(dpr);
      final c = Offset(w / 2, h / 2);
      final shape = _cloudShape(c, scale);
      final box = Rect.fromCenter(
        center: c,
        width: 160 * scale,
        height: 90 * scale,
      );
      canvas.drawPath(
        shape.shift(Offset(0, 6 * scale)),
        Paint()
          ..color = (p.dark ? Colors.black : const Color(0xFF3B4A6B))
              .withValues(alpha: 0.12 * alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * scale),
      );
      canvas.drawPath(
        shape,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              top.withValues(alpha: alpha),
              bottom.withValues(alpha: alpha),
            ],
          ).createShader(box),
      );
      // Ljus kant upptill.
      canvas.save();
      canvas.clipPath(shape);
      canvas.drawPath(
        shape.shift(Offset(0, 4 * scale)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * scale
          ..color = rim.withValues(alpha: 0.55 * alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * scale),
      );
      canvas.restore();
      return recorder.endRecording().toImageSync(
        (w * dpr).ceil(),
        (h * dpr).ceil(),
      );
    });
  }

  // ------------------------------------------------------- regn och snö

  /// Fallande, lätt snedställda regnstreck.
  void _rain(Canvas canvas, Size size, double t, int n) {
    final r = Random(11);
    final paint = Paint()
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    final color = p.dark ? const Color(0xFFC3CEFF) : Colors.white;
    for (var i = 0; i < n; i++) {
      final x0 = r.nextDouble();
      final y0 = r.nextDouble();
      final speed = 0.8 + r.nextDouble() * 0.4; // skärmhöjder per sekund
      final len = 14 + r.nextDouble() * 14;
      paint.color = color.withValues(alpha: 0.25 + r.nextDouble() * 0.3);
      final y = _frac(y0 + speed * t) * (size.height + 60) - 30;
      final x = _frac(x0 + 0.06 * y / size.height) * size.width;
      canvas.drawLine(Offset(x, y), Offset(x - len * 0.25, y + len), paint);
    }
  }

  /// Snöflingor som dalar och vajar; de största är små stjärnor.
  void _snow(Canvas canvas, Size size, double t, int n) {
    final r = Random(5);
    final dot = Paint();
    final arm = Paint()
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    for (var i = 0; i < n; i++) {
      final x0 = r.nextDouble();
      final y0 = r.nextDouble();
      final speed = 0.05 + r.nextDouble() * 0.05;
      final radius = 2.2 + r.nextDouble() * 3.2;
      final phase = r.nextDouble();
      final alpha = 0.75 + r.nextDouble() * 0.25;
      final y = _frac(y0 + speed * t) * (size.height + 20) - 10;
      final c = Offset(x0 * size.width + sin(2 * pi * (t / 5 + phase)) * 12, y);
      if (radius > 4.2) {
        arm
          ..strokeWidth = 1.6
          ..color = Colors.white.withValues(alpha: alpha);
        final spin = t * 0.6 + phase * 6;
        for (var k = 0; k < 3; k++) {
          final a = spin + k * pi / 3;
          final d = Offset(cos(a), sin(a)) * radius * 1.3;
          canvas.drawLine(c - d, c + d, arm);
        }
      } else {
        dot.color = Colors.white.withValues(alpha: alpha);
        canvas.drawCircle(c, radius, dot);
      }
    }
  }

  // ---------------------------------------------------------------- åska

  /// Var tolfte sekund: ett gulvitt sken och en blixt i sicksack med en gren
  /// som slår ner på ett nytt ställe, och ett efterblink.
  void _lightning(Canvas canvas, Size size, double t) {
    const every = 12.0;
    final n = (t / every).floor();
    final s = t - n * every;
    final a = s < 0.12
        ? 1.0
        : s < 0.2
        ? 0.0
        : s < 0.36
        ? 0.7 * (1 - (s - 0.2) / 0.16)
        : 0.0;
    if (a <= 0) return;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFF3B8).withValues(alpha: 0.3 * a),
    );
    // Samma tecknade blixt som i åskikonen, i stort, på ett nytt ställe
    // varje gång.
    // Själva blixten är helt tydlig så länge den syns; bara skenet blinkar.
    final r = Random(n);
    // Åt höger, bort från temperaturen till vänster, och inte för stor.
    final height = size.height * 0.24;
    final k = height / 47;
    final top = Offset(
      size.width * (0.55 + r.nextDouble() * 0.25),
      size.height * (0.06 + r.nextDouble() * 0.1),
    );

    canvas.save();
    canvas.translate(top.dx, top.dy);
    canvas.scale(k);
    canvas.translate(-35, -50);
    final bolt = boltShape();
    canvas.drawPath(
      bolt,
      Paint()
        ..color = const Color(0xFFFFD54A).withValues(alpha: 0.7)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10 / k),
    );
    canvas.drawPath(
      bolt,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [const Color(0xFFFFF59A), const Color(0xFFFFB21E)],
        ).createShader(const Rect.fromLTRB(35, 50, 64, 97)),
    );
    canvas.drawPath(
      bolt,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 / k * 1.6
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF3D6A96).withValues(alpha: 0.85),
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------- dimma

  /// Dimstråk som blåser förbi i olika takt, med himmel emellan så att man
  /// ser dem röra sig.
  void _fog(Canvas canvas, Size size, double t) {
    final r = Random(3);
    for (var i = 0; i < 7; i++) {
      final y = size.height * (0.06 + i * 0.13) + r.nextDouble() * 24;
      final h = 26 + r.nextDouble() * 30;
      final speed = 18 + r.nextDouble() * 30; // px per sekund
      final width = size.width * (0.6 + r.nextDouble() * 0.6);
      final span = size.width + width;
      final x = -width + _frac(r.nextDouble() + t * speed / span) * span;
      // Ett mjukt, avlångt stråk: en radiell toning utdragen på bredden
      // (billigare än att sudda ut en form i varje bild).
      final alpha = (p.dark ? 0.12 : 0.45) + r.nextDouble() * 0.2;
      canvas.save();
      canvas.translate(x + width / 2, y + h / 2);
      canvas.scale(width / h, 1);
      canvas.drawCircle(
        Offset.zero,
        h / 2,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: alpha),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: h / 2)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Scene old) =>
      old.p != p ||
      old.look.cover != look.cover ||
      old.look.fall != look.fall ||
      old.look.thunder != look.thunder ||
      old.look.fog != look.fog ||
      old.look.night != look.night ||
      old.moonPhase != moonPhase ||
      old.season != season ||
      old.figures != figures ||
      old.layer != layer ||
      old.bodyAt != bodyAt;
}
