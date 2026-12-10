import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/country.dart';
import '../data/follow.dart';
import '../data/language.dart';
import '../data/notify_settings.dart';
import '../data/tips.dart';
import 'look.dart';
import 'settings_kit.dart';
import 'settings_page.dart';
import 'whole_words.dart';

/// Notiserna: vädervarningar, regnvarning och snart uppehåll (hur långt
/// innan, känslighet), dagens väder morgon, middag och kväll, däckbyte och
/// tyst tid. Eget menyval sedan 2026-11-25 (Inställningar hade blivit lång).
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.sky});

  /// Himlens palett just nu; sidan följer inställningen Ljust/mörkt.
  final Palette sky;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with WidgetsBindingObserver {
  NotifySettings? _s;
  bool _loaded = false;

  /// Följ med i bakgrunden på och tillåten; null utan Android.
  bool? _follow;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppSettings.notifier.addListener(_changed);
    _load();
  }

  @override
  void dispose() {
    AppSettings.notifier.removeListener(_changed);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// Tillbaka från telefonens inställningar: läs om notiserna nu är på.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final s = await NotifySettings.load();
    final follow = await Follow.isOn();
    if (mounted) {
      setState(() {
        _s = s;
        _follow = follow;
        _loaded = true;
      });
    }
  }

  void _set(NotifySettings s) {
    setState(() => _s = s);
    s.save();
  }

  /// Dagens väder slogs på men appen får inte ställa larm på minuten: fråga
  /// om telefonens inställning (annars kommer notisen inom en timme).
  Future<void> _askExact() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.setExactDialogTitle),
        content: Text(tr.setExactDialogText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.notNow),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.openSettings),
          ),
        ],
      ),
    );
    if (open == true) await NotifySettings.openExactAlarmSettings();
  }

  Future<int?> _pickTime(int minutes) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  static String _clock(int m) => hhmm(DateTime(2000, 1, 1, m ~/ 60, m % 60));

  @override
  Widget build(BuildContext context) {
    final app = AppSettings.current;
    final k = SettingsKit(widget.sky);
    final p = k.p;
    final accent = k.accent;
    final style = k.style;
    final toggle = k.toggle;
    final s = _s;
    final big = MediaQuery.textScalerOf(context).scale(10) > 14;
    Widget time(int at, NotifySettings Function(int) setAt, bool on) =>
        TextButton(
          onPressed: () async {
            final m = await _pickTime(at);
            if (m != null) _set(setAt(m));
          },
          child: Text(
            _clock(at),
            style: style(
              16,
              FontWeight.w800,
            ).copyWith(color: on ? p.ink : p.inkSoft),
          ),
        );
    return Scaffold(
      backgroundColor: k.background,
      appBar: k.appBar(tr.setNotificationsHeading),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          if (!_loaded)
            const SizedBox(height: 48)
          else if (s == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                tr.setNotificationsAndroidOnly,
                style: style(16, FontWeight.w600),
              ),
            )
          else ...[
            if (!s.allowed)
              ListTile(
                leading: Icon(Icons.notifications_off_rounded, color: accent),
                title: Text(
                  tr.setNotificationsOff,
                  style: style(16, FontWeight.w800),
                ),
                subtitle: Text(
                  tr.setNotificationsOffHint,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                onTap: NotifySettings.openSystemSettings,
              ),
            // Bara när det behövs: någon notis på och telefonen sparar
            // batteri på appen (bakgrundsjobben kan då bli timmar sena).
            if (s.allowed &&
                s.optimized &&
                (s.warnings ||
                    s.rain ||
                    s.stop ||
                    s.dayMorning ||
                    s.dayMidday ||
                    s.dayEvening))
              ListTile(
                leading: Icon(Icons.battery_alert_rounded, color: accent),
                title: Text(tr.setBattery, style: style(16, FontWeight.w800)),
                subtitle: Text(
                  tr.setBatteryHint,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                onTap: NotifySettings.openBatterySettings,
              ),
            toggle(
              tr.setWarnings,
              tr.setWarningsHint,
              s.warnings,
              (v) => _set(s.copyWith(warnings: v)),
            ),
            toggle(
              tr.setRain,
              tr.setRainHint,
              s.rain,
              (v) => _set(s.copyWith(rain: v)),
            ),
            toggle(
              tr.setStop,
              tr.setStopHint,
              s.stop,
              (v) => _set(s.copyWith(stop: v)),
            ),
            if (s.rain || s.stop) ...[
              k.choice(
                tr.setLead,
                tr.setLeadHint,
                [(15, '15 min'), (30, '30 min'), (60, tr.setLeadHour)],
                s.lead,
                (v) => _set(s.copyWith(lead: v)),
                indent: true,
              ),
              k.choice(
                tr.setSensitivity,
                s.light ? tr.setSensitivityLight : tr.setSensitivityRain,
                [
                  (true, tr.setSensitivityLightOption),
                  (false, tr.setSensitivityRainOption),
                ],
                s.light,
                (v) => _set(s.copyWith(light: v)),
                indent: true,
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr.setDaily, style: style(17, FontWeight.w800)),
                  Text(
                    tr.setDailyHint,
                    style: style(14, FontWeight.w600, soft: true),
                  ),
                ],
              ),
            ),
            for (final (title, text, on, at, set, setAt) in [
              (
                tr.setDailyMorning,
                tr.setDailyMorningHint,
                s.dayMorning,
                s.dayMorningAt,
                (bool v) => s.copyWith(dayMorning: v),
                (int m) => s.copyWith(dayMorningAt: m),
              ),
              (
                tr.setDailyMidday,
                tr.setDailyMiddayHint,
                s.dayMidday,
                s.dayMiddayAt,
                (bool v) => s.copyWith(dayMidday: v),
                (int m) => s.copyWith(dayMiddayAt: m),
              ),
              (
                tr.setDailyEvening,
                app.tips.contains(TipKind.aurora)
                    ? tr.setDailyEveningHintAurora
                    : tr.setDailyEveningHint,
                s.dayEvening,
                s.dayEveningAt,
                (bool v) => s.copyWith(dayEvening: v),
                (int m) => s.copyWith(dayEveningAt: m),
              ),
            ])
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 24),
                title: WholeWords(title, style: style(16, FontWeight.w700)),
                // Med stor text står klockslaget under texten: bredvid
                // brytaren blev texten en smal remsa ("Förmidd-agen").
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: style(14, FontWeight.w600, soft: true)),
                    if (big) time(at, setAt, on),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!big) time(at, setAt, on),
                    // Brytaren står för sig: namnet åt skärmläsaren.
                    Semantics(
                      label: title,
                      child: Switch(
                        value: on,
                        activeThumbColor: Colors.white,
                        activeTrackColor: accent,
                        onChanged: (v) {
                          _set(set(v));
                          if (v && !s.exact) _askExact();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            if (!s.exact && (s.dayMorning || s.dayMidday || s.dayEvening))
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 24),
                leading: Icon(Icons.schedule_rounded, color: accent),
                title: Text(tr.setNotExact, style: style(15, FontWeight.w800)),
                subtitle: Text(
                  tr.setNotExactHint,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                onTap: NotifySettings.openExactAlarmSettings,
              ),
            toggle(
              tr.setTyres,
              tr.setTyresHint(HomeCountry.current.tyres?.name ?? 'other'),
              s.tyres,
              (v) => _set(s.copyWith(tyres: v)),
            ),
            toggle(
              tr.setStatusTemp,
              tr.setStatusTempHint,
              s.statusTemp,
              (v) => _set(s.copyWith(statusTemp: v)),
            ),
            toggle(
              tr.setQuiet,
              s.quiet
                  ? tr.setQuietOn(_clock(s.quietFrom), _clock(s.quietTo))
                  : tr.setQuietOff,
              s.quiet,
              (v) => _set(s.copyWith(quiet: v)),
            ),
            if (s.quiet) ...[
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 24),
                title: Text(tr.setQuietFrom, style: style(16, FontWeight.w700)),
                trailing: Text(
                  _clock(s.quietFrom),
                  style: style(17, FontWeight.w800),
                ),
                onTap: () async {
                  final m = await _pickTime(s.quietFrom);
                  if (m != null) _set(s.copyWith(quietFrom: m));
                },
              ),
              ListTile(
                contentPadding: const EdgeInsets.only(left: 40, right: 24),
                title: Text(tr.setQuietTo, style: style(16, FontWeight.w700)),
                trailing: Text(
                  _clock(s.quietTo),
                  style: style(17, FontWeight.w800),
                ),
                onTap: () async {
                  final m = await _pickTime(s.quietTo);
                  if (m != null) _set(s.copyWith(quietTo: m));
                },
              ),
            ],
            ListTile(
              leading: Icon(Icons.notifications_active_rounded, color: accent),
              title: Text(tr.setDemo, style: style(16, FontWeight.w800)),
              onTap: NotifySettings.demo,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                tr.setNotificationsAbout,
                style: style(14, FontWeight.w600, soft: true),
              ),
            ),
          ],
          // Var notiserna gäller, och vägen till Följ med i bakgrunden.
          if (_follow case final follow?)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsPage(sky: widget.sky),
                    ),
                  );
                  _load();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        follow
                            ? Icons.near_me_rounded
                            : Icons.location_on_outlined,
                        color: accent,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          follow ? tr.notifyFollowOn : tr.notifyFollowOff,
                          style: style(15, FontWeight.w600, soft: true),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
