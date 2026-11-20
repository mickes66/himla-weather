import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../art/art.dart';
import '../art/base.dart';

import '../data/moon.dart';
import 'look.dart';
import '../data/place_time.dart';

export '../art/base.dart' show SkyLayer;

/// Bakgrunden: himlens gradient efter väder och soltid, och vädret självt i
/// lugn rörelse: varma solstrålar som böljar, moln i två lager som glider åt
/// sidan, regn, snö, gulvita blixtar vid åska, månen och blinkande stjärnor
/// (och ibland ett stjärnfall) en klar natt, dimstråk. Klockan går fritt i
/// sekunder, så allt kan röra sig i sin egen takt utan skarvar. Stilla när
/// [animate] är av (bilder) eller telefonen ber om mindre rörelse; Flutter
/// pausar den när appen inte syns. Med [surface] övergår himlen i en jämn
/// färgton längre ner (B).
/// Själva himlen ritas av grafiken i lib/art (skyPainter).
class SkyBackground extends StatefulWidget {
  const SkyBackground({
    super.key,
    required this.palette,
    required this.look,
    this.surface,
    this.decor = true,
    this.animate = true,
    this.stillAt = 13.7,
    this.moonPhase,
    this.season,
    this.layer = SkyLayer.all,
    this.bodyAt,
    this.figures = true,
  });

  final Palette palette;
  final Look look;
  final Color? surface;
  final bool decor, animate;

  /// Tidpunkten (sekunder) som visas när himlen står still; bilderna
  /// använder den för att rita animationen bild för bild.
  final double stillAt;

  /// Månens fas (moon.dart); utan värde räknas dagens.
  final double? moonPhase;

  /// Årstiden (moon.dart); utan värde räknas dagens.
  final Season? season;

  final SkyLayer layer;

  /// Var solen eller månen står: dx som andel av bredden, dy i punkter
  /// uppifrån. Utan värde mellan ortnamnet och menyknappen.
  final Offset? bodyAt;

  /// Årstidens figurer och mark (löv, fåglar, blomblad, snödrivor, äng).
  final bool figures;

  @override
  State<SkyBackground> createState() => _SkyBackgroundState();
}

class _SkyBackgroundState extends State<SkyBackground>
    with SingleTickerProviderStateMixin {
  late final _time = ValueNotifier<double>(widget.stillAt);
  late final Ticker _ticker = createTicker((elapsed) {
    _time.value = widget.stillAt + elapsed.inMicroseconds / 1e6;
  });

  /// Klockan går bara när det finns något som rör sig; körs både när
  /// himlen skapas och när den ändras (inställningen Rörlig himmel kan slås
  /// av och på medan himlen visas).
  void _syncClock() {
    final still =
        !widget.animate ||
        !widget.decor ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (still) {
      if (_ticker.isActive) _ticker.stop();
      _time.value = widget.stillAt;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncClock();
  }

  @override
  void didUpdateWidget(SkyBackground old) {
    super.didUpdateWidget(old);
    _syncClock();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  /// Var lagret ligger på skärmen (framför-lagret ligger inne i en ruta men
  /// ritar figurerna där de är på himlen, så att de möts exakt).
  Offset _origin() {
    final box = context.findRenderObject() as RenderBox?;
    return box != null && box.attached && box.hasSize
        ? box.localToGlobal(Offset.zero)
        : Offset.zero;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final surface = widget.surface;
    final scene = RepaintBoundary(
      child: CustomPaint(
        painter: skyPainter(
          p,
          widget.look,
          _time,
          widget.moonPhase ?? moonPhase(PlaceTime.now()),
          widget.season ?? seasonOf(PlaceTime.now()),
          widget.layer,
          widget.bodyAt ?? const Offset(0.64, 66),
          origin: widget.layer == SkyLayer.front ? _origin : null,
          screen: MediaQuery.sizeOf(context),
          figures: widget.figures,
        ),
      ),
    );
    if (widget.layer == SkyLayer.front) return IgnorePointer(child: scene);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.skyTop, p.skyBottom, ?surface],
          stops: surface != null ? const [0.0, 0.3, 0.5] : const [0.0, 0.55],
        ),
      ),
      child: widget.decor ? scene : null,
    );
  }
}
