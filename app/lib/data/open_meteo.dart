import 'dart:convert';

import 'package:http/http.dart' as http;

import 'language.dart';

/// Modellerna som vägs ihop: samma 13 som i backtestet (scripts/).
const models = [
  'ecmwf_ifs025',
  'ecmwf_aifs025_single',
  'icon_global',
  'icon_eu',
  'gfs_global',
  'meteofrance_arpege_europe',
  'ukmo_global_deterministic_10km',
  'metno_nordic',
  'dmi_harmonie_arome_europe',
  'knmi_harmonie_arome_europe',
  'gem_global',
  'jma_gsm',
  'cma_grapes_global',
];

const variables = [
  'temperature_2m',
  'precipitation',
  'snowfall',
  'wind_speed_10m',
  'wind_gusts_10m',
  'wind_direction_10m',
  'cloud_cover',
];

/// Hämtas också men krävs inte för att en modell ska räknas: WMO-koden ger
/// åska (95–99) och dimma (45, 48); fukten och daggpunkten saknas i äldre
/// sparade prognoser. Tio variabler totalt: fler räknas som flera anrop i
/// Open-Meteos kvot.
const optionalVariables = [
  'weather_code',
  'relative_humidity_2m',
  'dew_point_2m',
];

const forecastDays = 10;

/// Open-Meteos summor och maxvärden gäller timmen FÖRE tiden ("preceding
/// hour sum/max"), ögonblicksvärdena (temperatur, moln, vind, fukt) tiden
/// själv. Appens timmar märks med sin start (14 = 14–15), så de här flyttas
/// ett steg: timmen 14 får värdet Open-Meteo märker 15. Utan det kom regnet
/// i timraden en timme för sent.
const precedingHour = {'precipitation', 'snowfall', 'wind_gusts_10m'};

/// weather_code gäller "nu" för moln och dimma men timmen före för
/// nederbörden (och åskan): den flyttade serien sparas under det här namnet.
const weatherCodeHour = 'weather_code_hour';

/// Värdet märkt med nästa hela timme; den sista timmen behåller sitt eget
/// (tio dygn fram, annars faller sista dygnet bort).
List<double?> startOfHour(List<double?> xs) =>
    xs.isEmpty ? xs : [...xs.skip(1), xs.last];

/// Alla modellers timserier för en punkt. [times] är i UTC.
class ModelForecast {
  ModelForecast(this.times, this.series);

  final List<DateTime> times;

  /// series[variabel][modell] = värde per timme (null där modellen inte når).
  final Map<String, Map<String, List<double?>>> series;

  /// Läser Open-Meteos svar med `models=` (nycklar `variabel_modell`).
  factory ModelForecast.fromJson(Map<String, dynamic> json) {
    final hourly = json['hourly'] as Map<String, dynamic>;
    final times = [
      for (final t in hourly['time'] as List)
        t is int
            ? DateTime.fromMillisecondsSinceEpoch(t * 1000, isUtc: true)
            // Gammal cache: UTC-text.
            : DateTime.parse('${t}Z'),
    ];
    final series = <String, Map<String, List<double?>>>{};
    for (final variable in [...variables, ...optionalVariables]) {
      final perModel = <String, List<double?>>{};
      for (final model in models) {
        final values = hourly['${variable}_$model'] as List?;
        if (values == null) continue;
        final xs = [for (final v in values) (v as num?)?.toDouble()];
        perModel[model] = precedingHour.contains(variable)
            ? startOfHour(xs)
            : xs;
      }
      series[variable] = perModel;
    }
    series[weatherCodeHour] = {
      for (final MapEntry(key: m, value: xs)
          in (series['weather_code'] ?? const {}).entries)
        m: startOfHour(xs),
    };
    return ModelForecast(times, series);
  }
}

/// Avrundar till två decimaler (ungefär 1 km), så att ingen exakt position
/// skickas.
double coarse(double degrees) => (degrees * 100).roundToDouble() / 100;

Uri forecastUri(double lat, double lon) =>
    Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': coarse(lat).toString(),
      'longitude': coarse(lon).toString(),
      'hourly': [...variables, ...optionalVariables].join(','),
      'models': models.join(','),
      'forecast_days': '$forecastDays',
      // Svensk midnatt är 22 eller 23 UTC dagen innan: utan gårdagen blir
      // dagens dygn ofullständigt. Tre dygn bakåt för svampvädret (regnet
      // de senaste dagarna); 13 dygn totalt håller sig under Open-Meteos
      // två veckor per anrop.
      'past_days': '3',
      // Platsens tidszon (svaret säger vilken), tiderna som ögonblick.
      'timezone': 'auto',
      'timeformat': 'unixtime',
      'wind_speed_unit': 'ms',
    });

/// Hämtar och returnerar råsvaret (det som cachas) som text.
Future<String> fetchForecast(double lat, double lon) async {
  final response = await http
      .get(forecastUri(lat, lon))
      .timeout(const Duration(seconds: 20));
  if (response.statusCode != 200) {
    throw Exception(tr.errForecastStatus(response.statusCode));
  }
  final body = utf8.decode(response.bodyBytes);
  // Open-Meteo kan svara 200 med ett felmeddelande som text.
  final json = jsonDecode(body);
  if (json is! Map<String, dynamic> || json['hourly'] == null) {
    throw Exception(tr.errForecastBad);
  }
  return body;
}
