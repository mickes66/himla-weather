# Changes

<!-- English version of CHANGELOG.md, shown in the app's "What's new" when
     the app is in English. Starts with the version after 1.5.1-alpha (the
     app was Swedish only before). Every new version goes in both files;
     app/test/changelog_test.dart checks it. -->

## 2.1.1 (2026-12-23)

**New**

- **Himla Weather is now on Google Play! 🎉** Now everyone can get the app
  there.

- **A big thank you to everyone who has tested!** You found bugs, shared
  ideas and made the app so much better. If you tested on Google Play, you
  now get the app from there as usual, without doing anything.

- **Rate the app:** the Google Play version has it on the About page, if
  you'd like to write a review. Feedback in the menu was there for the
  test and is gone from that version. Help and support is still in the
  menu.

**Fixed**

- **The umbrella only when you need it:** the app could suggest an umbrella
  for tomorrow because of a few drops that were hardly likely. Now the rain
  has to be likely or heavy enough to notice.

- **"May arrive" when the rain is uncertain:** when the chance is small and
  it's only about a few drops, the summary now says that a little rain or
  snow may arrive, not that it will.

## 2.1.0 (2026-12-20)

**New**

- **Favourite weather:** do you enjoy snow, sunshine, rain or perhaps
  thunder? Under Settings → Favourite weather you can give a heart to the
  weather you enjoy. When your weather comes, you'll sometimes get a line
  of your own on the main screen, with a small drawing, such as "Mittens
  on, there's plenty of snow coming today." There are seven kinds of
  weather to choose from. The line always comes the first time in a long
  while and then less often, and never with an orange or red warning. Your
  choices stay on the phone and are never sent anywhere.

- **Share the app:** with Share the app in the menu you can send a short
  text and the website address to the person you choose.

**Fixed**

- **Today's last hours on the left:** when only a few hours of the day are
  left, they no longer start in the middle of the list.

- **The last row is visible again:** with the three navigation buttons at
  the bottom of the phone, the last row could end up behind them, for
  example in the wind hour by hour. Now every sheet and page ends above
  the buttons.

## 2.0.7 (2026-12-15)

**New**

- **Road weather in Finland, Denmark and Norway:** road conditions and
  road weather stations now also cover Finland (Fintraffic), Denmark
  (Danish Road Directorate) and Norway (Norwegian Public Roads
  Administration). In Denmark and Norway some stations report themselves
  whether there is ice, snow or slush on the road, and the tile then says
  so. The tile shows the source at the bottom. Your location is rounded as
  before and goes only to the app's own server. The road authorities never
  learn where you are.

- **Snow, not rain:** when the radar saw snow that the forecast didn't
  have, it was sometimes counted as rain, and the app could suggest an
  umbrella below freezing. Now the temperature decides. The summary also
  says when snow or rain comes back after a short break, and the
  temperature in the status bar shows the snowfall the radar sees. The
  radar tile and the rain notification also say when more is coming
  after the break.

- **More winter tips:** when it snows, the tips vary from day to day,
  with a scarf and mittens when the snow keeps falling for hours. When
  about ten centimetres of snow or more is expected in the cold, the app
  reminds you of the boots.

- **Widgets without a background:** under Widgets → Background there is
  now None, only text and icons right on the wallpaper. The text is light,
  or dark with the Light theme. The choices are now called Solid, Mostly
  solid, See-through and None, from most to least covering.

**Fixed**

- **Same warning once:** when a weather service splits a warning into one
  per day, as FMI does in Finland, it is now one tile and one
  notification. The tile says when it applies and when it returns after a
  break, and Read more shows each day with its area.

- **The Medium with days widget fits:** on some phones the second day was
  cut off at the bottom, and on others the hours disappeared even though
  they would have fit. Now the widget shows what fits completely. When
  space is tight the icons get smaller, and then it shows the hours and
  tomorrow.

- **Large widget shows more days:** the widget allowed more room per day
  than it needs, which left empty space above and below the content. Now
  it measures the height in the phone's text size, and more days fit in
  the same space.

- **Small widget doesn't cut off the hours:** on some phones the
  temperatures under the hours were cut off at the bottom. Now the hours
  only show when they fit completely, with smaller icons when space is
  tight. The big temperature shrinks instead of being cut off, so a
  two-digit temperature below zero always shows in full.

- **Status bar like the app:** when the radar saw nothing falling, the
  temperature in the status bar could still say Drizzle from the forecast
  while the app said Overcast. Now it follows the radar both ways, like the
  app. Half degrees are also rounded as in the app, so the status bar, the
  widgets and the daily notification say −5° rather than −4° at −4.5°.

- **Status bar and the cold:** the status bar icons could turn dark over a
  dark sky after the Places page, and with double-digit minus degrees the
  degree sign ended up on a line of its own in the day list. Both are
  fixed.

- **Menu button:** the blur behind the menu button disappeared for a
  moment when the list bounced at the top. Now it stays.

## 2.0.6 (2026-12-11)

- **Arrange the main screen your way:** under Settings → Main screen
  you can move the tiles below Coming days (wind, UV, sun and moon,
  precipitation …) and hide the ones you don't want to see. A long press
  on a tile takes you there. The tiles arrange themselves two by two, and
  weather warnings, rain radar and road conditions still appear at the
  top when needed.

- **A calendar for the sun and moon:** tap the Sun and moon tile to see
  sunrise and sunset day by day, with the length of the day and the
  phases of the moon. Double-tap to get back to today.

- **The temperature in the status bar:** under Notifications you can
  turn on the temperature next to the clock. It shows as a silent
  notification that stays and updates every hour. It is off by default.

- **A snowman in winter:** in winter a snowman with a black hat and a
  scarf stands on the snowdrift at the bottom. Now and then it blinks,
  and its scarf flutters in the wind. It shows when Seasonal figures is
  on in the settings.

- **Fixed for places in the far north:** on the day the polar night or the
  midnight sun begins, the app could not work out the sun's times in some
  places, for example in Kiruna on 11 December. The main screen then
  turned into a grey area instead of the weather. Now that day counts as
  the first day of polar night or midnight sun.

## 2.0.5 (2026-12-09)

- **Spanish (on trial):** the app is now available in Spanish, with the
  weather words as Spain's weather service AEMET writes them. No native
  speaker has reviewed it yet, so please tell us if something sounds
  wrong.

## 2.0.4 (2026-12-06)

- **Feedback for testers on Google Play:** during Google's test the
  version from Google Play also has Feedback in the menu, so you can tell
  us what you think, bugs you found or ideas straight from the app. The text and the app's version
  number are emailed through the app's server to the app's maker. Nothing
  else is sent, neither location nor name.

## 2.0.3 (2026-12-04)

- **No longer closes when location is denied:** if you had said no to
  location, the app asked for it again and again, and on some phones,
  such as Samsung, it closed after a few seconds. Now it asks at most
  once each time it starts, and the first start no longer shows the
  question twice. If you want to give the app your location later, you
  can do it in the phone's settings for the app.

## 2.0.2 (2026-12-03)

- **Clearer when location is off:** below "Location is off on your
  phone" it now says "Tap here to turn location on", so you can see that
  the line can be tapped.

## 2.0.1 (2026-12-02)

- **Says when location is off:** when Location is switched off on the
  phone, the app now says "Location is off on your phone" instead of "No
  position", and tapping the line opens the phone's location settings.

- **Your last place instead of Eskilstuna:** after a restart, or when the
  phone can't find a position (for example with only GPS indoors), the
  app switched to Eskilstuna. Now it shows the place where it last found
  you, with "No position, showing …", and switches as soon as the phone
  gives a new one. It is the same rounded place (about a kilometre) that
  the app already keeps on the phone for the notifications; nothing new
  leaves the phone.

- **No longer stuck when location acts up:** if the phone's location
  service gave an error, the app could stay on "Finding your location…"
  or close right after asking for location. Now it behaves as when there
  is no position.

- **Today's weather tidies up:** the morning notification stayed next to
  the afternoon and evening ones until you removed it. Now the new one
  replaces the earlier ones, and none stays longer than twelve hours.

- **The weather on the lock screen:** the rain alert, weather warnings
  and Today's weather are shown in full on the lock screen, also when the
  phone hides sensitive content. If you don't want notifications on the
  lock screen at all, turn them off in the phone's settings.

- **Notifications right after a restart:** the rain alert and Today's
  weather started only a while after the phone was restarted, on some
  phones not until the app was opened. Now they are set as soon as the
  phone is unlocked.

- **A shorter what's new box:** after an update the box shows only the
  headings. Read more shows the whole text, and everything is still under
  About Himla Weather → What's new.

## 2.0.0 (2026-12-01)

The first public version. New since 1.9.5-alpha:

- **The umbrella tip follows the rain radar:** the summary could say it was
  grey but dry and still add "An umbrella will be good company today."
  when only the models had a little rain in the next few hours and the
  radar (outside the Nordics the 15-minute forecast) was dry. Now the tip
  uses the same hours as the hourly row.

- **Times when switching between places:** switching from a place in
  another time zone (London, New York) to, say, Munich could give the
  warning and the rain radar there the previous place's time, such as "In
  effect now until tomorrow 05:00" instead of 20:00 until 11:00 the next
  morning. Now the app remembers the places' time zones and switches
  clock at once, and anything already fetched with the wrong clock is
  redone.

- **Rain in the right hour:** further ahead in the hourly row and the
  parts of the day, rain, snow, thunder and gusts showed up an hour late.
  Open-Meteo gives them for the hour that has just ended, but the app showed
  them for the hour that begins. Now they are in the hour they belong to,
  also in the widgets and in Today's weather.

- **Rain radar across much of Europe:** outside the Nordics the app only
  showed the forecast's rain right now. Now it also reads EUMETNET's OPERA
  radar image, in the countries where it was right more often than the
  forecast in a two-week comparison with 528 airports in November (among
  them the UK, Germany, France, Spain and Poland). When the radar shows
  rain, the app says rain; when it sees nothing at all and it is warmer
  than +2 °C, it says dry; otherwise the forecast decides as before. The
  phone fetches the radar image directly from EUMETNET, which only sees
  which part of Europe it is for (a square of about 1,000 km), not where
  you are.

- **The right place when network location doesn't answer:** on phones
  where location is switched on but gives no position (for example
  without a SIM card) the app showed the last known place, which could
  be hours old. Now the app asks the GPS after a while, while the
  weather is already showing. The position stays on the phone as
  before.

- **The sentence under the weather when the sky changes:** when it said
  "Cloudy" but would clear in a couple of hours, the sentence could say
  "Dry and starry.". Now it says both, for example "Cloudy now, but dry
  and starry this evening around 22:00." (and the other way round when
  it clouds over).

- **Sun on clear winter afternoons:** in the days further ahead, split
  into morning, afternoon, evening and night, the afternoon showed a
  moon when the sun set before 15:00, although it was light for half the
  afternoon. Now morning and afternoon show a sun if the sun is up at
  some point during them. The evening still shows a sun only if the sun
  is up until 21:00.

- **The menu on short screens:** on a foldable like the Pixel Fold, or a
  phone turned sideways, the menu didn't fit and the last rows (such as
  About Himla Weather) couldn't be reached. Now the menu takes the height
  it needs and scrolls when the screen is still too short.

- **The largest text size:** with the phone's text at 200% on a smaller
  phone the hour strip overflowed, the days' low temperature was cut off
  and words broke in the middle. Now the hour strip and the days grow up
  to 130% and make room for the text, the tiles on the main screen stand
  one below the other instead of two by two, the wind dial grows with the
  text, and a word that doesn't fit shrinks a little instead of breaking.
  The welcome card fades out at the bottom when there's more to scroll
  to.

- **First start looks for your location:** without a saved forecast the
  app showed the weather in Eskilstuna until the phone had found itself,
  also for someone in Umeå or London. Now it says "Finding your location…"
  until there is a position; only if the phone gives none at all is
  Eskilstuna shown as before. The position stays on the phone as before.

- **The place search says when it couldn't connect:** without a
  connection, or when the service didn't answer, it said "No place found
  with that name", as if the place didn't exist. Now it says the search
  didn't work, with a button to try again.

- **Smaller things:** "Aarhus removed / Undo" disappears after a few
  seconds and doesn't follow you to other screens, and is easier to see in
  dark mode. The screen reader says the same chance of rain as the screen
  (it said 86 percent where the screen said 90%). Wind hour by hour shows
  the unit. The choices in Settings and Notifications, the place name at
  the top and the buttons at the bottom are easier to hit (at least
  48 dp), and the switches for the daily weather have names for the screen
  reader.

- **Polar night and more small things from the test round:** in the
  polar night (for example Tromsø in December) the days in the list got a
  sun icon and the UV tile a peak hour although the sun doesn't rise; now
  a moon and "no sun to speak of". Switching to a saved place far away no
  longer shows the previous place's weather under the new name while the
  new one loads. The screen reader says "1 degree" instead of "1
  degrees", and times read "04:00" everywhere.

## 1.9.5-alpha (2026-11-26)

- **Clouds right now with satellite:** the ceilometer at SMHI's station
  doesn't see a thick cloud deck high up, so the app could say partly
  cloudy under a completely grey sky. Now the app also looks at the
  satellite's infrared image (EUMETSAT, once an hour): if the cloud tops
  are ice-cold, the station's gaps can't make the sky clearer than the
  forecast. The app's server asks for a square of about 10 km, so
  EUMETSAT only gets a rough square, not your location.
- **Notifications have their own menu item:** the settings had grown
  long, so everything about notifications is now under Notifications,
  between Places and Settings.
- **Follow along doesn't jump to an old place:** if the phone got a
  position on the road but had no connection, the widget could move
  there hours later, when you were already home. Now the widget only
  moves to a place that is at most two hours old; otherwise it stays put
  until the phone knows where it is. The app only stores when the
  position was taken, on the phone, and sends nothing more than before.

## 1.9.4-alpha (2026-11-25)

- **More accurate chance of rain and snow:** the percentage has been
  recalculated from two years of SMHI measurements, so that it matches
  how often it actually rains or snows. The numbers are often lower than before:
  when the app says 30 %, it rains or snows about one time in three. In our
  one-month comparison, the chance was more accurate than both
  SMHI's and Yr's.
- **Rain alert on time even when the phone lies still:** Android pauses
  the app's checks when the phone has been left untouched for a while,
  sometimes for over an hour, so the alert could come too late. The app
  now wakes the phone every 10–15 minutes to look at the radar (not
  during Quiet at night, and only when Rain alert or Rain stopping soon
  is on). When the radar sees rain coming, the app looks every time,
  even if the forecast says dry.
- **Widgets keep up faster when you travel:** with Follow along in the
  background, the wake-up above also reads the location, and when you
  have moved a couple of kilometres the widgets get the forecast and
  place name for the new place right away, instead of when Android lets
  the app's check run. The alarm then runs even if the notifications
  are off. The location leaves the phone just as before: rounded to
  about a kilometre, and only when you have moved.
- **Location from other apps:** with Follow along in the background,
  the app also gets the positions another app has already found, such
  as the map or another weather app's widget. It costs no extra energy
  and arrives without waiting for the app's own checks (Android lets
  them through a few times an hour). The same rounding applies, and
  nothing leaves the phone until you have moved a couple of kilometres.
- **Widgets no longer go blank:** if the phone stopped the app while it
  was saving the weather, for example with little battery left, the
  widgets could get stuck on "Open the app" until the app was opened.
  Now the old weather stays whole until the new one is saved, and if it
  is missing anyway the widgets fetch a new forecast themselves. The
  location is stored only on the phone, as before.
- **Light snow the radar misses:** when a little snow or rain falls from
  low clouds the radar often doesn't see it, and the app said "Grey but
  dry". Now the app also looks at the nearest SMHI station's weather
  code (within 15 km): if it says something is falling, the app shows
  about 30 % for this hour and the next and says, for example, "Light
  snow nearby". The app fetches all stations' codes at once and picks
  the nearest on the phone, so your location is not sent to SMHI. Sweden
  only.

## 1.9.3-alpha (2026-11-23)

- **Follow along in the background** (Settings → Location, off by
  default): the widgets, rain alerts, warnings and daily weather are for
  where you are, even when the app is closed. The app then reads your
  location about every 15 minutes, rounded to about a kilometre, and only
  changes place once you have moved a couple of kilometres. Android asks
  whether the app may use your location all the time; the (i) button next
  to it explains what leaves the phone.
- **Weather warnings all over Europe:** outside the Nordics the app now
  shows the warnings from the country's weather service where you are
  (via MeteoAlarm, in Germany from DWD), with the type in your language
  and the service's own text, usually in English. Warnings for shipping
  are left out. Czechia comes later.
- **The winter's first ice day** and the other "firsts" (frost night,
  snow, summer day …) come only once a season, even when the forecast and
  the measurement afterwards don't agree on the day.
- **Wind at night:** if it is only windy in the middle of the night, the
  tip says "hold on to your hat if you're out then", since most people
  are asleep. If it is also windy while people are awake, the tip names
  that time.
- **Early morning:** in Swedish, Norwegian, Danish and Finnish, times
  from 6 to 8 now say "early tomorrow" rather than "tomorrow forenoon".
  English already said "tomorrow morning".
- **The welcome page** explains why the app asks for precise location:
  it stays on your phone and is rounded to about a kilometre for your
  privacy, so the servers only get an approximate, anonymous location.

## 1.9.2-alpha (2026-11-22)

- **Keeps up on the road:** the app now asks for precise location, so it
  keeps up when you are driving, for example, and shows the towns you
  pass. The precise location is only used inside the phone. It is
  rounded to about a kilometre straight away for the user's privacy, and
  what is sent to the servers is still an approximate and anonymous
  location, just as before. While the app is open it checks where you
  are every two minutes. If you keep approximate location, Android only
  gives a new position every ten minutes, and the place name can fall
  behind in a car.

## 1.9.1-alpha (2026-11-20)

- **Place name:** the app no longer shows small districts that were
  often the neighbouring one (the phone's location is approximate, to a
  couple of kilometres). In Gothenburg, Stockholm and Malmö it shows the
  city area, for example Hisingen, Södermalm or North Malmö, and
  elsewhere the town or village. The names now come from OpenStreetMap
  on all phones.
- **Snow around zero:** wet snow no longer gives the umbrella tip. In
  mild snow you get the beanie tip instead.
- **A break after rain or snow:** when the nearest SMHI station has just
  measured precipitation but the radar is dry, the app no longer says
  it's dry. It says there's a break, but a few drops or flakes may still
  fall.

## 1.9.0-alpha (2026-11-16)

- **Clouds right now:** when the nearest weather station says overcast
  but the forecasts say clear, the station now counts for less. A year
  of satellite data showed the sun was often shining at those times, so
  the app shows Overcast in sunshine less often.
- **Holidays by country:** the holidays now follow the country you're
  in, not the language. Norway, Denmark and Finland get their own days
  (17 May, Constitution Day, Finland's Independence Day, Vappu, St John's
  Eve and more) and the right dates for Mother's Day and Father's Day. In
  other countries you get Christmas, Easter and New Year, and summer and
  winter time follow the place's time zone.
  Under Holidays in Settings you can add more countries and turn off the
  theme days.
- **Tyre rules by country:** the tyre reminder and the tyre tips follow
  the rules where you are: Sweden, Norway (Northern Norway separately),
  Denmark and Finland. In other countries the frost tyre tip comes
  without the rules.
- **Clouds right now on time:** SMHI's new measurement is fetched as
  soon as it arrives, and the sentence at the top uses the same clouds
  as the tile. Before, it could say Clear under an overcast sky.
- **At the bottom of the start screen:** Read more about Himla Weather
  and Buy a coffee, for those who want to support the app.
- **Weather warnings:** Denmark (DMI) is now included in the texts about
  the warnings.

## 1.8.3-alpha (2026-11-14)

- **Today's weather arrives even when the phone saves battery:** on some
  phones (Sony among them, with battery saving on) the notification
  could be hours late or not arrive at all. Now the app fetches the
  weather right when it is time. If the network does not answer it tries
  again after ten minutes, and in the end the notification is made from
  the most recently fetched forecast.
- **Notifications may be late:** when the phone saves battery on the
  app, that line shows at the top of Notifications in Settings. Tap it
  and set the app's battery usage to Unrestricted, and the notifications
  arrive on time.
- **No extra notification after a short shower:** when the rain alert
  has already said how long the rain lasts ("lasts about 25 min"), no
  notification about it ending soon follows. If the rain drags on, it
  still comes.
- **The morning summary:** when the rain only arrives in the evening or
  at night it now says, for example, "Dry all day, but rain arrives
  tonight around 5." instead of "Dry for the next few hours". The tip
  about the umbrella for tomorrow only shows in the evening.

## 1.8.2-alpha (2026-11-10)

- **Widgets draw correctly when they change size:** on some phones
  (Sony among them) the hour row and the wind could disappear from Medium
  with days, and other widgets could be cut off at the bottom, after the
  widget was resized or added again. That is fixed. Small only shows
  hours when it is tall enough, the millimetre row under the hours only
  shows when it rains, and Slim row is one row tall in Sony's widget
  list too. When Medium is too low for the hour row (as in Sony's
  denser 5×8 grid) it is drawn tighter without the wind line, or without
  the hours, instead of cutting off the temperatures.
- **Widgets turn dark at sunset** (and light at sunrise) with the
  Follows the day theme. Before, the switch only came at their next
  update, up to an hour later.
- **Narrow widgets:** the day rows in Medium with days and Large fit
  even when the widget is narrow (the low and high temperatures were
  squeezed together), and Small shrinks the temperature so the degree
  sign shows.
- **Place name on phones without Google** (for example LineageOS with
  microG): the app could get stuck on "Your location". It now takes the
  name from OpenStreetMap when the phone's own service doesn't answer.

## 1.8.1-alpha (2026-11-09)

- **Weather warnings in Norway and Finland:** warnings from the Norwegian
  Meteorological Institute (MET Norway) and the Finnish Meteorological
  Institute (FMI) are now shown just like SMHI's, in the box and as a
  notification. The text is in your language when the weather service has
  it, otherwise in English; the headline is always in your language. The
  source is shown below the warning.
- **Notifications no longer go missing:** on newer Android (15 and 16),
  rain and warning notifications could be missing for hours because the
  background check got no network. This is fixed.
- **Lighter in the background:** when the forecast is dry, the app looks at
  the rain radar once an hour instead of every 15 minutes, and at night
  (00–05) every 90 minutes. This saves battery and data. When it rains, or
  rain is on its way, it checks as before.
- **The reminder about a new version** now appears every time you open the
  app until you have updated, not just once a day (but not again within
  half an hour if you tapped Later).

## 1.8.0-alpha (2026-11-08)

- **Finnish (on trial):** the app is now available in Finnish, with the
  weather words as the Finnish Meteorological Institute (FMI) writes
  them. No native speaker has reviewed it yet, so please say so under
  Feedback if something sounds wrong.
- **Clearer wind arrow:** the arrow on the wind dial now has a short shaft
  and the same shape as the arrows in the hourly row, so it is easier to
  see which way the wind blows.
- **Widget pictures in your language:** the example pictures under Widgets
  and in the phone's widget list were in Swedish in every language. Now
  they follow the language.
- **The weekday fits in Large:** with larger text on the phone, or a long
  name like "Wednesday", the column gets wider instead of cutting the
  name off.
- **The weather word isn't cut off:** words like "Partly cloudy" on the
  day rows in Large and Medium with days could be cut off with "…". Now
  the temperature bar gets a little shorter so the whole word fits, and if
  it still doesn't fit, no word is shown.
- **The temperatures show in the widget:** if the weather word and today's
  high and low don't fit on one line in Medium and Large, only the
  temperatures are shown. Before, the line was cut so that the
  temperatures disappeared.
- **Larger text fits:** with larger text on the phone, some headings (like
  "Precipitation") and the heading of the About page were cut off. Now
  they shrink a little instead, and the welcome pages can be scrolled.
- **Notifications change language right away:** in the phone's
  notification settings, the app's notifications now follow the app's
  language as soon as you change it, not only after the next
  notification.
- **Please try the widgets:** put them on your home screen and say so under
  Feedback if some text doesn't fit or looks odd in your language.

## 1.7.0-alpha (2026-11-08)

- **Clouds right now are more accurate:** on an overcast day the app could
  say "Partly cloudy" with a sun, because the weather models often miss
  low cloud. Now the reading from the nearest weather station within
  50 km is weighed in: SMHI in Sweden, DMI in Denmark, FMI in Finland and
  MET in Norway (there only near Oslo, Bergen and Andøya). Applies to the
  current hour, in the app and in the widgets.
- **Norwegian and Danish:** the app is now available in Norwegian (Bokmål)
  and Danish, with the weather words as Yr and DMI write them. The first
  time, the language is picked from the phone; after that you change it
  under Settings → Language (the "Same as phone" choice is gone).
- **Fresher weather when you open the app:** the forecast is fetched in
  the background about once an hour (if you have used the app in the past
  week), and *Updating…* shows as soon as the app opens. Before, weather
  several hours old could stay on screen for a while. If fetching fails,
  the app tries again after 15 seconds.
- **Shorter road condition lines:** the Swedish Transport
  Administration's "Difficult (risk)" no longer comes before the reason
  on every stretch ("Risk of slippery roads · since 19:20"). Without a
  reason it says "Risk of difficult road conditions", and very difficult
  conditions always show.
- **No star in the moon:** stars behind the moon shone through its dark
  part.
- **More reliable rain notifications:** when the phone has just woken up
  and the network is not quite ready, the background check tries again
  after 8 seconds and then within a minute or so, instead of missing the
  rain radar that time.

## 1.6.1-alpha (2026-11-03)

- **A new app, reinstall once:** ahead of the public release the app has
  a new app id and its own signing key. The new version therefore ends up
  next to the old one. Places, settings and widgets have been reset. Open
  the new one and tap *Remove the old one*; then add your places and
  widgets again.
- **Pollen for the days ahead:** tap the pollen tile for today and the
  next two days, each type with its level.
- **Welcome:** the first time the app starts, three pages show what the
  app is, how to use it and why the phone asks about location and
  notifications. Still there under About → Welcome.
- **The slippery-roads tile shows every stretch:** if there are more
  than three, tap the tile to see them all. Stretches from the place
  you're in are written from it ("Eskilstuna – Strängnäs", not
  "Strängnäs – Eskilstuna") and come first. Each stretch shows since
  when Trafikverket has reported it, and an old "risk of slippery roads"
  is hidden when the road surfaces around you are at least +3° and dry.
- **The tyre tip says when:** "Sub-zero temperatures Friday morning" or
  "Friday evening", matching the row in the day list. When the day list
  shows 0° it says "Possible sub-zero temperatures".
- **My location keeps up:** the app now asks the phone for a new
  position when it opens and when you come back to it. Before, it could
  show the weather where the phone last knew it was, sometimes days old.
  The place name is no longer just the county ("Södermanland County")
  when the phone's address service has no town, and villages get their
  own name ("Ärla", not "Eskilstuna").
- **The morning notification comes even after the phone has been in
  deep sleep:** the app now waits for the network and tries again
  instead of giving up.

## 1.6.0-alpha (2026-11-02)

- **English:** the app, the notifications and the widgets are now in
  English (Himla Weather). The app follows the phone's language; if the
  app doesn't have your phone's language, you get English (Swedish for
  Norwegian and Danish). Change it under Settings → Language.
  Norwegian, Danish and Finnish are planned for later.
- **12 or 24 hours:** in English the clock follows the phone's setting,
  or your choice under Settings → Clock.
- **Place names in the app's language:** "Gothenburg" in English, also
  when searching under Places.
- **The summary doesn't repeat itself:** when the first sentence already
  says the rain arrives this evening, the tip after it doesn't say it
  again.
- **Mittens instead of an umbrella** when snow is the only thing falling,
  even if only for an hour.
- **The hourly strip follows the rain radar:** the next few hours show
  the radar's rain, so the strip doesn't say 100 % rain when the text
  says dry.
- **Each day's rain counts the daytime (06–20):** rain while you sleep
  doesn't make the day wet. "Today" only counts the time that's left, so
  last night's rain doesn't show when the rest of the day is dry.
- **The right sky in the text:** a cloudy afternoon no longer becomes
  "Sunny and dry" just because the evening clears; by day only the hours
  before dark count.
- **mph:** the wind can be shown in mph (Settings → Wind). Today's
  weather now also follows the chosen unit.
- **Road conditions** from the Swedish Transport Administration in
  English (their service is Swedish only; rare texts stay in Swedish).
- **The hourly views:** the numbers line up in straight columns (feels
  like, gusts) and fit with large text.
- **The widget's rain line** shows times in the place's own time, also
  for a saved place in another time zone.
