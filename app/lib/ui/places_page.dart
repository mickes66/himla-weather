import 'dart:async';

import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/place.dart';
import '../data/places.dart';
import '../data/repository.dart';
import 'look.dart';
import '../data/language.dart';

/// Platser (menyn, eller ett tryck på ortnamnet): sök ort, min position,
/// sparade platser (tryck = visa, håll inne = döp om, papperskorgen = ta
/// bort) och spara min position.
class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key, required this.sky});

  /// Himlens palett just nu; sidan följer inställningen Tema.
  final Palette sky;

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<SavedPlace>? _results;
  bool _searching = false;

  /// Sökningen gick inte att göra (inget nät, tjänsten svarade inte).
  bool _failed = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    Places.notifier.addListener(_changed);
  }

  @override
  void dispose() {
    Places.notifier.removeListener(_changed);
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// Söker när man slutat skriva en stund, inte för varje bokstav.
  void _search(String text) {
    _debounce?.cancel();
    if (text.trim().length < 2) {
      setState(() {
        _results = null;
        _searching = false;
        _failed = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final results = await searchPlaces(text);
      if (mounted && _query.text == text) {
        setState(() {
          _results = results;
          _failed = results == null;
          _searching = false;
        });
      }
    });
  }

  Future<String?> _askName(String title, String initial) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: tr.placesNameHint),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(tr.save),
          ),
        ],
      ),
    );
  }

  /// Sparar platsen där telefonen är, med ett namn användaren väljer.
  Future<void> _saveHere() async {
    setState(() => _locating = true);
    final p = await currentPosition(ask: true);
    final name = p.fallback ? null : await placeName(p.lat, p.lon);
    if (!mounted) return;
    setState(() => _locating = false);
    if (p.fallback) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr.placesNoPosition)));
      return;
    }
    final chosen = await _askName(tr.placesSaveHere, name ?? '');
    if (chosen == null || chosen.trim().isEmpty) return;
    await Places.now.add(SavedPlace(chosen.trim(), p.lat, p.lon, detail: name));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.sky.forAppearance(AppSettings.current.appearance);
    final background = p.dark
        ? const Color(0xFF12172C)
        : const Color(0xFFF2F5FA);
    final field = p.dark ? const Color(0xFF1F2850) : Colors.white;
    final accent = p.dark ? const Color(0xFFFFC46B) : const Color(0xFF3D6A96);
    TextStyle style(double size, FontWeight w, {bool soft = false}) =>
        TextStyle(
          fontFamily: 'Nunito',
          fontSize: size,
          fontWeight: w,
          color: soft ? p.inkSoft : p.ink,
          height: 1.3,
        );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(text, style: style(14, FontWeight.w800, soft: true)),
    );
    final places = Places.now;
    Widget check(bool on) =>
        on ? Icon(Icons.check_rounded, color: accent) : const SizedBox.shrink();
    void show(int? index) {
      places.select(index);
      Navigator.pop(context);
    }

    final results = _results;
    // "Århus borttagen / Ångra" stannade kvar på andra sidor (en snackbar
    // med knapp ligger kvar tills den stängs): bort när sidan stängs.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) ScaffoldMessenger.of(context).hideCurrentSnackBar();
      },
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          foregroundColor: p.ink,
          surfaceTintColor: Colors.transparent,
          title: Text(tr.menuPlaces, style: style(20, FontWeight.w800)),
        ),
        body: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TextField(
                controller: _query,
                onChanged: _search,
                textInputAction: TextInputAction.search,
                style: style(17, FontWeight.w700),
                decoration: InputDecoration(
                  hintText: tr.placesSearch,
                  hintStyle: style(17, FontWeight.w600, soft: true),
                  prefixIcon: Icon(Icons.search_rounded, color: accent),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(Icons.close_rounded, color: p.inkSoft),
                          tooltip: tr.placesClear,
                          onPressed: () {
                            _query.clear();
                            _search('');
                          },
                        ),
                  filled: true,
                  fillColor: field,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (_query.text.trim().length >= 2) ...[
              if (_searching)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_failed)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr.placesSearchFailed,
                        style: style(16, FontWeight.w600, soft: true),
                      ),
                      TextButton(
                        onPressed: () => _search(_query.text),
                        child: Text(tr.placesSearchRetry),
                      ),
                    ],
                  ),
                )
              else if (results != null && results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    tr.placesNotFound,
                    style: style(16, FontWeight.w600, soft: true),
                  ),
                )
              else
                for (final r in results ?? const <SavedPlace>[])
                  ListTile(
                    leading: Icon(Icons.place_outlined, color: accent),
                    title: Text(r.name, style: style(17, FontWeight.w800)),
                    subtitle: r.detail == null || r.detail!.isEmpty
                        ? null
                        : Text(
                            r.detail!,
                            style: style(14, FontWeight.w600, soft: true),
                          ),
                    onTap: () {
                      places.add(r);
                      Navigator.pop(context);
                    },
                  ),
            ] else ...[
              const SizedBox(height: 8),
              ListTile(
                leading: Icon(Icons.my_location_rounded, color: accent),
                title: Text(
                  tr.placesMyPosition,
                  style: style(17, FontWeight.w800),
                ),
                subtitle: Text(
                  tr.placesMyPositionHint,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                trailing: check(places.selected == null),
                onTap: () => show(null),
              ),
              if (places.saved.isNotEmpty)
                heading(tr.placesSaved.toUpperCase()),
              for (final (i, place) in places.saved.indexed)
                ListTile(
                  leading: Icon(Icons.place_rounded, color: accent),
                  title: Text(place.name, style: style(17, FontWeight.w800)),
                  subtitle: place.detail == null || place.detail!.isEmpty
                      ? null
                      : Text(
                          place.detail!,
                          style: style(14, FontWeight.w600, soft: true),
                        ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      check(places.selected == i),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: p.inkSoft,
                        ),
                        tooltip: tr.placesRemove(place.name),
                        onPressed: () {
                          final wasShown = places.selected == i;
                          places.remove(i);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  tr.placesRemoved(place.name),
                                  style: const TextStyle(
                                    fontFamily: 'Nunito',
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                // Mörk med gul knapp även i mörkt läge: den
                                // ljusgrå med blek blå knapp syntes dåligt.
                                backgroundColor: const Color(0xFF22304A),
                                persist: false,
                                duration: const Duration(seconds: 6),
                                action: SnackBarAction(
                                  textColor: const Color(0xFFFFC46B),
                                  label: tr.undo,
                                  onPressed: () => Places.now.restore(
                                    i,
                                    place,
                                    wasShown: wasShown,
                                  ),
                                ),
                              ),
                            );
                        },
                      ),
                    ],
                  ),
                  onTap: () => show(i),
                  onLongPress: () async {
                    final name = await _askName(tr.placesRename, place.name);
                    if (name != null && name.trim().isNotEmpty) {
                      await Places.now.rename(i, name.trim());
                    }
                  },
                ),
              const SizedBox(height: 8),
              ListTile(
                leading: _locating
                    ? SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: accent,
                        ),
                      )
                    : Icon(Icons.add_location_alt_rounded, color: accent),
                title: Text(
                  tr.placesSaveHere,
                  style: style(16, FontWeight.w800),
                ),
                subtitle: Text(
                  tr.placesSaveHereHint,
                  style: style(14, FontWeight.w600, soft: true),
                ),
                onTap: _locating ? null : _saveHere,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Text(
                  tr.placesAbout,
                  style: style(14, FontWeight.w600, soft: true),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
