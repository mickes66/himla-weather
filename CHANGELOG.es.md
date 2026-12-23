# Cambios

<!-- Versión en español de CHANGELOG.md, que se muestra en "Novedades" de
     la app cuando está en español. Empieza con la versión en la que llegó
     el español (después de 2.0.4). Cada versión nueva va en todos los
     archivos de idioma; app/test/changelog_test.dart lo comprueba. -->

## 2.1.1 (2026-12-23)

**Novedades**

- **¡Himla Tiempo ya está en Google Play! 🎉** Ahora cualquiera puede
  descargar la app allí.

- **¡Muchas gracias a todos los que la habéis probado!** Habéis encontrado
  errores, compartido ideas y mejorado muchísimo la app. Si la probabas en
  Google Play, ahora la recibes desde allí como siempre, sin hacer nada.

- **Valora la app:** en la versión de Google Play está en la página de
  información, por si quieres escribir una reseña. Comentarios, en el
  menú, era para la prueba y ya no está en esa versión. Ayuda y soporte
  sigue en el menú.

**Corregido**

- **El paraguas, solo cuando hace falta:** la app podía recomendar el
  paraguas para mañana por unas gotas poco probables. Ahora la lluvia tiene
  que ser probable o lo bastante fuerte como para notarse.

- **"Puede caer" cuando la lluvia es incierta:** si la probabilidad es baja
  y solo se trata de unas gotas, el resumen dice ahora que puede caer algo
  de lluvia o nieve, no que llegará.

## 2.1.0 (2026-12-20)

**Novedades**

- **Tiempo favorito:** ¿te gusta la nieve, el sol, la lluvia o quizá las
  tormentas? En Ajustes → Tiempo favorito puedes marcar con un corazón el
  tiempo que te gusta. Cuando llegue, verás a veces una línea propia en la
  pantalla principal, con un pequeño dibujo, por ejemplo "Ponte los
  guantes, hoy va a nevar de lo lindo." Hay siete tipos de tiempo para
  elegir. La línea sale siempre la primera vez en mucho tiempo y después
  con menos frecuencia, y nunca con un aviso naranja o rojo. Tus
  elecciones se quedan en el teléfono y nunca se envían a ningún sitio.

- **Comparte la app:** con Comparte la app, en el menú, puedes enviar un
  texto corto y la dirección del sitio web a la persona que elijas.

**Corregido**

- **Las últimas horas del día, a la izquierda:** cuando solo quedan unas
  pocas horas del día, ya no empiezan en el centro de la lista.

- **La última fila se ve de nuevo:** con los tres botones en la parte
  inferior del teléfono, la última fila podía quedar detrás de ellos, por
  ejemplo en el viento hora por hora. Ahora todos los recuadros y páginas
  terminan por encima de los botones.

## 2.0.7 (2026-12-15)

**Novedades**

- **Estado de las carreteras en Finlandia, Dinamarca y Noruega:** el
  estado de las carreteras y sus estaciones meteorológicas llegan ahora
  también a Finlandia (Fintraffic), Dinamarca (Vejdirektoratet) y Noruega
  (Statens vegvesen). En Dinamarca y Noruega algunas estaciones dicen
  ellas mismas si hay hielo, nieve o nieve fundente en la calzada, y
  entonces aparece en el recuadro. El recuadro muestra la fuente abajo. Tu
  ubicación se redondea como antes y solo va al servidor propio de la app.
  Las autoridades de carreteras nunca saben dónde estás.

- **Nieve, no lluvia:** cuando el radar veía nieve que el pronóstico no
  tenía, a veces se contaba como lluvia, y la app podía recomendar el
  paraguas bajo cero. Ahora decide la temperatura. El resumen también
  dice cuándo vuelve la nieve o la lluvia tras una pausa corta, y la
  temperatura en la barra de estado muestra la nevada que ve el radar. El
  recuadro del radar y el aviso de lluvia también dicen cuándo vuelve
  tras la pausa.

- **Más consejos de invierno:** cuando nieva, los consejos cambian de un
  día a otro, con bufanda y manoplas cuando la nieve dura varias horas.
  Si se esperan unos diez centímetros de nieve o más con frío, la app te
  recuerda las botas.

- **Widgets sin fondo:** en Widgets → Fondo ahora está Sin fondo, solo
  texto e iconos directamente sobre el fondo de pantalla. El texto es
  claro, u oscuro con el tema Claro. Las opciones se llaman ahora Opaco,
  Casi opaco, Transparente y Sin fondo, de más a menos cubriente.

**Corregido**

- **El mismo aviso una vez:** cuando un servicio meteorológico divide un
  aviso en uno por día, como hace FMI en Finlandia, ahora es un solo
  recuadro y una sola notificación. El recuadro dice cuándo está vigente y
  cuándo vuelve tras una pausa, y Leer más muestra cada día con su zona.

- **El widget Mediano con días cabe:** en algunos teléfonos el segundo día
  se cortaba abajo, y en otros las horas desaparecían aunque habrían
  cabido. Ahora el widget muestra lo que cabe entero. Si falta espacio,
  los iconos se hacen más pequeños, y luego muestra las horas y mañana.

- **El widget Grande muestra más días:** el widget reservaba más espacio
  por día del que necesita, y quedaba espacio vacío encima y debajo del
  contenido. Ahora mide la altura con el tamaño de texto del teléfono, y
  caben más días en el mismo espacio.

- **El widget Pequeño no corta las horas:** en algunos teléfonos las
  temperaturas bajo las horas se cortaban abajo. Ahora las horas solo se
  muestran cuando caben enteras, con iconos más pequeños si falta espacio.
  La temperatura grande se reduce en vez de cortarse, así que una
  temperatura bajo cero de dos cifras siempre se ve entera.

- **La barra de estado como la app:** cuando el radar no veía caer nada,
  la temperatura en la barra de estado podía decir igualmente Llovizna
  según la previsión, mientras la app decía Cubierto. Ahora sigue al radar
  en ambos sentidos, como la app. Los medios grados también se redondean
  como en la app, así que la barra de estado, los widgets y la notificación
  del día dicen −5° y no −4° cuando hace −4,5°.

- **La barra de estado y el frío:** los iconos de la barra de estado
  podían volverse oscuros sobre un cielo oscuro después de la página
  Lugares, y con temperaturas bajo cero de dos cifras el signo de grado
  quedaba en su propia línea en la lista de días. Ambas cosas están
  corregidas.

- **Botón del menú:** el desenfoque detrás del botón del menú desaparecía
  un momento cuando la lista rebotaba arriba. Ahora se queda.

## 2.0.6 (2026-12-11)

- **Ordena la pantalla principal a tu gusto:** en Ajustes → Pantalla
  principal puedes mover los recuadros que hay debajo de Próximos días
  (viento, UV, sol y luna, precipitación …) y ocultar los que no quieras
  ver. Una pulsación larga en un recuadro te lleva allí. Los recuadros se
  colocan solos de dos en dos, y los avisos meteorológicos, el radar de
  lluvia y el estado de la carretera siguen apareciendo arriba cuando
  hacen falta.

- **Calendario del sol y la luna:** toca la casilla Sol y luna para ver
  la salida y la puesta del sol día a día, con la duración del día y las
  fases de la luna. Toca dos veces para volver a hoy.

- **La temperatura en la barra de estado:** en Notificaciones puedes
  activar la temperatura junto al reloj. Aparece como una notificación
  silenciosa que se queda y se actualiza cada hora. Viene desactivada.

- **Un muñeco de nieve en invierno:** en invierno, un muñeco de nieve
  con sombrero negro y bufanda está sobre la nieve, abajo del todo. De
  vez en cuando parpadea, y la bufanda ondea al viento. Aparece cuando
  Figuras de temporada está activado en los ajustes.

- **Corregido para lugares del extremo norte:** el día en que empieza la
  noche polar o el sol de medianoche, la app no podía calcular las horas
  del sol en algunos lugares, por ejemplo en Kiruna el 11 de diciembre. La
  pantalla principal se quedaba entonces en un área gris en lugar del
  tiempo. Ahora ese día cuenta como el primer día de noche polar o de sol
  de medianoche.

## 2.0.5 (2026-12-09)

- **Español (en pruebas):** la app ya está disponible en español, con las
  palabras del tiempo tal como las escribe AEMET. Nadie con el español
  como lengua materna la ha revisado todavía, así que si algo suena raro,
  dínoslo.
