import 'dart:convert';
import 'dart:math' show min;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'aurora.dart';
import 'blend.dart';
import 'country.dart';
import 'sun.dart';
import 'place_time.dart';
import 'language.dart';

/// Vardagstipsens slag; var och ett kan stängas av i inställningarna.
enum TipKind { car, garden, aurora, mushroom }

/// Ett vardagstips: [id] används för "visa inte igen", som gäller till och
/// med [quietUntil].
class Tip {
  const Tip(this.id, this.kind, this.text, this.quietUntil);

  final String id;
  final TipKind kind;
  final String text;
  final DateTime quietUntil;
}

String _deg(double c) {
  final r = c.round();
  return r < 0 ? '−${-r}°' : '$r°';
}

/// När något händer, sett från [now]: "inatt", "ikväll", "imorgon bitti",
/// "fredag morgon", "fredag kväll" eller bara "fredag" dagtid. Morgon är
/// före kl. 10 och kväll från kl. 18, så att det stämmer med dagens rad i
/// dagslistan (dygnets lägsta brukar komma på morgonen).
String _when(DateTime t, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final diff = DateTime(t.year, t.month, t.day).difference(today).inDays;
  final part = t.hour < 10
      ? 'morning'
      : t.hour >= 18
      ? 'evening'
      : 'day';
  final day = weekdayIn(t);
  final when = switch ((diff, part)) {
    (<= 0, 'morning') => 'tonight',
    (<= 0, 'evening') => 'thisEvening',
    (<= 0, _) => 'today',
    (1, 'morning') => 'tomorrowMorning',
    (1, 'evening') => 'tomorrowEvening',
    (1, _) => 'tomorrow',
    (_, 'morning') => 'morning',
    (_, 'evening') => 'evening',
    _ => 'other',
  };
  return tr.tipWhen(when, day);
}

bool _between(DateTime d, int m1, int d1, int m2, int d2) {
  final x = d.month * 100 + d.day;
  return x >= m1 * 100 + d1 && x <= m2 * 100 + d2;
}

/// Tipsen som gäller nu, utifrån prognosens timmar ([hours], även några
/// dygn bakåt), dygnen i dagslistan ([days]), datum, breddgrad ([lat]),
/// norrskensprognosen och däckreglerna där man är ([tyres]; null: ett annat
/// land, däcktipset utan regler och bara på norra halvklotet).
List<Tip> dailyTips({
  required List<Hour> hours,
  List<Day> days = const [],
  required DateTime now,
  required double lat,
  required SunTimes Function(DateTime) sunFor,
  required Set<TipKind> enabled,
  AuroraForecast? aurora,
  TyreRegion? tyres,
}) {
  final tips = <Tip>[];
  final today = DateTime(now.year, now.month, now.day);
  final endOfDay = today.add(const Duration(days: 1));
  final ahead = hours.where((h) => !h.time.isBefore(now)).toList();
  final next5 = ahead.where(
    (h) => h.time.isBefore(now.add(const Duration(days: 5))),
  );
  bool night(Hour h) => h.time.hour >= 18 || h.time.hour < 9;
  // Säsongen för ett avfärdat däcktips: till nästa 1 augusti.
  final nextAugust = DateTime(now.month >= 8 ? now.year + 1 : now.year, 8, 1);

  if (enabled.contains(TipKind.car) && (tyres != null || lat > 0)) {
    // Vintertipset från oktober (i norra Norge, där dubbdäcken får sitta på
    // från 16 oktober, redan från mitten av september); sommartipset när
    // dubbdäcken snart ska av (Finland 31 mars, norra Norge 30 april).
    final (winterFrom, springFrom, springTo) = switch (tyres) {
      TyreRegion.noNorth => ((9, 15), (4, 15), (5, 31)),
      TyreRegion.fi => ((10, 1), (3, 15), (5, 15)),
      _ => ((10, 1), (4, 1), (5, 15)),
    };
    if (_between(now, winterFrom.$1, winterFrom.$2, 12, 31)) {
      final frost = next5.where(
        (h) =>
            (night(h) && h.temperature <= 0) ||
            (h.precipitation >= rainHour && h.snowShare >= 0.5),
      );
      if (frost.isNotEmpty) {
        final first = frost.first;
        final snow = first.snowShare >= 0.5 && first.precipitation >= rainHour;
        // Samma siffra som dagens rad i dagslistan: visar den 0° är det bara
        // risk för minusgrader. Utan dygnet räcker timmarna den natten.
        final date = DateTime(
          first.time.year,
          first.time.month,
          first.time.day,
        );
        final row = days.where((d) => d.date == date).firstOrNull;
        final low =
            row?.low ??
            frost
                .where((h) => h.time.difference(first.time).inHours < 15)
                .map((h) => h.temperature)
                .reduce(min);
        final what = snow
            ? 'snow'
            : low.round() < 0
            ? 'frost'
            : 'risk';
        tips.add(
          Tip(
            'däck-vinter-${now.year}',
            TipKind.car,
            [
              tr.tipWinterTyres(what, _when(first.time, now)),
              if (tyres != null) tr.tipTyreRulesWinter(tyres.name),
            ].join(' '),
            nextAugust,
          ),
        );
      }
    } else if (_between(
      now,
      springFrom.$1,
      springFrom.$2,
      springTo.$1,
      springTo.$2,
    )) {
      final nights = next5.where(night).toList();
      if (nights.isNotEmpty && nights.every((h) => h.temperature > 0)) {
        tips.add(
          Tip(
            'däck-sommar-${now.year}',
            TipKind.car,
            [
              tr.tipSummerTyres,
              if (tyres != null) tr.tipTyreRulesSummer(tyres.name),
            ].join(' '),
            nextAugust,
          ),
        );
      }
    }
  }

  if (enabled.contains(TipKind.garden)) {
    final day = ahead.where(
      (h) => h.time.isBefore(endOfDay) && h.time.hour >= 8 && h.time.hour < 18,
    );
    final dry = day.isNotEmpty && day.every((h) => h.precipitation < rainHour);
    final cold = day.isEmpty
        ? true
        : day.map((h) => h.temperature).reduce((a, b) => a < b ? a : b) <= -5;
    final spring = _between(now, 2, 15, 4, 30);
    final summer = _between(now, 7, 1, 9, 30);
    if (dry && !cold && (spring || summer)) {
      tips.add(
        Tip(
          'beskärning-${spring ? 'vår' : 'jas'}-${now.year}',
          TipKind.garden,
          spring ? tr.tipPruneSpring : tr.tipPruneSummer,
          spring ? DateTime(now.year, 5, 1) : DateTime(now.year, 10, 1),
        ),
      );
    }
    if (_between(now, 4, 20, 6, 15) || _between(now, 8, 25, 10, 15)) {
      final tonight = ahead.where(
        (h) =>
            h.time.isBefore(today.add(const Duration(days: 1, hours: 9))) &&
            night(h),
      );
      if (tonight.isNotEmpty) {
        final low = tonight
            .map((h) => h.temperature)
            .reduce((a, b) => a < b ? a : b);
        if (low <= 1) {
          tips.add(
            Tip(
              'frost-plantor-${today.toIso8601String()}',
              TipKind.garden,
              tr.tipFrostPlants(_deg(low)),
              today,
            ),
          );
        }
      }
    }
  }

  if (enabled.contains(TipKind.aurora) && aurora != null && lat >= 55) {
    final need = kpNeeded(lat);
    // De mörka, klara timmarna det närmaste halva dygnet.
    final dark = ahead
        .where((h) => h.time.isBefore(now.add(const Duration(hours: 12))))
        .where((h) => sunFor(h.time).isNight(h.time) && h.cloud < 40);
    double best = 0;
    for (final h in dark) {
      final kp = aurora.maxBetween(
        PlaceTime.instant(h.time),
        PlaceTime.instant(h.time).add(const Duration(hours: 1)),
      );
      if (kp > best) best = kp;
    }
    if (best >= need) {
      tips.add(
        Tip(
          'norrsken-${today.toIso8601String()}',
          TipKind.aurora,
          tr.tipAurora(best.round()),
          today,
        ),
      );
    }
  }

  if (enabled.contains(TipKind.mushroom) && _between(now, 8, 1, 10, 31)) {
    final past = hours.where(
      (h) =>
          h.time.isBefore(now) &&
          !h.time.isBefore(now.subtract(const Duration(days: 3))),
    );
    final rain = past.fold(0.0, (a, h) => a + h.precipitation);
    final next3 = ahead
        .where((h) => h.time.isBefore(now.add(const Duration(days: 3))))
        .toList();
    final mild =
        next3.isNotEmpty &&
        (() {
          final mean =
              next3.fold(0.0, (a, h) => a + h.temperature) / next3.length;
          return mean >= 8 && mean <= 20;
        })();
    if (rain >= 10 && mild) {
      tips.add(
        Tip(
          'svamp-${today.toIso8601String()}',
          TipKind.mushroom,
          tr.tipMushrooms(rain.round()),
          today.add(const Duration(days: 2)),
        ),
      );
    }
  }
  return tips;
}

/// "Visa inte igen": tips-id → till och med vilket datum.
class TipDismissals {
  static final notifier = ValueNotifier<Map<String, DateTime>>(const {});
  static const _key = 'tips.avfärdade';

  static Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return;
      final now = DateTime.now();
      notifier.value = {
        for (final MapEntry(:key, :value)
            in (jsonDecode(raw) as Map<String, dynamic>).entries)
          if (!DateTime.parse(value as String)
              .isBefore(DateTime(now.year, now.month, now.day)))
            key: DateTime.parse(value),
      };
    } catch (_) {}
  }

  static bool hidden(Tip tip, DateTime now) {
    final until = notifier.value[tip.id];
    return until != null &&
        !until.isBefore(DateTime(now.year, now.month, now.day));
  }

  static Future<void> dismiss(Tip tip) async {
    notifier.value = {...notifier.value, tip.id: tip.quietUntil};
    await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode({
        for (final e in notifier.value.entries)
          e.key: e.value.toIso8601String(),
      }),
    );
  }
}
