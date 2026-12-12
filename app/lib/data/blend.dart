import 'dart:math';

import 'open_meteo.dart';
import 'place_time.dart';

/// Regler från backtestet (resultat/): temperatur, vind och moln = snitt av
/// modellerna, nederbörd = medianen. Regnrisk = andel modeller med regn:
/// ≥ 0,1 mm i timmen, ≥ 1 mm på dygnet (samma gräns som testets "regn
/// eller inte"). Spannet är 10:e–90:e percentilen över modellerna.
const rainHour = 0.1;
const rainDay = 1.0;

/// Den vakna delen av dygnet (06–20) som dagens regn räknas på: regn
/// medan man sover gör inte dagen blöt.
const wakeFrom = 6, wakeTo = 20;

bool isWaking(DateTime t) => t.hour >= wakeFrom && t.hour < wakeTo;

/// Andelen modeller med regn är ingen sannolikhet: när hälften av dem ger
/// regn regnar det bara var femte gång. Tabellerna (andel → hur ofta det
/// regnade) är anpassade mot SMHI:s mätningar i Eskilstuna, Göteborg och
/// Stockholm 2024-09..2026-10 (timmar: ledtid 0–2 dygn; dygn: 06–20 med
/// ≥ 1 mm), monotont och utan att se framåt. Prövade på året som inte
/// användes till anpassningen och på en månads insamlade prognoser.
const _hourChances = [
  (0.000, 0.003),
  (0.085, 0.020),
  (0.156, 0.043),
  (0.249, 0.081),
  (0.352, 0.114),
  (0.467, 0.186),
  (0.565, 0.248),
  (0.663, 0.314),
  (0.771, 0.413),
  (0.864, 0.513),
  (0.977, 0.774),
];
const _dayChances = [
  (0.000, 0.011),
  (0.088, 0.057),
  (0.151, 0.093),
  (0.265, 0.160),
  (0.356, 0.186),
  (0.461, 0.296),
  (0.573, 0.368),
  (0.666, 0.481),
  (0.759, 0.545),
  (0.870, 0.638),
  (0.989, 0.858),
];

/// Regnrisken för en timme när [share] av modellerna ger ≥ 0,1 mm.
double hourChance(double share) => _interpolate(_hourChances, share);

/// Regnrisken för ett dygn när [share] av modellerna ger ≥ 1 mm.
double dayChance(double share) => _interpolate(_dayChances, share);

/// Regnrisken i procent som den visas: i tiotal, för den är inte exaktare
/// än så. Skärmläsaren säger samma siffra (sa förut 86 där det stod 90 %).
int rainPercent(double chance) => (chance * 10).round() * 10;

/// Timmens regnrisk när hälften av modellerna ger regn: gränsen för en
/// "blöt" timme i sammanfattningen och widgetarna (HomeWidgets.kt).
const likelyRain = 0.2;

double _interpolate(List<(double, double)> table, double x) {
  if (x <= table.first.$1) return table.first.$2;
  for (var i = 1; i < table.length; i++) {
    final (x1, y1) = table[i];
    if (x <= x1) {
      final (x0, y0) = table[i - 1];
      return y0 + (y1 - y0) * (x - x0) / (x1 - x0);
    }
  }
  return table.last.$2;
}

class Hour {
  Hour({
    required this.time,
    required this.models,
    required this.temperature,
    required this.tempLow,
    required this.tempHigh,
    required this.precipitation,
    required this.rainChance,
    required this.wind,
    required this.gusts,
    required this.windFrom,
    required this.cloud,
    required this.snowShare,
    this.thunderShare = 0,
    this.fogShare = 0,
    this.humidity,
    this.dewPoint,
  });

  /// Lokal tid för timmens början.
  final DateTime time;
  final int models;
  final double temperature, tempLow, tempHigh;
  final double precipitation, rainChance;
  final double wind, gusts;
  final double? windFrom;
  final double cloud;

  /// Andel av modellerna med nederbörd som ger snö (0…1).
  final double snowShare;

  /// Andel av modellerna som ger åska respektive dimma (WMO-koden).
  final double thunderShare, fogShare;

  /// Relativ luftfuktighet (%) och daggpunkt (°C), medel av modellerna som
  /// har dem; null i prognoser sparade innan de hämtades.
  final double? humidity, dewPoint;

  /// Samma timme med en annan temperatur (rättad med stationerna).
  Hour withTemperature(double t) => _copy(temperature: t);

  /// Samma timme med andra moln (rättade med en station).
  Hour withCloud(double c) => _copy(cloud: c);

  /// Samma timme med nederbörden från regnradarn.
  Hour withRain(double mm, double chance, {double? snowShare}) =>
      _copy(precipitation: mm, rainChance: chance, snowShare: snowShare);

  Hour _copy({
    double? temperature,
    double? precipitation,
    double? rainChance,
    double? cloud,
    double? snowShare,
  }) => Hour(
    time: time,
    models: models,
    temperature: temperature ?? this.temperature,
    tempLow: tempLow,
    tempHigh: tempHigh,
    precipitation: precipitation ?? this.precipitation,
    rainChance: rainChance ?? this.rainChance,
    wind: wind,
    gusts: gusts,
    windFrom: windFrom,
    cloud: cloud ?? this.cloud,
    snowShare: snowShare ?? this.snowShare,
    thunderShare: thunderShare,
    fogShare: fogShare,
    humidity: humidity,
    dewPoint: dewPoint,
  );
}

class Day {
  Day({
    required this.date,
    required this.models,
    required this.high,
    required this.highLow,
    required this.highHigh,
    required this.low,
    required this.precipitation,
    required this.rainChance,
    required this.wind,
    required this.gusts,
    required this.cloud,
    required this.snowShare,
    this.thunderShare = 0,
    required this.hours,
    this.modelRain = const [],
  });

  final DateTime date;
  final int models;
  final double high, highLow, highHigh, low;

  /// Regnet under den vakna delen (06–20): medianen av modellernas summor
  /// och andelen modeller med minst [rainDay].
  final double precipitation, rainChance;
  final double wind, gusts;

  /// Molnighet och snöandel dagtid (06–18), och största åskandelen under
  /// dygnet.
  final double cloud, snowShare, thunderShare;
  final List<Hour> hours;

  /// Varje modells nederbörd (mm) timme för timme under den vakna delen,
  /// så att dagens regn kan räknas om för timmarna som är kvar.
  final List<List<(DateTime, double)>> modelRain;

  /// (mm, chans) för modellernas timmar från och med [start].
  static (double, double) rainFrom(
    List<List<(DateTime, double)>> perModel,
    DateTime start,
  ) {
    if (perModel.isEmpty) return (0, 0);
    // Inga timmar kvar (efter 20): inget kan regna, inte ens tabellens
    // grundrisk.
    if (!perModel.any((hs) => hs.any((h) => !h.$1.isBefore(start)))) {
      return (0, 0);
    }
    // Avrundad till 0,01 mm, så att gränsen 1 mm inte hänger på hur
    // decimaltalen råkar summeras (Python och Dart summerar olika exakt).
    final sums = [
      for (final hs in perModel)
        (hs.where((h) => !h.$1.isBefore(start)).fold(0.0, (a, h) => a + h.$2) *
                    100)
                .roundToDouble() /
            100,
    ];
    return (
      median(sums),
      dayChance(sums.where((s) => s >= rainDay).length / sums.length),
    );
  }

  /// Idag: regnet bara för den vakna tiden som är kvar (från timmen som
  /// pågår). Nattens regn som redan fallit gör inte resten av dagen blöt.
  Day rest(DateTime now) {
    if (modelRain.isEmpty) return this;
    final (mm, chance) = rainFrom(
      modelRain,
      DateTime(now.year, now.month, now.day, now.hour),
    );
    return _copy(precipitation: mm, rainChance: chance);
  }

  /// Samma dygn med andra timmar (radarns regn i dagens timrad).
  Day withHours(List<Hour> hs) => _copy(hours: hs);

  Day _copy({double? precipitation, double? rainChance, List<Hour>? hours}) =>
      Day(
        date: date,
        models: models,
        high: high,
        highLow: highLow,
        highHigh: highHigh,
        low: low,
        precipitation: precipitation ?? this.precipitation,
        rainChance: rainChance ?? this.rainChance,
        wind: wind,
        gusts: gusts,
        cloud: cloud,
        snowShare: snowShare,
        thunderShare: thunderShare,
        hours: hours ?? this.hours,
        modelRain: modelRain,
      );
}

double mean(Iterable<double> xs) => xs.reduce((a, b) => a + b) / xs.length;

/// Percentil med linjär interpolation, p i 0…1.
double percentile(List<double> xs, double p) {
  final s = [...xs]..sort();
  final pos = (s.length - 1) * p;
  final lo = pos.floor(), hi = pos.ceil();
  return s[lo] + (s[hi] - s[lo]) * (pos - lo);
}

double median(List<double> xs) => percentile(xs, 0.5);

/// Vindriktning som vektormedel (medel av 350° och 10° är 0°, inte 180°).
double? meanDirection(List<double> degrees) {
  if (degrees.isEmpty) return null;
  final x = mean(degrees.map((d) => cos(d * pi / 180)));
  final y = mean(degrees.map((d) => sin(d * pi / 180)));
  if (x.abs() < 1e-9 && y.abs() < 1e-9) return null;
  return (atan2(y, x) * 180 / pi + 360) % 360;
}

/// Värdena för timme i, per modell som har alla variabler den timmen.
Map<String, Map<String, double>> _valuesAt(ModelForecast f, int i) {
  final out = <String, Map<String, double>>{};
  for (final model in models) {
    final row = <String, double>{};
    for (final variable in variables) {
      final v = f.series[variable]?[model]?[i];
      if (v == null) break;
      row[variable] = v;
    }
    if (row.length == variables.length) out[model] = row;
  }
  return out;
}

List<Hour> blendHours(ModelForecast f) {
  final hours = <Hour>[];
  for (var i = 0; i < f.times.length; i++) {
    final rows = _valuesAt(f, i).values.toList();
    if (rows.length < 2) continue;
    List<double> v(String name) => [for (final r in rows) r[name]!];
    final temps = v('temperature_2m');
    final precip = v('precipitation');
    final raining = rows.where((r) => r['precipitation']! >= rainHour);
    final snowShare = raining.isEmpty
        ? 0.0
        : raining.where((r) => r['snowfall']! > 0).length / raining.length;
    final p = median(precip);
    // Dimman gäller timmens start, åskan timmen (som regnet).
    final codes = [for (final m in models) ?f.series['weather_code']?[m]?[i]];
    final hourCodes = [
      for (final m in models) ?f.series[weatherCodeHour]?[m]?[i],
    ];
    double share(List<double> xs, bool Function(double) test) =>
        xs.isEmpty ? 0 : xs.where(test).length / xs.length;
    double? optionalMean(String variable) {
      final xs = [for (final m in models) ?f.series[variable]?[m]?[i]];
      return xs.isEmpty ? null : mean(xs);
    }

    hours.add(
      Hour(
        time: PlaceTime.of(f.times[i]),
        models: rows.length,
        temperature: mean(temps),
        tempLow: percentile(temps, 0.1),
        tempHigh: percentile(temps, 0.9),
        precipitation: p,
        rainChance: hourChance(raining.length / rows.length),
        wind: mean(v('wind_speed_10m')),
        gusts: mean(v('wind_gusts_10m')),
        windFrom: meanDirection(v('wind_direction_10m')),
        // Medianen: modellerna är ofta oense om mulet eller halvklart, och ett
        // medel av 100 % och 50 % blir "mest moln" fast de flesta säger mulet.
        cloud: median(v('cloud_cover')),
        snowShare: snowShare,
        thunderShare: share(hourCodes, (c) => c >= 95),
        fogShare: share(codes, (c) => c == 45 || c == 48),
        humidity: optionalMean('relative_humidity_2m'),
        dewPoint: optionalMean('dew_point_2m'),
      ),
    );
  }
  return hours;
}

/// Dygn i platsens tid. Varje modells dygnsvärden räknas för sig (högsta,
/// lägsta, summa) och vägs sedan ihop; bara modeller med alla dygnets
/// timmar är med.
List<Day> blendDays(ModelForecast f, List<Hour> hours) {
  final byDate = <DateTime, List<int>>{};
  for (var i = 0; i < f.times.length; i++) {
    final t = PlaceTime.of(f.times[i]);
    byDate.putIfAbsent(DateTime(t.year, t.month, t.day), () => []).add(i);
  }
  final days = <Day>[];
  for (final MapEntry(key: date, value: idx) in byDate.entries) {
    if (idx.length < 23) continue; // första/sista dygnet ofullständigt
    final perModel = <String, List<Map<String, double>>>{};
    for (final i in idx) {
      _valuesAt(
        f,
        i,
      ).forEach((m, row) => perModel.putIfAbsent(m, () => []).add(row));
    }
    final complete = perModel.values
        .where((rows) => rows.length == idx.length)
        .toList();
    if (complete.length < 2) continue;
    List<double> each(double Function(List<Map<String, double>>) fn) => [
      for (final rows in complete) fn(rows),
    ];
    double maxOf(List<Map<String, double>> rows, String k) =>
        rows.map((r) => r[k]!).reduce(max);
    double minOf(List<Map<String, double>> rows, String k) =>
        rows.map((r) => r[k]!).reduce(min);
    final highs = each((rows) => maxOf(rows, 'temperature_2m'));
    final times = [for (final i in idx) PlaceTime.of(f.times[i])];
    final modelRain = [
      for (final rows in complete)
        [
          for (final (k, t) in times.indexed)
            if (isWaking(t)) (t, rows[k]['precipitation']!),
        ],
    ];
    final (rainMm, rainChance) = Day.rainFrom(modelRain, date);
    final dayHours = [
      for (final h in hours)
        if (h.time.year == date.year &&
            h.time.month == date.month &&
            h.time.day == date.day)
          h,
    ];
    final daytime = dayHours
        .where((h) => h.time.hour >= 6 && h.time.hour < 18)
        .toList();
    final wet = daytime.where((h) => h.precipitation >= rainHour).toList();
    days.add(
      Day(
        date: date,
        models: complete.length,
        high: mean(highs),
        highLow: percentile(highs, 0.1),
        highHigh: percentile(highs, 0.9),
        low: mean(each((rows) => minOf(rows, 'temperature_2m'))),
        precipitation: rainMm,
        rainChance: rainChance,
        wind: mean(each((rows) => maxOf(rows, 'wind_speed_10m'))),
        gusts: mean(each((rows) => maxOf(rows, 'wind_gusts_10m'))),
        cloud: daytime.isEmpty ? 0 : mean(daytime.map((h) => h.cloud)),
        snowShare: wet.isEmpty ? 0 : mean(wet.map((h) => h.snowShare)),
        thunderShare: dayHours.isEmpty
            ? 0
            : dayHours.map((h) => h.thunderShare).reduce(max),
        hours: dayHours,
        modelRain: modelRain,
      ),
    );
  }
  return days;
}

/// Hur varmt det känns: vindavkylning (den svenska "effektiva temperaturen",
/// samma formel som SMHI) när det är högst 10° och blåser, värmeindex när
/// det är minst 27° och fuktigt, annars temperaturen som den är.
double feelsLike(double temp, double windMs, double? humidity) {
  final kmh = windMs * 3.6;
  if (temp <= 10 && kmh >= 4.8) {
    final v = pow(kmh, 0.16);
    return min(temp, 13.12 + 0.6215 * temp - 11.37 * v + 0.3965 * temp * v);
  }
  if (temp >= 27 && humidity != null && humidity >= 40) {
    // Rothfusz regression (NOAA), i Fahrenheit.
    final t = temp * 9 / 5 + 32, r = humidity;
    final hi =
        -42.379 +
        2.04901523 * t +
        10.14333127 * r -
        0.22475541 * t * r -
        0.00683783 * t * t -
        0.05481717 * r * r +
        0.00122874 * t * t * r +
        0.00085282 * t * r * r -
        0.00000199 * t * t * r * r;
    return max(temp, (hi - 32) * 5 / 9);
  }
  return temp;
}
