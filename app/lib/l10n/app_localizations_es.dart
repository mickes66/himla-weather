// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get menuPlaces => 'Lugares';

  @override
  String get menuPlacesHint =>
      'Busca un lugar o guarda casa, trabajo y casa de campo';

  @override
  String get menuSettings => 'Ajustes';

  @override
  String get menuSettingsHint => 'Ubicación, tema, consejos y unidades';

  @override
  String get menuNotificationsHint => 'Lluvia, avisos y el tiempo de hoy';

  @override
  String get notifyFollowOff =>
      'Las notificaciones son para el lugar donde abriste la app por última vez. Si quieres que te sigan, activa Seguirte en segundo plano en Ajustes.';

  @override
  String get notifyFollowOn =>
      'Las notificaciones te siguen (Seguirte en segundo plano en Ajustes).';

  @override
  String get menuWidgets => 'Widgets';

  @override
  String get menuWidgetsHint => 'El tiempo en tu pantalla de inicio';

  @override
  String get menuFeedback => 'Comentarios';

  @override
  String get menuFeedbackHint => 'Dinos qué te parece la app, errores o ideas';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageHint => 'El idioma de la app';

  @override
  String get settingsLanguageSystem => 'Igual que el teléfono';

  @override
  String get settingsLanguageTrial =>
      'Esta traducción está en pruebas: si algo suena raro, dínoslo en Comentarios.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get notNow => 'Ahora no';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get setIconDialogTitle => '¿Cambiar el icono de la app?';

  @override
  String get setIconDialogText =>
      'En algunos teléfonos el icono desaparece de la pantalla de inicio al cambiarlo. Sigue estando en la lista de apps y puedes volver a añadirlo. La app también puede cerrarse una vez. Los widgets no se ven afectados.';

  @override
  String get setIconDialogChange => 'Cambiar';

  @override
  String get setExactDialogTitle => '¿Notificación a su hora?';

  @override
  String get setExactDialogText =>
      'Para El tiempo de hoy la app necesita el permiso Alarmas y recordatorios (en los ajustes del teléfono) para que las notificaciones lleguen a su hora. Sin él llegan dentro de la hora siguiente.';

  @override
  String get setNotificationsHeading => 'Notificaciones';

  @override
  String get setNotificationsAndroidOnly =>
      'Por ahora las notificaciones solo están disponibles en Android.';

  @override
  String get setNotificationsOff =>
      'Las notificaciones están desactivadas para la app';

  @override
  String get setNotificationsOffHint =>
      'Toca para activarlas en los ajustes del teléfono';

  @override
  String get setWarnings => 'Avisos meteorológicos';

  @override
  String get setWarningsHint =>
      'Cuando el servicio meteorológico emite un aviso donde estás (Suecia, Noruega, Finlandia, Dinamarca): amarillo, naranja o rojo';

  @override
  String get setRain => 'Aviso de lluvia';

  @override
  String get setRainHint => 'Cuando el radar ve lluvia acercándose';

  @override
  String get setStop => 'Pronto escampa';

  @override
  String get setStopHint => 'Cuando la lluvia está a punto de parar';

  @override
  String get setLead => 'Con cuánta antelación';

  @override
  String get setLeadHint =>
      'Más o menos este tiempo antes de que empiece o pare la lluvia';

  @override
  String get setLeadHour => '1 hora';

  @override
  String get setSensitivity => 'Sensibilidad';

  @override
  String get setSensitivityLight => 'Avisa también de lluvia débil y llovizna';

  @override
  String get setSensitivityRain => 'Avisa solo cuando llueve de verdad';

  @override
  String get setSensitivityLightOption => 'También llovizna';

  @override
  String get setSensitivityRainOption => 'Solo lluvia';

  @override
  String get setDaily => 'El tiempo de hoy';

  @override
  String get setDailyHint =>
      'Una notificación breve con la temperatura, el tiempo y una imagen del tiempo. Durante Silencio de noche llega sin sonido.';

  @override
  String get setDailyMorning => 'Por la mañana';

  @override
  String get setDailyMorningHint => 'La mañana, y lluvia más tarde';

  @override
  String get setDailyMidday => 'Por la tarde';

  @override
  String get setDailyMiddayHint => 'La tarde, y lluvia esta noche';

  @override
  String get setDailyEvening => 'Por la noche';

  @override
  String get setDailyEveningHint => 'La noche y mañana, la luna';

  @override
  String get setDailyEveningHintAurora =>
      'La noche y mañana, la luna y auroras boreales';

  @override
  String get setNotExact => 'Llega dentro de la hora siguiente';

  @override
  String get setNotExactHint =>
      'Toca para que la app pueda poner alarmas a su hora';

  @override
  String get setBattery => 'Las notificaciones pueden llegar tarde';

  @override
  String get setBatteryHint =>
      'El teléfono ahorra batería con la app. Toca y pon el uso de batería de la app en Sin restricciones';

  @override
  String get setTyres => 'Cambio de neumáticos';

  @override
  String setTyresHint(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Una semana antes: 9 de abril (fuera los neumáticos de clavos) y 24 de noviembre (neumáticos de invierno obligatorios)',
      'no': 'Una semana antes: 25 de octubre (se permiten los neumáticos de clavos) y lunes de Pascua (fuera los de clavos una semana después)',
      'noNorth': 'Una semana antes: 9 de octubre (se permiten los neumáticos de clavos) y 24 de abril (fuera los de clavos)',
      'dk': 'Una semana antes: 25 de octubre (se permiten los neumáticos de clavos) y 9 de abril (fuera los de clavos)',
      'fi': 'Una semana antes: 25 de octubre (neumáticos de invierno obligatorios) y 25 de marzo (fuera los de clavos)',
      'other': 'Solo en Suecia, Noruega, Dinamarca y Finlandia',
    });
    return '$_temp0';
  }

  @override
  String get setStatusTemp => 'Temperatura en la barra de estado';

  @override
  String get setStatusTempHint =>
      'La temperatura junto al reloj, como una notificación silenciosa que se queda fija';

  @override
  String get setHolidaysHeading => 'Festivos';

  @override
  String get setHolidaysHere => 'El país donde estás';

  @override
  String setHolidaysHereHint(String country, String abroad, String name) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Suecia',
      'no': 'Noruega',
      'dk': 'Dinamarca',
      'fi': 'Finlandia',
      'newYear': '$name (Año Nuevo)',
      'other': '$name (Navidad, Semana Santa y Año Nuevo)',
    });
    String _temp1 = intl.Intl.selectLogic(abroad, {
      'yes': ' (la región de tu teléfono, estás en el extranjero)',
      'other': '',
    });
    return 'Los festivos cambian al país donde estás. Ahora: $_temp0$_temp1';
  }

  @override
  String get setHolidaysOtherCountry => 'otro país';

  @override
  String get setHolidaysAlso => 'También';

  @override
  String get setHolidaysAlsoHint =>
      'Los festivos de más países, por ejemplo los de tu país de origen si vives en otro';

  @override
  String countryName(String country) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'se': 'Suecia',
      'no': 'Noruega',
      'dk': 'Dinamarca',
      'fi': 'Finlandia',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get setThemeDays => 'Días señalados';

  @override
  String setThemeDaysHint(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'nordic': 'San Valentín, el Día del Gofre y el Día del Bollo de Canela',
      'other': 'San Valentín',
    });
    return '$_temp0';
  }

  @override
  String get setQuiet => 'Silencio de noche';

  @override
  String setQuietOn(String from, String to) {
    return 'Sin notificaciones de $from a $to';
  }

  @override
  String get setQuietOff => 'Notificaciones a cualquier hora';

  @override
  String get setQuietFrom => 'Desde';

  @override
  String get setQuietTo => 'Hasta';

  @override
  String get setDemo => 'Mostrar una notificación de ejemplo';

  @override
  String get setNotificationsAbout =>
      'El teléfono consulta el radar de lluvia más o menos cada 15 minutos, y cada 10 cuando llueve.\n\nFuera de los países nórdicos el radar no llega. En gran parte de Europa occidental y central (más o menos desde Irlanda, Inglaterra y Madrid hasta Polonia y Roma) se usa en su lugar un pronóstico: solo lluvia de verdad, y el aviso de lluvia llega media hora antes porque el pronóstico puede fallar en la hora. Más lejos no hay notificaciones de lluvia.';

  @override
  String get setLocationHeading => 'Ubicación';

  @override
  String get setFollow => 'Seguirte en segundo plano';

  @override
  String get setFollowOff =>
      'Los widgets y las notificaciones son para donde abriste la app por última vez';

  @override
  String get setFollowOn =>
      'Los widgets y las notificaciones son para donde estás';

  @override
  String get setFollowInfo => 'Más sobre Seguirte en segundo plano';

  @override
  String get setFollowText =>
      'Con esto activado, la app lee la ubicación del teléfono aunque esté cerrada, más o menos cada 15 minutos y cuando otra app ya la ha obtenido. Así los widgets, el aviso de lluvia, los avisos meteorológicos y el tiempo de hoy son para donde estás, no para donde abriste la app por última vez.\n\nLa ubicación se redondea a más o menos un kilómetro antes de salir del teléfono, y la app solo cambia de lugar cuando te has movido un par de kilómetros. El pronóstico se descarga directamente de Open-Meteo, que recibe la ubicación redondeada. El radar de lluvia, los avisos y los nombres de lugares se obtienen de forma anónima a través del servidor propio de la app. La app no guarda ningún historial de ubicaciones y nunca enciende el GPS por su cuenta para esto.\n\nAndroid pregunta si la app puede usar la ubicación todo el tiempo. Puedes desactivarlo aquí o en los ajustes del teléfono cuando quieras.';

  @override
  String get setFollowTurnOn => 'Activar';

  @override
  String get setFollowNeedsAlways =>
      'Seguirte en segundo plano necesita que la app pueda usar la ubicación todo el tiempo: Permisos → Ubicación en los ajustes del teléfono para la app.';

  @override
  String get widgetFollowOff =>
      'Los widgets muestran el tiempo donde abriste la app por última vez. Si quieres que te sigan, activa Seguirte en segundo plano en Ajustes.';

  @override
  String get widgetFollowOn =>
      'Los widgets te siguen (Seguirte en segundo plano en Ajustes).';

  @override
  String get setRoadsHeading => 'Carreteras';

  @override
  String get setRoads => 'Estado de las carreteras';

  @override
  String get setRoadsHint =>
      'Avisa de hielo en la calzada y carreteras difíciles cerca';

  @override
  String get setTipsHeading => 'Consejos del día a día';

  @override
  String get setTipCar => 'El coche';

  @override
  String get setTipCarHint =>
      'Cuándo toca cambiar a neumáticos de invierno o de verano';

  @override
  String get setTipGarden => 'El jardín';

  @override
  String get setTipGardenHint =>
      'La poda de los manzanos y las heladas que pueden dañar las plantas';

  @override
  String get setTipAurora => 'Auroras boreales';

  @override
  String get setTipAuroraHint =>
      'Cuando está despejado y hay posibilidad de auroras boreales por la noche';

  @override
  String get setTipMushroom => 'Tiempo de setas';

  @override
  String get setTipMushroomHint =>
      'Tras la lluvia y con tiempo suave a finales de verano y en otoño';

  @override
  String get setLookHeading => 'Aspecto';

  @override
  String get setTheme => 'Tema';

  @override
  String get setThemeSkyHint => 'Claro de día, oscuro de noche';

  @override
  String get setThemeLightHint => 'Siempre claro';

  @override
  String get setThemeDarkHint => 'Siempre oscuro';

  @override
  String get setThemeSky => 'Según la hora';

  @override
  String get setThemeLight => 'Claro';

  @override
  String get setThemeDark => 'Oscuro';

  @override
  String get setMotion => 'Cielo en movimiento';

  @override
  String get setMotionOn => 'Las nubes, la lluvia y las estrellas se mueven';

  @override
  String get setMotionOff => 'El cielo está quieto (ahorra un poco de batería)';

  @override
  String get setFigures => 'Figuras de temporada';

  @override
  String get setFiguresHint =>
      'Hojas de otoño, pájaros de primavera, prado de verano y un muñeco en la nieve';

  @override
  String get setIcon => 'Icono de la app';

  @override
  String get setIconDarkHint => 'Cielo oscuro, va bien con temas oscuros';

  @override
  String get setIconLightHint => 'Cielo claro';

  @override
  String get setIconLight => 'Claro';

  @override
  String get setIconDark => 'Oscuro';

  @override
  String get setUnitsHeading => 'Unidades';

  @override
  String get setWind => 'Viento';

  @override
  String get setWindHint => 'Velocidad del viento y rachas';

  @override
  String aboutRights(String copyright) {
    return '$copyright. Todos los derechos reservados.';
  }

  @override
  String aboutTitle(String app) {
    return 'Acerca de $app';
  }

  @override
  String aboutVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get aboutHeading => 'Sobre la app';

  @override
  String aboutText(String app) {
    return '$app combina hasta 13 modelos meteorológicos en lugar de fiarse de uno solo, y muestra el radar de lluvia de las próximas dos horas. Cómo se combinan los modelos se basa en una prueba propia frente a las mediciones de SMHI en Eskilstuna, Gotemburgo y Estocolmo.';
  }

  @override
  String get aboutFeaturesHeading => 'Lo que hace la app';

  @override
  String get aboutRadar => 'Radar de lluvia.';

  @override
  String get aboutRadarText =>
      'La lluvia de las próximas dos horas: \"Lluvia débil en 15 min\". Fuera de los países nórdicos, un pronóstico en pasos de 15 minutos, y en la mayoría de los países la imagen de radar de EUMETNET muestra cómo está ahora mismo.';

  @override
  String get aboutWarnings => 'Avisos meteorológicos';

  @override
  String get aboutWarningsText =>
      'de SMHI, MET Norway, FMI y DMI en los países nórdicos y de los servicios meteorológicos del resto de Europa (a través de MeteoAlarm, en Alemania de DWD) donde estás: amarillos, naranjas y rojos, con el texto completo a un toque.';

  @override
  String get aboutNotifications => 'Notificaciones';

  @override
  String get aboutNotificationsText =>
      'con avisos meteorológicos, cuando se acerca la lluvia o está a punto de parar y cuando toca cambiar los neumáticos. Silencio de noche.';

  @override
  String get aboutDaily => 'El tiempo de hoy';

  @override
  String get aboutDailyText =>
      'como notificación para la mañana, la tarde y la noche, con imagen del tiempo: temperatura y tiempo, heladas y hielo en la calzada, y la posibilidad de auroras boreales por la noche.';

  @override
  String get aboutRoads => 'Estado de las carreteras';

  @override
  String get aboutRoadsText =>
      'de las estaciones de la Administración de Transportes sueca (Trafikverket), en Finlandia de Fintraffic, en Dinamarca de la Dirección de Carreteras danesa (Vejdirektoratet) y en Noruega de la Administración de Carreteras noruega (Statens vegvesen): hielo en la calzada y carreteras difíciles cerca.';

  @override
  String get aboutTips => 'Consejos del día a día';

  @override
  String get aboutTipsText =>
      'que aparecen cuando vienen al caso: neumáticos de invierno y de verano, podar los manzanos, tapar las plantas, auroras boreales y tiempo de setas.';

  @override
  String get aboutFavourites => 'Tiempo favorito:';

  @override
  String get aboutFavouritesText =>
      'marca con un corazón el tiempo que te gusta y verás a veces una línea propia en la pantalla principal cuando llegue.';

  @override
  String get aboutExtra => 'El extra del día';

  @override
  String get aboutExtraText =>
      'el mismo día: festivos, luna llena, lluvias de meteoros, eclipses y la primera helada o el primer día de verano del año.';

  @override
  String get aboutTemperature => 'La temperatura ahora mismo';

  @override
  String get aboutTemperatureText =>
      'corregida con estaciones cercanas de SMHI, además de polen, humedad, sensación térmica, y sol y luna con un calendario día a día.';

  @override
  String get aboutWidgets => 'Widgets';

  @override
  String get aboutWidgetsText =>
      'en la pantalla de inicio en cinco variantes, con el tiempo actual, la próxima lluvia, las horas y los días. Y si quieres, la temperatura junto al reloj en la barra de estado.';

  @override
  String get aboutPlaces => 'Lugares:';

  @override
  String get aboutPlacesText =>
      'tu ubicación, lugares guardados y búsqueda de lugares.';

  @override
  String get aboutFeedback => 'Comentarios:';

  @override
  String get aboutFeedbackText =>
      'dinos qué te parece directamente desde el menú.';

  @override
  String get aboutSettings => 'Ajustes:';

  @override
  String get aboutSettingsText =>
      'todo lo anterior se puede desactivar o cambiar, igual que el tema, el cielo en movimiento y el orden de las casillas en la pantalla de inicio.';

  @override
  String get aboutPrivacyHeading => 'Privacidad';

  @override
  String get aboutPrivacy =>
      'Tu ubicación se redondea a más o menos un kilómetro en el teléfono antes de enviarse, también cuando le has dado a la app la ubicación precisa. Sin cuenta y sin rastreo. Si activas Seguirte en segundo plano (desactivado al principio), la ubicación también se lee con la app cerrada, más o menos cada 15 minutos y cuando otra app ya la ha obtenido, redondeada de la misma manera. El radar de lluvia, los avisos meteorológicos fuera de Suecia, el estado de las carreteras, las nubes ahora mismo y los nombres de lugares se obtienen de forma anónima a través del servidor propio de la app (api.himlaweather.com). Fuera de los países nórdicos el teléfono descarga el radar de lluvia directamente de EUMETNET, que solo ve de qué parte de Europa se trata (un cuadrado de unos 1000 km), no dónde estás. Los comentarios que envías se mandan por correo desde allí a quien hace la app.';

  @override
  String get aboutSourcesHeading => 'Fuentes';

  @override
  String get aboutSources =>
      'Pronósticos: Open-Meteo (CC BY 4.0), con modelos de ECMWF, DWD, NOAA, Météo-France, UK Met Office, MET Norway, DMI, KNMI, ECCC, JMA y CMA. Mediciones: SMHI (CC BY 4.0). Avisos meteorológicos: SMHI, MET Norway y FMI (CC BY 4.0), DMI y el resto de Europa a través de MeteoAlarm (EUMETNET, CC BY 4.0), Alemania DWD; zonas de aviso Eurostat GISCO, © EuroGeographics para los límites administrativos. Nubes ahora mismo en los países vecinos: DMI, FMI y MET Norway (CC BY 4.0). Imagen de satélite de las nubes: contiene datos modificados de EUMETSAT Meteosat 2026 (CC BY 4.0). Radar de lluvia: MET Norway (CC BY 4.0), fuera de los países nórdicos EUMETNET OPERA (CC BY 4.0) para la lluvia actual y el pronóstico de Open-Meteo en pasos de 15 minutos. Polen: CAMS a través de Open-Meteo. Estado de las carreteras: Trafikverket (Administración de Transportes sueca), en Finlandia Fintraffic / digitraffic.fi (CC BY 4.0), en Dinamarca Vejdirektoratet (vd.dk, CC BY 4.0), en Noruega Statens vegvesen (NLOD). Auroras boreales: NOAA Space Weather Prediction Center. Eclipses: USNO y NASA. Nombres de lugares: el servicio propio del teléfono o, si no, OpenStreetMap.';

  @override
  String get aboutNews => 'Novedades';

  @override
  String get aboutNewsHint => 'Qué ha cambiado en cada versión';

  @override
  String get aboutLicenses => 'Licencias';

  @override
  String get aboutLicensesHint =>
      'La tipografía y los paquetes abiertos en los que se basa la app';

  @override
  String footerText(String app) {
    return '$app combina hasta 13 modelos meteorológicos con una fórmula propia para la temperatura, el viento y la precipitación.';
  }

  @override
  String footerMore(String app) {
    return 'Más sobre $app';
  }

  @override
  String get moonNew => 'Luna nueva';

  @override
  String get moonWaxingCrescent => 'Luna creciente';

  @override
  String get moonFirstQuarter => 'Cuarto creciente';

  @override
  String get moonWaxingGibbous => 'Gibosa creciente';

  @override
  String get moonFull => 'Luna llena';

  @override
  String get moonWaningGibbous => 'Gibosa menguante';

  @override
  String get moonLastQuarter => 'Cuarto menguante';

  @override
  String get moonWaningCrescent => 'Luna menguante';

  @override
  String get detPrecipitation => 'Precipitación';

  @override
  String get detDry => 'Seco';

  @override
  String detPrecipitationChance(int percent) {
    return 'próximas 24 horas, probabilidad de hasta el $percent %';
  }

  @override
  String get detNoRain => 'sin lluvia en las próximas 24 horas';

  @override
  String get detModels => 'Los modelos';

  @override
  String get detModelsAgree => 'De acuerdo';

  @override
  String get detModelsMostlyAgree => 'Bastante de acuerdo';

  @override
  String get detModelsDisagree => 'En desacuerdo';

  @override
  String detModelsSay(int count, String temperature) {
    return '$count modelos dicen $temperature ahora mismo';
  }

  @override
  String get detHumidity => 'Humedad';

  @override
  String get detPullToRefresh => 'desliza hacia abajo para actualizar';

  @override
  String get detMuggy => 'bochorno';

  @override
  String get detSlightlyMuggy => 'algo de bochorno';

  @override
  String get detVeryHumid => 'aire muy húmedo';

  @override
  String get detHumid => 'aire húmedo';

  @override
  String get detPleasant => 'aire agradable';

  @override
  String get detDryAir => 'aire seco';

  @override
  String detDewPoint(String feel, int dew) {
    return '$feel, punto de rocío $dew°';
  }

  @override
  String get detFeelsLike => 'Sensación térmica';

  @override
  String detFeelsColder(int degrees) {
    return 'el viento hace que se note $degrees° más de frío';
  }

  @override
  String detFeelsWarmer(int degrees) {
    return 'la humedad hace que se note $degrees° más de calor';
  }

  @override
  String get detFeelsSame => 'justo lo que marca el termómetro';

  @override
  String get uvLow => 'Bajo';

  @override
  String get uvModerate => 'Moderado';

  @override
  String get uvHigh => 'Alto';

  @override
  String get uvVeryHigh => 'Muy alto';

  @override
  String get uvExtreme => 'Extremo';

  @override
  String get uvIndex => 'Índice UV';

  @override
  String get detCouldNotFetch => 'no se pudo obtener';

  @override
  String get uvNoSun => 'apenas hay sol';

  @override
  String uvPeakNoProtection(String time, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'máximo hacia las $time $_temp0, no hace falta protección solar';
  }

  @override
  String uvProtection(String from, String to, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'se recomienda protección solar de $from a $to $_temp0';
  }

  @override
  String get detWind => 'Viento';

  @override
  String detGusts(String speed) {
    return 'rachas de hasta $speed';
  }

  @override
  String get detSunMoon => 'Sol y luna';

  @override
  String get detPolarNight => 'Noche polar';

  @override
  String get detMidnightSun => 'Sol de medianoche';

  @override
  String detDayLength(int hours, int minutes) {
    return 'el día dura $hours h $minutes min';
  }

  @override
  String get moonUpAllDay => 'Visible todo el día';

  @override
  String moonSets(String time) {
    return 'Se pone $time';
  }

  @override
  String get moonNotToday => 'No se ve hoy';

  @override
  String moonRises(String time) {
    return 'Sale $time';
  }

  @override
  String moonFullest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dentro de $days días',
      one: 'mañana',
      zero: 'esta noche',
    );
    return 'en su plenitud $_temp0';
  }

  @override
  String moonDarkest(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dentro de $days días',
      one: 'mañana',
      zero: 'esta noche',
    );
    return 'en su fase más oscura $_temp0';
  }

  @override
  String moonNextFull(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dentro de $days días',
      one: 'mañana',
      zero: 'esta noche',
    );
    return 'luna llena $_temp0';
  }

  @override
  String moonNextNew(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dentro de $days días',
      one: 'mañana',
      zero: 'esta noche',
    );
    return 'luna nueva $_temp0';
  }

  @override
  String get pollen => 'Polen';

  @override
  String get pollenLow => 'Niveles bajos';

  @override
  String get pollenModerate => 'Niveles moderados';

  @override
  String get pollenHigh => 'Niveles altos';

  @override
  String get pollenVeryHigh => 'Niveles muy altos';

  @override
  String get pollenMissing => 'Sin datos';

  @override
  String get pollenCouldNotFetch => 'no se pudo obtener el pronóstico de polen';

  @override
  String get pollenNone => 'Sin polen';

  @override
  String get pollenNoneHint => 'hoy no hay niveles dignos de mención';

  @override
  String get widgetSmall => 'Pequeño';

  @override
  String get widgetSmallText =>
      'El tiempo actual, la máxima y la mínima de hoy y la próxima lluvia.';

  @override
  String get widgetStrip => 'Fila estrecha';

  @override
  String get widgetStripText =>
      'Lo mismo en una fila, con el viento. Es el que menos espacio ocupa.';

  @override
  String get widgetMedium => 'Mediano';

  @override
  String get widgetMediumText => 'El tiempo actual y las próximas cinco horas.';

  @override
  String get widgetDays => 'Mediano con días';

  @override
  String get widgetDaysText =>
      'Como Grande pero más compacto: ahora, las horas y dos días por delante.';

  @override
  String get widgetLarge => 'Grande';

  @override
  String get widgetLargeText => 'Ahora, las horas y tres días por delante.';

  @override
  String get widgetCannotAdd =>
      'La pantalla de inicio no acepta widgets desde la app. Añádelo desde la pantalla de inicio.';

  @override
  String get widgetIntro =>
      'Pon el tiempo en tu pantalla de inicio. Puedes agrandar o achicar los cinco, y entonces muestran más o menos. Se actualizan solos.';

  @override
  String get widgetLook => 'Aspecto';

  @override
  String get widgetBackground => 'Fondo';

  @override
  String get widgetSolidHint => 'Cubre por completo';

  @override
  String get widgetGlassHint => 'Se intuye un poco el fondo de pantalla';

  @override
  String get widgetClearHint => 'Se ve el fondo de pantalla';

  @override
  String get widgetSolid => 'Opaco';

  @override
  String get widgetGlass => 'Casi opaco';

  @override
  String get widgetClear => 'Transparente';

  @override
  String get widgetNone => 'Sin fondo';

  @override
  String get widgetNoneHint =>
      'Solo texto e iconos. Elige Claro para texto oscuro';

  @override
  String widgetExample(String name) {
    return 'Ejemplo del widget $name';
  }

  @override
  String get widgetAdd => 'Añadir';

  @override
  String get widgetFromHome => 'Desde la pantalla de inicio';

  @override
  String widgetFromHomeText(String app) {
    return 'Mantén pulsado un espacio vacío de la pantalla de inicio, elige Widgets y busca $app.';
  }

  @override
  String get save => 'Guardar';

  @override
  String get undo => 'Deshacer';

  @override
  String get placesNameHint => 'Por ejemplo, Casa';

  @override
  String get placesNoPosition => 'No se encuentra tu ubicación ahora mismo';

  @override
  String get placesSaveHere => 'Guardar mi ubicación';

  @override
  String get placesSaveHereHint => 'Por ejemplo, como Casa o Trabajo';

  @override
  String get placesSearch => 'Buscar un lugar';

  @override
  String get placesClear => 'Borrar';

  @override
  String get placesNotFound => 'No hay ningún lugar con ese nombre.';

  @override
  String get placesSearchFailed =>
      'No se pudo buscar ahora mismo. Comprueba la conexión y vuelve a intentarlo.';

  @override
  String get placesSearchRetry => 'Reintentar';

  @override
  String get placesMyPosition => 'Mi ubicación';

  @override
  String get placesMyPositionHint => 'Donde estás ahora mismo';

  @override
  String get placesSaved => 'Lugares guardados';

  @override
  String placesRemove(String name) {
    return 'Quitar $name';
  }

  @override
  String placesRemoved(String name) {
    return 'Se ha quitado $name';
  }

  @override
  String get placesRename => 'Cambiar nombre';

  @override
  String get placesAbout =>
      'Toca un lugar para ver el tiempo allí y mantenlo pulsado para cambiarle el nombre. Las notificaciones siempre son para donde estás, aunque estés mirando un lugar guardado.';

  @override
  String get now => 'Ahora';

  @override
  String get hourlyHint => 'muestra las próximas horas';

  @override
  String get hourlyPullToRefresh =>
      'Desliza hacia abajo en la pantalla principal para actualizar.';

  @override
  String get hourlyRainAbout =>
      'Las próximas 24 horas. La barra muestra la probabilidad de lluvia y el número, cuánta.';

  @override
  String get hourlyUvAbout =>
      'Las horas de sol de las próximas 24. A partir de UV 3 se recomienda protección solar.';

  @override
  String get hourlyAbout => 'Las próximas 24 horas, hora a hora';

  @override
  String hourlyGusts(String speed) {
    return 'rachas $speed';
  }

  @override
  String hourlyDewPoint(int dew) {
    return 'rocío $dew°';
  }

  @override
  String hourlyFeelsColder(String span) {
    return 'El viento hace que se note $span más de frío de lo que marca el termómetro.';
  }

  @override
  String hourlyFeelsWarmer(String span) {
    return 'La humedad hace que se note $span más de calor.';
  }

  @override
  String get hourlyFeelsSame =>
      'En las próximas 24 horas se nota lo que marca el termómetro.';

  @override
  String get hourlyLegendFeels => 'sensación';

  @override
  String get hourlyLegendThermometer => 'termómetro';

  @override
  String get lookThunderShowers => 'Chubascos tormentosos';

  @override
  String get lookThunder => 'Tormenta';

  @override
  String get lookFog => 'Niebla';

  @override
  String get lookStarry => 'Despejado';

  @override
  String get lookSun => 'Soleado';

  @override
  String get lookPartly => 'Intervalos nubosos';

  @override
  String get lookMostlyCloudy => 'Muy nuboso';

  @override
  String get lookOvercast => 'Cubierto';

  @override
  String get lookLightShowers => 'Chubascos débiles';

  @override
  String get lookDrizzle => 'Llovizna';

  @override
  String get lookRainShowers => 'Chubascos';

  @override
  String get lookRain => 'Lluvia';

  @override
  String get lookSleet => 'Aguanieve';

  @override
  String get lookSnowShowers => 'Chubascos de nieve';

  @override
  String get lookSnow => 'Nieve';

  @override
  String get windCalm => 'Calma';

  @override
  String get windLight => 'Viento flojo';

  @override
  String get windModerate => 'Viento moderado';

  @override
  String get windFresh => 'Viento fresco';

  @override
  String get windStrong => 'Viento fuerte';

  @override
  String get windStorm => 'Temporal';

  @override
  String get windHurricane => 'Huracán';

  @override
  String get menu => 'Menú';

  @override
  String get menuAboutHint => 'Versión, fuentes, privacidad y licencias';

  @override
  String homeChangePlace(String place) {
    return '$place, cambiar de lugar';
  }

  @override
  String homeMaxMin(int high, int low) {
    return 'Máx. $high°, mín. $low°';
  }

  @override
  String homeDayNight(int high, int low) {
    return 'Día $high°   Noche $low°';
  }

  @override
  String get homeComingDays => 'Próximos días';

  @override
  String get homeRightNow => 'Ahora mismo';

  @override
  String get homeSummary => 'Resumen';

  @override
  String get homeHourly => 'Hora a hora';

  @override
  String get noThanks => 'No, gracias';

  @override
  String get dailyAskText =>
      'Una notificación breve con el tiempo para la mañana, la tarde y la noche, a las 06, 12 y 18 (las horas se cambian en Notificaciones).\n\nPara las notificaciones la app necesita el permiso Alarmas y recordatorios, para que lleguen a su hora.';

  @override
  String get dailyAskYes => 'Sí, permitir';

  @override
  String get warningTapForMore => 'Toca para leer más.';

  @override
  String get readMore => 'Leer más';

  @override
  String warningSource(String source) {
    return 'Fuente: $source';
  }

  @override
  String newsTitle(String app) {
    return 'Novedades en $app';
  }

  @override
  String get newsMore => 'Leer más';

  @override
  String newsInAbout(String app) {
    return 'Más sobre cada cambio en Acerca de $app → Novedades.';
  }

  @override
  String newsTitleVersion(String app, String version) {
    return 'Novedades en $app $version';
  }

  @override
  String get updateTitle => 'Nueva versión disponible';

  @override
  String updateText(String app, String version) {
    return '$app $version ya está disponible. Descarga el archivo y ábrelo para actualizar. Los lugares y los ajustes se conservan.';
  }

  @override
  String get testerThanksTitle => '¡Gracias por probar la app!';

  @override
  String testerThanksText(String app) {
    return '¡Muchas gracias por ayudar a probar $app! La app ya está publicada para todos en GitHub y himlaweather.com, y pronto estará también en IzzyOnDroid y F-Droid.\n\nHay una versión para Google Play en camino. Para que la aprueben allí, la app tiene que probarse primero durante un tiempo en la prueba de Google, y nos alegraría mucho que participaras. Te daremos más información cuando llegue el momento.\n\nNo tienes que hacer nada ahora. Tu app se sigue actualizando como siempre.';
  }

  @override
  String get playTestTitle => 'Únete a la prueba de Google Play';

  @override
  String playTestText(String app) {
    return '$app va a llegar a Google Play. Antes de que Google apruebe la app, al menos 12 personas tienen que probarla allí durante 14 días, y nos encantaría que fueras una de ellas.\n\n1. Únete al grupo de prueba con la cuenta de Google que usa Play Store en tu teléfono.\n2. Abre la página de la prueba y toca Convertirse en tester.\n3. En Play Store pone Abrir, porque ya tienes la app. Entonces ya está. Si pone Instalar, tócalo: sustituye a la app que tienes ahora, y tus lugares y ajustes se conservan.\n\nConserva la app al menos 14 días. Después, las actualizaciones llegan a través de Play.\n\nCuando te unes al grupo vemos tu dirección de correo electrónico, pero nadie más del grupo la ve.';
  }

  @override
  String get playTestGroup => '1. Únete al grupo de prueba';

  @override
  String get playTestJoin => '2. Convertirse en tester';

  @override
  String get menuPlayTest => 'La prueba de Google Play';

  @override
  String get menuPlayTestHint => 'Ayuda a que aprueben la app en Play';

  @override
  String get later => 'Más tarde';

  @override
  String get download => 'Descargar';

  @override
  String get rainNoneTwoHours => 'Sin lluvia en las próximas dos horas';

  @override
  String get rainRadar => 'Radar de lluvia';

  @override
  String get rainForecastTitle => 'Lluvia en las próximas horas';

  @override
  String rainRadarSource(String time) {
    return 'Radar de MET Norway, $time';
  }

  @override
  String rainForecastSource(String time) {
    return 'Pronóstico de Open-Meteo en pasos de 15 minutos, $time';
  }

  @override
  String rainObservedSource(String radar, String time) {
    return 'Radar actual de EUMETNET, $radar. Pronóstico de Open-Meteo, $time';
  }

  @override
  String get rainLight => 'débil';

  @override
  String get rainHeavy => 'fuerte';

  @override
  String homeError(String error) {
    return 'No se pudo obtener el tiempo. Desliza hacia abajo para volver a intentarlo.\n\n$error';
  }

  @override
  String homeNoPosition(String place) {
    return 'Sin ubicación, se muestra $place';
  }

  @override
  String homeLocationOff(String place) {
    return 'La ubicación está desactivada en el teléfono, se muestra $place';
  }

  @override
  String get homeLocationTurnOn => 'Toca aquí para activar la ubicación';

  @override
  String get homeLocationSettings => 'Abrir los ajustes de ubicación';

  @override
  String get homeUpdating => 'Actualizando…';

  @override
  String get homeFindingPlace => 'Buscando tu ubicación…';

  @override
  String homeUpdateFailed(String time) {
    return 'No se pudo actualizar, datos de las $time';
  }

  @override
  String homeUpdated(String time) {
    return 'Actualizado a las $time';
  }

  @override
  String homeClockThere(String time) {
    return 'Allí son las $time';
  }

  @override
  String get homeYourPlace => 'Tu ubicación';

  @override
  String get feedbackFailed =>
      'No se pudo enviar. Comprueba la conexión y vuelve a intentarlo.';

  @override
  String get feedbackThanks => '¡Gracias por tus comentarios!';

  @override
  String get feedbackPrivacy => 'Se envía la versión de la app, nada más.';

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get night => 'Noche';

  @override
  String daySpoken(
    String day,
    String weather,
    String high,
    String low,
    int rain,
  ) {
    return '$day: $weather, máxima $high, mínima $low, probabilidad de lluvia $rain por ciento';
  }

  @override
  String partSpoken(String part, String weather, String temp, int rain) {
    return '$part: $weather, $temp, probabilidad de lluvia $rain por ciento';
  }

  @override
  String get warningYellow => 'Aviso amarillo';

  @override
  String get warningOrange => 'Aviso naranja';

  @override
  String get warningRed => 'Aviso rojo';

  @override
  String get roadsSevere => 'Carreteras en muy mal estado';

  @override
  String get roadsSlippery => 'Riesgo de hielo en la calzada';

  @override
  String roadsSlipperySurface(String surface) {
    return 'Riesgo de hielo: calzada a $surface';
  }

  @override
  String roadsSurface(String surface, String station) {
    return 'Calzada a $surface ($station)';
  }

  @override
  String roadsSurfaceAir(String surface, String air, String station) {
    return 'Calzada a $surface, aire a $air ($station)';
  }

  @override
  String get pollenAlder => 'Aliso';

  @override
  String get pollenBirch => 'Abedul';

  @override
  String get pollenGrass => 'Gramíneas';

  @override
  String get pollenMugwort => 'Artemisa';

  @override
  String get tipDismiss => 'No volver a mostrar este consejo';

  @override
  String roadsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count tramos más',
      one: '+ 1 tramo más',
    );
    return '$_temp0';
  }

  @override
  String get roadsSource =>
      'Fuente: Trafikverket (Administración de Transportes sueca)';

  @override
  String get roadsSourceFintraffic =>
      'Fuente: Fintraffic / digitraffic.fi, licencia CC BY 4.0';

  @override
  String get roadsSourceVejdirektoratet =>
      'Fuente: Vejdirektoratet (vd.dk), licencia CC BY 4.0';

  @override
  String get roadsSourceVegvesen => 'Fuente: Statens vegvesen, licencia NLOD';

  @override
  String roadsObserved(String state, String station) {
    return '$state en la calzada ($station)';
  }

  @override
  String get roadsRiskLine => 'Riesgo de carretera en mal estado';

  @override
  String get roadsVeryDifficultLine => 'Carretera en muy mal estado';

  @override
  String roadsSince(String when, String time, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'today': 'desde las $time',
      'yesterday': 'desde ayer a las $time',
      'other': 'desde $day a las $time',
    });
    return '$_temp0';
  }

  @override
  String get kmhSpoken => 'kilómetros por hora';

  @override
  String get msSpoken => 'metros por segundo';

  @override
  String hourSpoken(int hour, String temp, int rain, String wind) {
    return 'A las $hour, $temp, probabilidad de lluvia $rain por ciento, viento $wind';
  }

  @override
  String hourSpokenRain(
    int hour,
    String temp,
    String mm,
    int rain,
    String wind,
  ) {
    return 'A las $hour, $temp, $mm milímetros, probabilidad de lluvia $rain por ciento, viento $wind';
  }

  @override
  String degreesSpoken(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value grados',
      one: '$value grado',
    );
    return '$_temp0';
  }

  @override
  String get compassNorth => 'N';

  @override
  String get compassEast => 'E';

  @override
  String get compassSouth => 'S';

  @override
  String get compassWest => 'O';

  @override
  String get appName => 'Himla Tiempo';

  @override
  String get whenSoon => 'en breve';

  @override
  String get whenNow => 'ahora';

  @override
  String get whenMidnight => 'hacia medianoche';

  @override
  String whenNight(String time) {
    return 'esta madrugada hacia $time';
  }

  @override
  String whenToday(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'a primera hora',
      'morning': 'esta mañana',
      'afternoon': 'esta tarde',
      'other': 'esta noche',
    });
    return '$_temp0 hacia $time';
  }

  @override
  String whenTomorrow(String part, String time) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'early': 'a primera hora',
      'morning': 'por la mañana',
      'afternoon': 'por la tarde',
      'other': 'por la noche',
    });
    return 'mañana $_temp0 hacia $time';
  }

  @override
  String whenInDays(int days) {
    return 'dentro de $days días';
  }

  @override
  String get radarSoon => 'enseguida';

  @override
  String radarInMinutes(int minutes) {
    return 'en unos $minutes min';
  }

  @override
  String radarAt(String time) {
    return 'hacia las $time';
  }

  @override
  String sumRestOfDay(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Nieve',
      'other': 'Lluvia',
    });
    return '$_temp0 el resto del día.';
  }

  @override
  String sumNowUntil(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Ahora nieva',
      'other': 'Ahora llueve',
    });
    return '$_temp0, pero parará $when.';
  }

  @override
  String sumNowHours(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Nieva',
      'other': 'Llueve',
    });
    return '$_temp0 ahora y seguirá un par de horas.';
  }

  @override
  String sumComes(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'La nieve',
      'other': 'La lluvia',
    });
    return '$_temp0 llegará $when.';
  }

  @override
  String sumComesAmount(String kind, String when, int mm) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'La nieve',
      'other': 'La lluvia',
    });
    return '$_temp0 llegará $when, unos $mm mm.';
  }

  @override
  String sumDryThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'la nieve',
      'other': 'la lluvia',
    });
    return 'Seco las próximas horas, pero $_temp0 llegará $when.';
  }

  @override
  String sumDryDayThen(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'la nieve',
      'other': 'la lluvia',
    });
    return 'Seco todo el día, pero $_temp0 llegará $when.';
  }

  @override
  String sumMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'nieve',
      'other': 'lluvia',
    });
    return 'Puede caer algo de $_temp0 $when.';
  }

  @override
  String sumDryMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'nieve',
      'other': 'lluvia',
    });
    return 'Seco las próximas horas, pero puede caer algo de $_temp0 $when.';
  }

  @override
  String sumDryDayMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'nieve',
      'other': 'lluvia',
    });
    return 'Seco todo el día, pero puede caer algo de $_temp0 $when.';
  }

  @override
  String sumMoreMaybe(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'nieve',
      'other': 'lluvia',
    });
    return 'Puede caer algo más de $_temp0 $when.';
  }

  @override
  String sumMore(String kind, String when) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'nieve',
      'other': 'lluvia',
    });
    return 'Más $_temp0 $when.';
  }

  @override
  String get sumDryStarry => 'Seco y con el cielo estrellado.';

  @override
  String get sumDrySunny => 'Sol y tiempo seco.';

  @override
  String get sumDryPartly => 'Intervalos nubosos y tiempo seco.';

  @override
  String sumJustWet(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'nevar, aunque aún pueden caer algunos copos',
      'other': 'llover, aunque aún pueden caer unas gotas',
    });
    return 'Ha parado de $_temp0.';
  }

  @override
  String sumFallingNear(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Nieve débil cerca, puede que caigan algunos copos aquí también',
      'sleet': 'Aguanieve débil cerca, puede que caiga algo aquí también',
      'other': 'Lluvia débil cerca, puede que caigan unas gotas aquí también',
    });
    return '$_temp0.';
  }

  @override
  String get sumDryGrey => 'Gris pero seco.';

  @override
  String sumDryClearing(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'con el cielo estrellado',
      'other': 'soleado',
    });
    return 'Cubierto ahora, pero seco y $_temp0 $when.';
  }

  @override
  String sumDryClouding(String sky, String when) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'night': 'Despejado',
      'other': 'Sol',
    });
    return '$_temp0 ahora, pero se nublará $when.';
  }

  @override
  String get repeatWeather =>
      'lluv|llov|llue;niev|nev;chubasc;llovizn;aguaniev';

  @override
  String get repeatTimes => 'noche;madrugada;mañana;hoy';

  @override
  String get repeatAllDay => 'resto del día';

  @override
  String get repeatPause => 'parará|parado|seco|escampa';

  @override
  String get tipCozy1 => 'Una noche perfecta para una buena película.';

  @override
  String get tipCozy2 => 'Esta noche apetece un buen libro en el sofá.';

  @override
  String get tipCozy3 =>
      'Esta noche toca quedarse en casa, ¿quizá un juego de mesa?';

  @override
  String get tipCozy4 => 'Buena noche para cocinar algo rico a fuego lento.';

  @override
  String get tipCozy5 => '¿El sofá y una película con palomitas, quizá?';

  @override
  String get tipGardenEvening =>
      'El jardín recibe su agua esta noche, así que puedes relajarte.';

  @override
  String get tipSnowEvening1 =>
      'Una noche perfecta para una taza de chocolate caliente.';

  @override
  String get tipSnowEvening2 =>
      'Enciende una vela esta noche y disfruta de la vista por la ventana.';

  @override
  String get tipSnowEvening3 =>
      'Una noche estupenda para una manta y una buena serie.';

  @override
  String get tipSnowEvening4 => 'Acogedor dentro y precioso fuera esta noche.';

  @override
  String get tipSnowEvening5 => '¿Toca hacer un muñeco de nieve mañana?';

  @override
  String get tipAdventEvening =>
      '¿Quizá toca vino caliente y galletas de jengibre esta noche?';

  @override
  String get tipRainAgain1 => 'Lluvia otra vez esta noche.';

  @override
  String get tipRainAgain2 => 'La lluvia sigue esta noche.';

  @override
  String get tipSnowAgain1 => 'Nieve otra vez esta noche.';

  @override
  String get tipSnowAgain2 => 'Más nieve esta noche.';

  @override
  String get tipMittens => 'Se acerca tiempo de manoplas.';

  @override
  String get tipBeanie => 'Se acerca la nieve, conviene llevar gorro.';

  @override
  String get tipMittens2 => 'Se acerca la nieve, saca las manoplas.';

  @override
  String get tipMittens3 =>
      'La nieve está en camino, bufanda y manoplas vendrán bien.';

  @override
  String get tipMittens4 => 'Hora de las manoplas, va a nevar.';

  @override
  String get tipBoots => 'Se acerca mucha nieve, saca las botas.';

  @override
  String get tipMittensNow1 => 'Hoy hace tiempo de manoplas.';

  @override
  String get tipMittensNow2 => 'Saca hoy las manoplas.';

  @override
  String get tipMittensNow3 => 'Hoy vendrán bien bufanda y manoplas.';

  @override
  String get tipMittensNow4 => 'Hora de las manoplas.';

  @override
  String get tipBeanieNow => 'Hoy conviene llevar gorro.';

  @override
  String tipCold1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'Frío $_temp0, ¡no olvides el gorro!';
  }

  @override
  String tipCold2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'Brrr, $_temp0 toca bufanda.';
  }

  @override
  String tipColdAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'Frío otra vez $_temp0.';
  }

  @override
  String tipColdAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Mañana',
      'other': 'Hoy',
    });
    return '$_temp0 sigue haciendo frío.';
  }

  @override
  String tipHot1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'Mucho calor $_temp0, ¡no olvides la botella de agua!';
  }

  @override
  String tipHot2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'Calor de verano $_temp0, ¿perfecto para un chapuzón?';
  }

  @override
  String tipHotAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'Calor otra vez $_temp0.';
  }

  @override
  String tipHotAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Mañana',
      'other': 'Hoy',
    });
    return '$_temp0 sigue el calor de verano.';
  }

  @override
  String tipSunnyAgain1(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'Sol y calor otra vez $_temp0.';
  }

  @override
  String tipSunnyAgain2(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Mañana',
      'other': 'Hoy',
    });
    return '$_temp0 sigue el buen tiempo.';
  }

  @override
  String tipHeat(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'mañana',
      'other': 'hoy',
    });
    return 'Mucho calor $_temp0, hasta $temp°. Bebe mucha agua y busca la sombra cuando el sol apriete más.';
  }

  @override
  String tipHeatAgain(String day, int temp) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Mañana',
      'other': 'Hoy',
    });
    return '$_temp0 sigue el calor intenso, hasta $temp°.';
  }

  @override
  String get tipFrostMorning =>
      'Helada por la mañana, puede que necesites la rasqueta.';

  @override
  String get tipFrostTonight =>
      'Helada esta noche, puede que mañana a primera hora necesites la rasqueta.';

  @override
  String tipWindy(String when, String gusts) {
    return 'Viento $when con rachas de hasta $gusts, sujeta bien el gorro.';
  }

  @override
  String tipWindyNight(String when, String gusts) {
    return 'Viento $when con rachas de hasta $gusts, sujeta bien el gorro si estás fuera a esa hora.';
  }

  @override
  String tipWindyAgain(String gusts) {
    return 'Viento otra vez, rachas de hasta $gusts.';
  }

  @override
  String get tipUmbrellaToday => 'Hoy el paraguas será un buen compañero.';

  @override
  String get tipUmbrellaTomorrow => 'Deja el paraguas preparado para mañana.';

  @override
  String get tipUmbrellaMorning =>
      'Puede que necesites el paraguas por la mañana.';

  @override
  String get tipUmbrellaTomorrowMorning =>
      'Deja el paraguas preparado para mañana a primera hora.';

  @override
  String get tipWhileYouSleep => 'Casi todo cae mientras duermes.';

  @override
  String tipLovely(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Mañana hace un tiempo estupendo, ¡aprovecha para salir!',
      'other': 'Hace un tiempo estupendo, ¡aprovecha para salir!',
    });
    return '$_temp0';
  }

  @override
  String tipFreshAir(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'tomorrow': 'Mañana, aire limpio y fresco, buen tiempo para pasear.',
      'other': 'Aire limpio y fresco, buen tiempo para pasear.',
    });
    return '$_temp0';
  }

  @override
  String get ncLightRain => 'Lluvia débil';

  @override
  String get ncRain => 'Lluvia';

  @override
  String get ncHeavyRain => 'Lluvia fuerte';

  @override
  String get ncLightSleet => 'Aguanieve débil';

  @override
  String get ncSleet => 'Aguanieve';

  @override
  String get ncLightSnow => 'Nieve débil';

  @override
  String get ncSnow => 'Nieve';

  @override
  String get ncHeavySnow => 'Nieve fuerte';

  @override
  String ncNowLasting(String word) {
    return '$word ahora, parece que seguirá';
  }

  @override
  String ncStopsSoon(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'La nieve',
      'sleet': 'La aguanieve',
      'other': 'La lluvia',
    });
    return '$_temp0 parará enseguida';
  }

  @override
  String ncNowStops(String word, String at) {
    return '$word ahora, parará $at';
  }

  @override
  String ncMore(String text, String kind, String at) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'nevar',
      'other': 'llover',
    });
    return '$text, pero volverá a $_temp0 $at';
  }

  @override
  String ncLasting(String word, String when) {
    return '$word $when, parece persistente';
  }

  @override
  String ncShower(String kind, String when, int minutes) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'snow': 'Chubasco de nieve breve',
      'sleet': 'Chubasco de aguanieve breve',
      'other': 'Chubasco breve',
    });
    return '$_temp0 $when, dura unos $minutes min';
  }

  @override
  String ncLasts(String word, String when, int minutes) {
    return '$word $when, dura unos $minutes min';
  }

  @override
  String ncLastsUntil(String word, String when, String time) {
    return '$word $when, durará hasta eso de las $time';
  }

  @override
  String get ncSoon => 'enseguida';

  @override
  String ncInMinutes(int minutes) {
    return 'en $minutes min';
  }

  @override
  String ncAround(String time) {
    return 'hacia las $time';
  }

  @override
  String clockHour(int hour) {
    String _temp0 = intl.Intl.pluralLogic(
      hour,
      locale: localeName,
      other: 'las $hour:00',
      one: 'la 1:00',
    );
    return '$_temp0';
  }

  @override
  String get dayToday => 'hoy';

  @override
  String get dayTomorrow => 'mañana';

  @override
  String weekdayInSentence(String day) {
    return 'el $day';
  }

  @override
  String get warnUntilFurther => 'Vigente hasta nuevo aviso';

  @override
  String warnNowUntil(String time) {
    return 'Vigente hasta $time';
  }

  @override
  String warnFrom(String from) {
    return 'Desde $from';
  }

  @override
  String warnDayTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String warnRangeSameDay(String from, String to) {
    return '$from–$to';
  }

  @override
  String warnAgain(String time) {
    return 'De nuevo $time';
  }

  @override
  String warnRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String tipWhen(String when, String day) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'tonight': 'esta noche',
      'thisEvening': 'esta noche',
      'today': 'hoy',
      'tomorrowMorning': 'mañana por la mañana',
      'tomorrowEvening': 'mañana por la noche',
      'tomorrow': 'mañana',
      'morning': '$day por la mañana',
      'evening': '$day por la noche',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String tipWinterTyres(String what, String when) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'snow': 'Nieve',
      'risk': 'Posibles temperaturas bajo cero',
      'other': 'Temperaturas bajo cero',
    });
    return '$_temp0 $when, ¿toca cambiar a neumáticos de invierno?';
  }

  @override
  String get tipSummerTyres =>
      'No se ven noches de helada en el horizonte, ¿toca poner los neumáticos de verano?';

  @override
  String tipTyreRulesWinter(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Los neumáticos de clavos se permiten desde el 1 de octubre, y los de invierno son obligatorios del 1 de diciembre al 31 de marzo cuando hay condiciones invernales en la carretera.',
      'no': 'Desde el 1 de noviembre se permiten los neumáticos de clavos, y los neumáticos deben tener al menos 3 mm de dibujo.',
      'noNorth': 'Desde el 16 de octubre se permiten los neumáticos de clavos, y los neumáticos deben tener al menos 3 mm de dibujo.',
      'dk': 'Desde el 1 de noviembre se permiten los neumáticos de clavos. Los de invierno no son obligatorios, pero los neumáticos no pueden ser claramente inadecuados para el estado de la carretera.',
      'fi': 'Desde el 1 de noviembre los neumáticos de invierno son obligatorios cuando el tiempo o el estado de la carretera lo exigen, y se permiten los de clavos.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tipTyreRulesSummer(String region) {
    String _temp0 = intl.Intl.selectLogic(region, {
      'se': 'Desde el 16 de abril hay que quitar los neumáticos de clavos, salvo que haya condiciones invernales en la carretera.',
      'no': 'Desde el lunes siguiente al lunes de Pascua hay que quitar los neumáticos de clavos, salvo que el estado de la carretera los exija.',
      'noNorth': 'Desde el 1 de mayo hay que quitar los neumáticos de clavos, salvo que el estado de la carretera los exija.',
      'dk': 'Desde el 16 de abril hay que quitar los neumáticos de clavos.',
      'fi': 'Desde el 1 de abril hay que quitar los neumáticos de clavos, salvo que el tiempo o el estado de la carretera los exijan.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tipPruneSpring =>
      'Buen día para podar los manzanos: seco y sin heladas fuertes. El final del invierno es buen momento para dar forma a los árboles jóvenes.';

  @override
  String get tipPruneSummer =>
      'Buen día para la poda de verano de los manzanos: tiempo seco. De julio a septiembre frena el crecimiento de los árboles más viejos.';

  @override
  String tipFrostPlants(String temp) {
    return 'Riesgo de helada esta noche, hasta $temp: tapa o mete dentro las plantas delicadas.';
  }

  @override
  String tipAurora(int kp) {
    return 'Posibilidad de auroras boreales esta noche: cielo despejado y mucha actividad auroral (Kp $kp). Mira hacia el norte, lejos de las farolas.';
  }

  @override
  String tipMushrooms(int mm) {
    return 'Buen tiempo de setas: $mm mm de lluvia en los últimos días y temperaturas suaves por delante. Las setas suelen salir unos días después de la lluvia.';
  }

  @override
  String get calChristmasEve => '¡Feliz Navidad!';

  @override
  String get calChristmasDay => '¡Feliz Navidad! Hoy es día de Navidad';

  @override
  String get calNewYearsEve => 'Nochevieja, ¡feliz Año Nuevo!';

  @override
  String get calNewYear => '¡Feliz Año Nuevo!';

  @override
  String get calLucia => '¡Feliz día de Santa Lucía!';

  @override
  String calAdvent(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Primer',
      '2': 'Segundo',
      '3': 'Tercer',
      'other': 'Cuarto',
    });
    return '$_temp0 domingo de Adviento';
  }

  @override
  String get calEaster => '¡Feliz Pascua!';

  @override
  String calShroveTuesday(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Martes de Carnaval, ¡toca semla!',
      'other': 'Martes de Carnaval en Suecia y Finlandia, ¡toca semla!',
    });
    return '$_temp0';
  }

  @override
  String calMidsummer(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': '¡Feliz Midsommar!',
      'other': 'Víspera de Midsommar en Suecia y Finlandia',
    });
    return '$_temp0';
  }

  @override
  String calNationalDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día Nacional de Suecia',
      'other': 'Día Nacional de Suecia',
    });
    return '$_temp0';
  }

  @override
  String calWalpurgis(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Noche de Walpurgis, esta noche se encienden las hogueras de primavera',
      'other': 'Noche de Walpurgis en Suecia, esta noche se encienden las hogueras de primavera',
    });
    return '$_temp0';
  }

  @override
  String get calValentine => 'San Valentín';

  @override
  String calWaffle(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día del Gofre',
      'other': 'Día del Gofre en Suecia y Noruega',
    });
    return '$_temp0';
  }

  @override
  String calCinnamonBun(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día del Bollo de Canela',
      'other': 'Día del Bollo de Canela en Suecia y Finlandia',
    });
    return '$_temp0';
  }

  @override
  String calMothersDaySe(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de la Madre',
      'other': 'Día de la Madre en Suecia',
    });
    return '$_temp0';
  }

  @override
  String calFathersDay(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día del Padre',
      'other': 'Día del Padre en Suecia, Noruega y Finlandia',
    });
    return '$_temp0';
  }

  @override
  String calAllSaints(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de Todos los Santos',
      'other': 'Día de Todos los Santos en Suecia y Finlandia',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de la Constitución de Noruega, ¡feliz 17 de mayo!',
      'other': 'Día de la Constitución de Noruega',
    });
    return '$_temp0';
  }

  @override
  String calNationalDayDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de la Constitución y Día del Padre',
      'other': 'Día de la Constitución y Día del Padre en Dinamarca',
    });
    return '$_temp0';
  }

  @override
  String calIndependenceDayFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de la Independencia de Finlandia',
      'other': 'Día de la Independencia de Finlandia',
    });
    return '$_temp0';
  }

  @override
  String calFastelavn(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Domingo de Carnaval, ¡toca bollo de Carnaval!',
      'other': 'Domingo de Carnaval en Noruega y Dinamarca',
    });
    return '$_temp0';
  }

  @override
  String calStHans(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Víspera de San Juan, esta noche se encienden las hogueras',
      'other': 'Víspera de San Juan en Noruega y Dinamarca',
    });
    return '$_temp0';
  }

  @override
  String calVappuEve(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Víspera de Vappu, ¡feliz Vappu!',
      'other': 'Víspera de Vappu en Finlandia',
    });
    return '$_temp0';
  }

  @override
  String calVappu(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': '¡Feliz Vappu!',
      'other': 'Vappu en Finlandia',
    });
    return '$_temp0';
  }

  @override
  String calRuneberg(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de Runeberg, ¡toca tarta de Runeberg!',
      'other': 'Día de Runeberg en Finlandia, ¡toca tarta de Runeberg!',
    });
    return '$_temp0';
  }

  @override
  String calMortensaften(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Víspera de San Martín, ¡toca pato asado!',
      'other': 'Víspera de San Martín en Dinamarca, ¡toca pato asado!',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayNo(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de la Madre',
      'other': 'Día de la Madre en Noruega',
    });
    return '$_temp0';
  }

  @override
  String calMothersDayDkFi(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de la Madre',
      'other': 'Día de la Madre en Dinamarca y Finlandia',
    });
    return '$_temp0';
  }

  @override
  String calAllSaintsNoDk(String here) {
    String _temp0 = intl.Intl.selectLogic(here, {
      'yes': 'Día de Todos los Santos',
      'other': 'Día de Todos los Santos en Noruega y Dinamarca',
    });
    return '$_temp0';
  }

  @override
  String get calSummerTime =>
      'Esta noche empieza el horario de verano, los relojes se adelantan una hora';

  @override
  String get calWinterTime =>
      'Esta noche empieza el horario de invierno, los relojes se atrasan una hora';

  @override
  String skyLunarEclipse(String kind, String when, String time) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'total': 'Eclipse total de luna',
      'other': 'Eclipse parcial de luna',
    });
    String _temp1 = intl.Intl.selectLogic(when, {
      'evening': 'esta noche',
      'day': 'hoy',
      'other': 'esta madrugada',
    });
    return '$_temp0 $_temp1, máximo a las $time';
  }

  @override
  String skySolarEclipse(int percent, String time) {
    return 'Eclipse de sol hoy: queda tapado el $percent % del sol, máximo a las $time';
  }

  @override
  String skyMeteors(String name, String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': ', y estará despejado',
      'some': ', con algunas nubes',
      'cloudy': ', pero parece que estará nublado',
      'other': '',
    });
    return '$name esta noche: estrellas fugaces$_temp0';
  }

  @override
  String get meteorQuadrantids => 'Las Cuadrántidas';

  @override
  String get meteorLyrids => 'Las Líridas';

  @override
  String get meteorPerseids => 'Las Perseidas';

  @override
  String get meteorOrionids => 'Las Oriónidas';

  @override
  String get meteorLeonids => 'Las Leónidas';

  @override
  String get meteorGeminids => 'Las Gemínidas';

  @override
  String get skySpringEquinox =>
      'Equinoccio de primavera, el día y la noche duran lo mismo';

  @override
  String get skyAutumnEquinox =>
      'Equinoccio de otoño, el día y la noche duran lo mismo';

  @override
  String get skyWinterSolstice =>
      'Solsticio de invierno, a partir de ahora los días se alargan';

  @override
  String get skySummerSolstice =>
      'Solsticio de verano, el día más largo del año';

  @override
  String get moonFullToday => 'Luna llena hoy';

  @override
  String get moonNewToday => 'Luna nueva hoy';

  @override
  String get moonSuperToday =>
      'Superluna hoy, la luna llena está más cerca de lo normal';

  @override
  String recFirstHotDay(String temp) {
    return 'El primer día del año de más de 30°, hasta $temp';
  }

  @override
  String recFirstSummerDay(String temp) {
    return 'El primer día de verano del año (25°), hasta $temp';
  }

  @override
  String recWarmestDay(String temp) {
    return 'El día más caluroso del año por ahora, hasta $temp';
  }

  @override
  String get recTropicalNight => 'Noche tropical, más de 20° toda la noche';

  @override
  String get recFirstFrost => 'Esta noche, la primera helada del otoño';

  @override
  String recFirstMinus10(String temp) {
    return 'La primera noche de la temporada con −10°, hasta $temp';
  }

  @override
  String recColdestNight(String temp) {
    return 'La noche más fría del invierno por ahora, hasta $temp';
  }

  @override
  String get recFirstIceDay =>
      'El primer día del invierno bajo cero de la mañana a la noche';

  @override
  String get recFirstSnow => '¡La primera nieve de la temporada!';

  @override
  String errForecastStatus(int code) {
    return 'Open-Meteo respondió $code';
  }

  @override
  String get errForecastBad => 'Respuesta inesperada de Open-Meteo';

  @override
  String get settingsClock => 'Reloj';

  @override
  String get settingsClockHint => '24 o 12 horas';

  @override
  String get settingsClock24 => '24 h';

  @override
  String get settingsClock12 => '12 h';

  @override
  String get roadNormal => 'Normal';

  @override
  String get roadDifficultRisk => 'Difícil (riesgo)';

  @override
  String get roadDifficult => 'Difícil';

  @override
  String get roadVeryDifficult => 'Muy difícil';

  @override
  String get roadIceSnow => 'Hielo y nieve en la calzada';

  @override
  String get roadSlipperyRisk => 'Riesgo de hielo';

  @override
  String get roadSlippery => 'Resbaladiza';

  @override
  String get roadFallingTemp => 'Temperatura en descenso';

  @override
  String get roadFrost => 'Helada';

  @override
  String get roadHoarFrost => 'Escarcha';

  @override
  String get roadSnowfall => 'Nevada';

  @override
  String get roadFreezingRain => 'Lluvia engelante';

  @override
  String get roadDriftingSnow => 'Nieve arrastrada';

  @override
  String get roadSlush => 'Nieve fundente';

  @override
  String get roadIce => 'Hielo';

  @override
  String get roadSnow => 'Nieve';

  @override
  String get roadRain => 'Lluvia';

  @override
  String get mphSpoken => 'millas por hora';

  @override
  String get roadSlipperySurface => 'Calzada resbaladiza';

  @override
  String get roadFog => 'Niebla';

  @override
  String get roadMeltwater => 'Agua de deshielo';

  @override
  String get roadStrongWinds => 'Vientos fuertes';

  @override
  String get roadSnowSmoke => 'Ventisca';

  @override
  String get roadPartlyIcy => 'Placas de hielo';

  @override
  String get pollenAbout =>
      'El nivel más alto de cada día por tipo, según el pronóstico europeo de polen (CAMS)';

  @override
  String get pollenHint => 'muestra los próximos días';

  @override
  String welcomeTitle(String app) {
    return 'Te damos la bienvenida a $app';
  }

  @override
  String get welcomeText =>
      'El pronóstico combina 13 modelos meteorológicos en lugar de fiarse de uno solo, ponderados según lo bien que aciertan en Suecia. Esta es una versión de prueba: dinos qué te parece en Comentarios, en el menú.';

  @override
  String get welcomeUseTitle => 'Desliza y toca';

  @override
  String get welcomeUseText =>
      'Desliza hacia abajo en la pantalla principal para obtener lo último. Toca los recuadros de información para ver más: hora a hora, los próximos días, la lluvia y el polen. En Lugares, en el menú, cambias de lugar o guardas más.';

  @override
  String get welcomeAskTitle => 'Ubicación y notificaciones';

  @override
  String get welcomeAskText =>
      'En un momento el teléfono te preguntará por tu ubicación y por las notificaciones. Elige la ubicación precisa para que la app te siga, por ejemplo, cuando vas en coche. La ubicación precisa se queda en el teléfono. Por tu privacidad, se redondea a más o menos un kilómetro antes de enviar nada, así que los servidores solo reciben una ubicación aproximada y anónima y no guardan nada sobre ti.\n\nLas notificaciones te avisan cuando se acerca la lluvia, de los avisos meteorológicos y de cuándo toca cambiar los neumáticos, y te dan el tiempo de hoy por la mañana, a mediodía y por la noche. Puedes cambiarlo todo en Notificaciones, en el menú.';

  @override
  String get welcomeSkip => 'Saltar';

  @override
  String get welcomeNext => 'Siguiente';

  @override
  String get welcomeStart => 'Empezar';

  @override
  String get welcomeClose => 'Cerrar';

  @override
  String get aboutWelcome => 'Bienvenida';

  @override
  String get aboutWelcomeHint => 'las páginas que se mostraron la primera vez';

  @override
  String get welcomeTextPublic =>
      'El pronóstico combina 13 modelos meteorológicos en lugar de fiarse de uno solo, ponderados según lo bien que aciertan en Suecia.';

  @override
  String get settingsLanguageTrialPublic =>
      'Esta traducción está en pruebas: si algo suena raro, dínoslo a través de Ayuda y soporte, en el menú.';

  @override
  String get menuHelp => 'Ayuda y soporte';

  @override
  String get menuHelpHint => 'Preguntas frecuentes y cómo contactarnos';

  @override
  String get aboutLinksHeading => 'Enlaces';

  @override
  String get aboutRate => 'Valora la app';

  @override
  String get aboutRateHint => 'Puedes escribir una reseña en Google Play';

  @override
  String get menuShare => 'Comparte la app';

  @override
  String get menuShareHint => 'Envía un enlace a un amigo';

  @override
  String shareText(Object app, Object url) {
    return '$app, una app del tiempo gratuita y sin anuncios, con radar de lluvia, avisos meteorológicos y widgets: $url';
  }

  @override
  String get aboutWebsite => 'Sitio web';

  @override
  String get aboutPrivacyLink => 'Política de privacidad';

  @override
  String get aboutPrivacyLinkHint => 'La política completa en el sitio web';

  @override
  String get aboutSourceCode => 'Código fuente';

  @override
  String get aboutSourceCodeHint => 'Código abierto en GitHub (LGPL-3.0)';

  @override
  String get aboutCoffee => 'Invítanos a un café';

  @override
  String get aboutCoffeeHint => 'Apoya la app a través de Buy Me a Coffee';

  @override
  String get aboutPrivacyPublic =>
      'Tu ubicación se redondea a más o menos un kilómetro en el teléfono antes de enviarse, también cuando le has dado a la app la ubicación precisa. Sin cuenta y sin rastreo. Si activas Seguirte en segundo plano (desactivado al principio), la ubicación también se lee con la app cerrada, más o menos cada 15 minutos y cuando otra app ya la ha obtenido, redondeada de la misma manera. El radar de lluvia, los avisos meteorológicos fuera de Suecia, el estado de las carreteras, las nubes ahora mismo y los nombres de lugares se obtienen de forma anónima a través del servidor propio de la app (api.himlaweather.com). Fuera de los países nórdicos el teléfono descarga el radar de lluvia directamente de EUMETNET, que solo ve de qué parte de Europa se trata (un cuadrado de unos 1000 km), no dónde estás.';

  @override
  String placeNorth(String city) {
    return '$city Norte';
  }

  @override
  String placeSouth(String city) {
    return '$city Sur';
  }

  @override
  String placeEast(String city) {
    return '$city Este';
  }

  @override
  String placeWest(String city) {
    return '$city Oeste';
  }

  @override
  String placeNorthEast(String city) {
    return '$city Noreste';
  }

  @override
  String placeNorthWest(String city) {
    return '$city Noroeste';
  }

  @override
  String placeSouthEast(String city) {
    return '$city Sureste';
  }

  @override
  String placeSouthWest(String city) {
    return '$city Suroeste';
  }

  @override
  String placeCentre(String city) {
    return '$city Centro';
  }

  @override
  String get setHomeTiles => 'Pantalla principal';

  @override
  String get setHomeTilesHint =>
      'El orden de los recuadros y cuáles se muestran';

  @override
  String get homeTilesIntro =>
      'Arrastra el asa para mover un recuadro y toca el ojo para mostrarlo u ocultarlo. Los recuadros se colocan solos de dos en dos. Los avisos meteorológicos, el radar de lluvia y el estado de la carretera aparecen arriba cuando hacen falta. Una pulsación larga en un recuadro de la pantalla principal te trae aquí.';

  @override
  String get homeTilesReset => 'Restablecer';

  @override
  String homeTilesShow(String tile) {
    return 'Mostrar $tile';
  }

  @override
  String homeTilesHide(String tile) {
    return 'Ocultar $tile';
  }

  @override
  String get homeTilesHidden => 'Oculto';

  @override
  String get homeTilesPollenNote => 'Se muestra donde hay mediciones de polen';

  @override
  String get sunCalHint => 'muestra la salida y la puesta del sol día a día';

  @override
  String get sunCalAbout =>
      'Salida y puesta del sol día a día, con la duración del día y las fases de la luna. Toca dos veces para volver a hoy.';

  @override
  String sunCalLength(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String sunCalChange(String change) {
    return '$change min';
  }

  @override
  String sunCalEvent(String event, String time) {
    return '$event $time';
  }

  @override
  String sunCalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get sunCalSpringEquinox => 'Equinoccio de primavera';

  @override
  String get sunCalSummerSolstice => 'Solsticio de verano';

  @override
  String get sunCalAutumnEquinox => 'Equinoccio de otoño';

  @override
  String get sunCalWinterSolstice => 'Solsticio de invierno';

  @override
  String get favTitle => 'Tiempo favorito';

  @override
  String get favRow => 'El tiempo que te gusta';

  @override
  String get favRowNone =>
      'Elige uno o varios para tener de vez en cuando una línea propia en la pantalla principal';

  @override
  String get favIntro =>
      'Toca el corazón del tiempo que te gusta, uno o varios. Cuando de verdad haga ese tiempo, verás a veces una línea propia en la pantalla principal.';

  @override
  String get favExample => 'Así puede verse';

  @override
  String get favPrivacy =>
      'Tus elecciones se quedan en el teléfono y nunca se envían a ningún sitio.';

  @override
  String favNames(String weather) {
    String _temp0 = intl.Intl.selectLogic(weather, {
      'sun': 'Sol',
      'warmth': 'Calor',
      'cold': 'Frío',
      'snow': 'Nieve',
      'rain': 'Lluvia',
      'wind': 'Viento',
      'other': 'Tormenta',
    });
    return '$_temp0';
  }

  @override
  String get favSun1 =>
      'Hoy hace tu tiempo favorito, ¡sal a disfrutar del sol!';

  @override
  String get favSun2 => 'Un día de los tuyos: sol de la mañana a la noche.';

  @override
  String get favSun3 => 'Hoy tienes justo lo que te gusta, ¡sol todo el día!';

  @override
  String get favSun4 => 'Hoy brilla el sol todo el día, ¡aprovecha la luz!';

  @override
  String favWarmth1(int degrees) {
    return 'Qué calor tan agradable hoy, ¡hasta $degrees°!';
  }

  @override
  String get favWarmth2 =>
      'Hoy hace auténtico calor de verano. ¡Perfecto para un helado!';

  @override
  String get favWarmth3 =>
      'Calor agradable todo el día, ¡perfecto para un baño!';

  @override
  String get favCold1 =>
      'Aire fresco y frío de verdad hoy, ¡como a ti te gusta!';

  @override
  String favCold2(int degrees) {
    return 'Mucho frío hoy, hasta $degrees grados bajo cero. ¡Sal a disfrutar del aire fresco!';
  }

  @override
  String get favCold3 =>
      '¡Por fin frío de verdad! Ponte el gorro y sal a pasear.';

  @override
  String get favCold4 =>
      'Hoy hace auténtico frío de invierno. Después, ¡una taza de té sabe aún mejor!';

  @override
  String get favSunCold1 => 'Frío y sol hoy, ¡un precioso día de invierno!';

  @override
  String get favSunCold2 => 'Sol y frío todo el día, ¡dos favoritos a la vez!';

  @override
  String favSunCold3(int degrees) {
    return 'Brilla el sol y hace hasta $degrees grados bajo cero. ¡Abrígate y disfruta!';
  }

  @override
  String get favSunWarmth1 => 'Qué maravilla, ¡sol y calor todo el día!';

  @override
  String get favSunWarmth2 => 'Calor y sol hoy, ¡un precioso día de verano!';

  @override
  String favSunWarmth3(int degrees) {
    return 'Sol de la mañana a la noche y hasta $degrees°, ¡dos favoritos a la vez!';
  }

  @override
  String get favSnow1 =>
      'Por fin mucha nieve, ¡perfecta para hacer ángeles y tirarse en trineo!';

  @override
  String favSnow2(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'Esta noche nieva, así que ¡mañana te despertarás en un precioso paisaje invernal!',
      'night': 'De madrugada nieva, así que ¡mañana te despertarás en un precioso paisaje invernal!',
      'both': 'Nieva toda la noche, así que ¡mañana te despertarás en un precioso paisaje invernal!',
      'other': '¡Mañana te despertarás en un precioso paisaje invernal!',
    });
    return '$_temp0';
  }

  @override
  String get favSnow3 => 'Ponte los guantes, hoy va a nevar de lo lindo.';

  @override
  String get favRain1 => 'Hoy hace tu tiempo favorito, ¡lluvia todo el día!';

  @override
  String get favRain2 => 'Qué bien, ¡hoy llueve de verdad!';

  @override
  String get favRain3 =>
      'Lluvia en la ventana todo el día, como a ti te gusta.';

  @override
  String get favRain4 =>
      'Saca las botas de agua, ¡hoy habrá charcos estupendos para saltar!';

  @override
  String get favWind1 => '¡Por fin sopla hoy el viento con fuerza!';

  @override
  String get favWind2 =>
      'El viento empieza a soplar fuerte, ¡como a ti te gusta!';

  @override
  String get favWind3 =>
      'Sujeta bien el gorro, ¡hoy por fin aúlla el viento en las esquinas!';

  @override
  String get favWind4 => '¡Menudo viento hoy! Se disfruta mejor desde dentro.';

  @override
  String favThunder1(String when) {
    String _temp0 = intl.Intl.selectLogic(when, {
      'evening': 'esta noche',
      'other': 'hoy',
    });
    return 'Truenos y relámpagos, ¡un espectáculo maravilloso $_temp0!';
  }

  @override
  String get favThunder2 =>
      '¡Tormenta esta noche! Siéntate junto a la ventana y disfruta del espectáculo de luces.';

  @override
  String get favThunder3 => 'Se acerca una tormenta, como a ti te gusta.';

  @override
  String get favThunder4 =>
      'Truenos y relámpagos hoy. El mejor sitio es dentro, junto a la ventana.';
}
