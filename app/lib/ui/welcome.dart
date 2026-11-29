import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_name.dart';
import '../data/language.dart';
import '../data/links.dart';
import 'home_page.dart';
import 'icons.dart';
import 'layouts.dart' show textStyle;
import 'look.dart';
import 'sky_scene.dart';

const _seenKey = 'set.valkommenSedd';

/// Sant om välkomsten ska visas: första starten (nyinstallerad app).
Future<bool> welcomeDue() async =>
    !((await SharedPreferences.getInstance()).getBool(_seenKey) ?? false);

/// Tre sidor att svepa mellan första gången appen startar, innan telefonen
/// frågar om plats och notiser: vad appen är, hur man använder den, och
/// varför den frågar. Med [again] (från sidan Om) stängs den bara.
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, this.again = false});

  final bool again;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _pages = PageController();
  var _page = 0;

  static const _p = Palette(
    skyTop: Color(0xFF79B7E4),
    skyBottom: Color(0xFFF4E2D1),
    dark: false,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    if (widget.again) {
      Navigator.pop(context);
      return;
    }
    await (await SharedPreferences.getInstance()).setBool(_seenKey, true);
    if (!mounted) return;
    // Först nu startar appen på riktigt: platsfrågan, sedan notiserna.
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => const HomePage(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  void _next() => _page == 2
      ? _done()
      : _pages.nextPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );

  @override
  Widget build(BuildContext context) {
    const p = _p;
    final pages = [
      _Page(
        art: const WeatherIcon(Look(Cover.partly, Fall.none), size: 150),
        title: tr.welcomeTitle(appName),
        text: testerBuild ? tr.welcomeText : tr.welcomeTextPublic,
      ),
      _Page(
        art: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WeatherIcon(Look(Cover.mostly, Fall.rain), size: 96),
            SizedBox(width: 8),
            GlyphIcon(Glyph.wind, size: 72),
            SizedBox(width: 8),
            GlyphIcon(Glyph.pollen, size: 72),
          ],
        ),
        title: tr.welcomeUseTitle,
        text: tr.welcomeUseText,
      ),
      _Page(
        art: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlyphIcon(Glyph.umbrella, size: 80),
            SizedBox(width: 12),
            GlyphIcon(Glyph.warning, size: 80),
            SizedBox(width: 12),
            GlyphIcon(Glyph.tyre, size: 80),
          ],
        ),
        title: tr.welcomeAskTitle,
        text: tr.welcomeAskText,
      ),
    ];
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(
            child: SkyBackground(
              palette: p,
              look: Look(Cover.partly, Fall.none),
              figures: false,
              // Solen till vänster, borta från "Hoppa över".
              bodyAt: Offset(0.2, 70),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                    child: AnimatedOpacity(
                      opacity: _page == 2 ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: _page == 2 ? null : _done,
                        child: Text(
                          tr.welcomeSkip,
                          style: textStyle(p, 16, FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: pages,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? p.ink
                              : p.ink.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.ink,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      onPressed: _next,
                      child: Text(
                        _page == 2
                            ? (widget.again ? tr.welcomeClose : tr.welcomeStart)
                            : tr.welcomeNext,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// En sida: bild överst, sedan rubrik och text på ett ljust kort.
class _Page extends StatefulWidget {
  const _Page({required this.art, required this.title, required this.text});

  final Widget art;
  final String title, text;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  /// Mer text nedanför: kortet tonar ut nertill, annars såg det avklippt ut
  /// (stor text i telefonen, AI-testaren gunnar 2026-11-29).
  bool _more = false;

  bool _check(ScrollMetrics m) {
    final more = m.extentAfter > 1;
    if (more != _more) setState(() => _more = more);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    const p = _WelcomePageState._p;
    final _Page(:art, :title, :text) = widget;
    // Med stor text i telefonen: mindre bild, så att kortet syns, och
    // rubriken växer bara till 150 % (vid 200 % bröts "Välkomm-en").
    final big = MediaQuery.textScalerOf(context).scale(10) > 14;
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 26),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textStyle(p, 26, FontWeight.w800),
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: textStyle(
              p,
              16,
              FontWeight.w600,
              soft: true,
            ).copyWith(height: 1.45),
          ),
        ],
      ),
    );
    // Får kortet inte plats (stor text i telefonen, kort skärm) går sidan
    // att skrolla i stället för att kapas.
    final page = LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: big ? 96 : 160,
                  child: Center(child: art),
                ),
                SizedBox(height: big ? 16 : 28),
                card,
              ],
            ),
          ),
        ),
      ),
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _check(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) =>
            n.metrics.axis == Axis.vertical && _check(n.metrics),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Colors.black,
              _more ? Colors.transparent : Colors.black,
            ],
            stops: [0, 1 - 64 / r.height, 1],
          ).createShader(r),
          child: page,
        ),
      ),
    );
  }
}
