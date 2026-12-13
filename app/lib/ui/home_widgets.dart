import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/language.dart';
import '../data/app_info.dart';
import '../data/app_settings.dart';
import '../data/repository.dart';
import '../data/sun.dart';
import '../data/warnings.dart';
import 'icons.dart';
import 'look.dart';
import '../data/place_time.dart';

/// Hemskärmens widgetar (HomeWidgets.kt) ritas av Android, inte av
/// Flutter. Appen lämnar prognosen, platsen och varningarna dit varje gång
/// något ändrats, och väderikonerna som bilder en gång per version.
/// Kanalen "vader/widget":
///   iconsVersion → versionen ikonerna senast ritades för, eller null
///   icons        → {version, icons: {nyckel: png}}
///   update       → prognosen som json (se [updateHomeWidgets])
///   pin          → ber hemskärmen lägga ut widgeten [kind]
///   theme        → widgetarnas utseende ([WidgetTheme], namnet)
///   setTheme     → sparar det och ritar om widgetarna
///   opacity      → bakgrunden ([WidgetOpacity], namnet)
///   setOpacity   → sparar den och ritar om widgetarna
const _channel = MethodChannel('vader/widget');

/// Ikonens namn för widgetarna: molnighet, nederbörd, natt, åska och dimma
/// som siffror ("31000"); HomeWidgets.kt räknar fram samma namn.
String iconKey(Look l) =>
    '${l.cover.index}${l.fall.index}${l.night ? 1 : 0}'
    '${l.thunder ? 1 : 0}${l.fog ? 1 : 0}';

/// Alla ikoner widgetarna kan behöva (dimma bara när inget faller).
Iterable<Look> get _allLooks sync* {
  for (final night in [false, true]) {
    for (final cover in Cover.values) {
      yield Look(cover, Fall.none, night: night, fog: true);
      for (final fall in Fall.values) {
        for (final thunder in [false, true]) {
          yield Look(cover, fall, night: night, thunder: thunder);
        }
      }
    }
  }
}

Future<Uint8List> _png(Look look, int px) async {
  final recorder = ui.PictureRecorder();
  paintWeatherIcon(Canvas(recorder), Size.square(px.toDouble()), look);
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

var _iconsChecked = false;
String? _sent;

/// Platsens väggklocka som riktigt ögonblick, för widgetarna.
int _ms(DateTime t) => PlaceTime.instant(t).millisecondsSinceEpoch;
int? _msOrNull(DateTime? t) => t == null ? null : _ms(t);

/// Lämnar vädret för [place] till widgetarna: 48 timmar från timmen nu,
/// sex dygn med sol upp och ned, varningarna och inställningarna som
/// påverkar dem. Samma som förra gången skickas inte igen.
Future<void> updateHomeWidgets({
  required Forecast forecast,
  required String place,
  required DateTime now,
  required SunTimes Function(DateTime) sunFor,
  required List<Warning> warnings,
  double? correction,
  double? cloudNow,
}) async {
  final f = forecast;
  final settings = AppSettings.current;
  final start = DateTime(now.year, now.month, now.day, now.hour);
  final today = DateTime(now.year, now.month, now.day);
  final key = [
    f.fetched,
    place,
    start,
    correction?.toStringAsFixed(1),
    cloudNow?.round(),
    settings.wind,
    for (final w in warnings) '${w.id}${w.level}',
  ].join('|');
  if (key == _sent) return;
  _sent = key;
  try {
    if (!_iconsChecked) {
      _iconsChecked = true;
      final version = await appVersion();
      if (await _channel.invokeMethod<String>('iconsVersion') != version) {
        await _channel.invokeMethod('icons', {
          'version': version,
          'icons': {for (final l in _allLooks) iconKey(l): await _png(l, 144)},
        });
      }
    }
    final data = {
      'source': 'app',
      'place': place,
      // Falskt när appen bara visar sitt ord för platsen (Dagens väder
      // skriver då ingen ort i rubriken).
      'placeKnown': place != tr.homeYourPlace,
      'lat': f.lat,
      'lon': f.lon,
      'fetched': f.fetched.millisecondsSinceEpoch,
      // Platsens tidszon: widgetarna visar timmar och dagar i den.
      'zone': ?PlaceTime.zoneName,
      'wind': settings.wind.name,
      // Stationernas rättning gäller bara timmen den räknades för.
      'correction': ?correction,
      'correctionHour': _ms(start),
      'hours': [
        for (final h in [
          for (final h
              in f.hours.where((h) => !h.time.isBefore(start)).take(48))
            // Molnen just nu rättade med stationen, som i appen.
            h.time == start && cloudNow != null ? h.withCloud(cloudNow) : h,
        ])
          {
            't': _ms(h.time),
            'temp': h.temperature,
            ..._look(Look.hour(h, night: sunFor(h.time).isNight(h.time))),
            'mm': h.precipitation,
            'chance': h.rainChance,
            'wind': h.wind,
            'gust': h.gusts,
            'dir': h.windFrom,
            'snow': h.snowShare,
          },
      ],
      'days': [
        // Idag: regnet för den vakna tiden som är kvar (Day.rest).
        for (final d in [
          for (final d in f.days.where((d) => !d.date.isBefore(today)).take(6))
            d.date == today ? d.rest(now) : d,
        ])
          {
            'date': _ms(d.date),
            ..._look(Look.day(d, night: sunFor(d.date).polarNight)),
            'lo': d.low,
            'hi': d.high,
            'mm': d.precipitation,
            'chance': d.rainChance,
            'rise': _msOrNull(sunFor(d.date).rise),
            'set': _msOrNull(sunFor(d.date).set),
            'polar': sunFor(d.date).polarNight,
          },
      ],
      // Ihopslagna varningar som delar, var och en med sin tid (widgeten
      // visar bara de som gäller).
      'warnings': [
        for (final w in warnings)
          for (final part in w.parts.isEmpty ? [w] : w.parts)
            {
              'level': part.level.index + 1,
              'event': part.event,
              'start': _ms(part.start),
              'end': _msOrNull(part.end),
            },
      ],
    };
    await _channel.invokeMethod('update', jsonEncode(data));
  } on MissingPluginException {
    // Inte Android (testerna).
  } catch (_) {
    // Widgetarna får vänta till nästa gång.
    _sent = null;
  }
}

Map<String, String> _look(Look l) => {'icon': iconKey(l), 'text': l.text};

/// Ber hemskärmen lägga ut widgeten [kind] ("small", "strip", "medium",
/// "large"); falskt om hemskärmen inte kan det.
Future<bool> pinHomeWidget(String kind) async {
  try {
    return await _channel.invokeMethod<bool>('pin', {'kind': kind}) ?? false;
  } on MissingPluginException {
    return false;
  }
}

/// Widgetarnas utseende, valt för sig (samma val som appens tema): ljust på
/// dagen och mörkt på natten, alltid ljust eller alltid mörkt.
enum WidgetTheme { sky, light, dark }

Future<WidgetTheme> homeWidgetTheme() async {
  try {
    final name = await _channel.invokeMethod<String>('theme');
    return WidgetTheme.values.asNameMap()[name] ?? WidgetTheme.sky;
  } on MissingPluginException {
    return WidgetTheme.sky;
  }
}

Future<void> setHomeWidgetTheme(WidgetTheme theme) async {
  try {
    await _channel.invokeMethod('setTheme', {'theme': theme.name});
  } on MissingPluginException {
    // Inte Android.
  }
}

/// Widgetarnas bakgrund: tät, halvtät (glass, standard), genomskinlig eller ingen.
enum WidgetOpacity { solid, glass, clear, none }

Future<WidgetOpacity> homeWidgetOpacity() async {
  try {
    final name = await _channel.invokeMethod<String>('opacity');
    return WidgetOpacity.values.asNameMap()[name] ?? WidgetOpacity.glass;
  } on MissingPluginException {
    return WidgetOpacity.glass;
  }
}

Future<void> setHomeWidgetOpacity(WidgetOpacity opacity) async {
  try {
    await _channel.invokeMethod('setOpacity', {'opacity': opacity.name});
  } on MissingPluginException {
    // Inte Android.
  }
}
