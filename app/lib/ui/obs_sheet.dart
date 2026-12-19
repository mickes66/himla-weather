import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/favourites.dart';
import '../data/obs_check.dart';
import 'look.dart';
import 'insets.dart';
import 'settings_kit.dart';

/// Väderkontrollens fråga (obs_check.dart): vad appen säger nu, stämmer det?
/// Svarar man nej väljs himlen, nederbörden och solen där man är. Bara på
/// svenska: den finns bara i utvecklarens eget bygge.
void showObsSheet(BuildContext context, Palette p, String says) {
  final sheet = p.dark ? const Color(0xFF1F2850) : const Color(0xFFF7FAFD);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: sheet,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: _ObsForm(p: p, says: says),
    ),
  );
}

const _skies = ['Klart', 'Halvklart', 'Mest moln', 'Mulet', 'Dimma'];
const _falls = ['Inget', 'Duggregn', 'Regn', 'Snöblandat', 'Snö'];
const _suns = ['Skuggor', 'Solen skymtar', 'Ingen sol', 'Mörkt ute'];

class _ObsForm extends StatefulWidget {
  const _ObsForm({required this.p, required this.says});

  final Palette p;
  final String says;

  @override
  State<_ObsForm> createState() => _ObsFormState();
}

class _ObsFormState extends State<_ObsForm> {
  bool _wrong = false;
  String? _sky, _fall, _sun;
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  TextStyle _style(double size, FontWeight weight, {bool soft = false}) =>
      TextStyle(
        color: soft ? widget.p.inkSoft : widget.p.ink,
        fontSize: size,
        fontWeight: weight,
      );

  Future<void> _save(bool matches) async {
    setState(() => _saving = true);
    final ok = await obsSave({
      'stammer': matches,
      'himlen': _sky,
      'nederbord': _fall,
      'solen': _sun,
      if (_note.text.trim().isNotEmpty) 'anteckning': _note.text.trim(),
    });
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop();
    messenger?.showSnackBar(
      SnackBar(content: Text(ok ? 'Sparat, tack!' : 'Kunde inte spara')),
    );
  }

  Widget _choices(
    String title,
    List<String> options,
    String? chosen,
    ValueChanged<String> pick,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(title, style: _style(15, FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in options)
              ChoiceChip(
                label: Text(o),
                selected: chosen == o,
                onSelected: (_) => setState(() => pick(o)),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final complete = _sky != null && _fall != null && _sun != null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, bottomRoom(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Stämmer vädret?', style: _style(24, FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'Appen säger: ${widget.says}',
            style: _style(17, FontWeight.w600, soft: true),
          ),
          const SizedBox(height: 20),
          if (!_wrong)
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : () => _save(true),
                    child: const Text('Ja, det stämmer'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() => _wrong = true),
                    child: const Text('Nej'),
                  ),
                ),
              ],
            )
          else ...[
            Text('Hur är det där du är?', style: _style(17, FontWeight.w700)),
            _choices('Himlen', _skies, _sky, (o) => _sky = o),
            _choices('Nederbörd', _falls, _fall, (o) => _fall = o),
            _choices('Solen', _suns, _sun, (o) => _sun = o),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              style: _style(15, FontWeight.w500),
              decoration: const InputDecoration(
                labelText: 'Anteckning (frivillig)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving || !complete ? null : () => _save(false),
              child: const Text('Spara'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Längst ner på sidan Favoritväder i utvecklarens bygge: lägger raderna på
/// startsidan en i taget utan att vänta på vädret. Bara de valda vädren, eller
/// alla när inget är valt. Påverkar inte minnet av visade rader.
class FavouriteDemo extends StatefulWidget {
  const FavouriteDemo(this.k, {super.key});

  final SettingsKit k;

  @override
  State<FavouriteDemo> createState() => _FavouriteDemoState();
}

class _FavouriteDemoState extends State<FavouriteDemo> {
  static int _next = 0;

  void _show(FavouriteLine? line) {
    favouriteDemo = line;
    // Ny instans: startsidan ritas om.
    AppSettings.current.copyWith().save();
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.k;
    final chosen = AppSettings.current.favourites;
    final lines = [
      for (final f in Favourite.values)
        if (chosen.isEmpty || chosen.contains(f)) ...favouriteExamples(f),
      ...favouritePairExamples(
        chosen.isEmpty ? Favourite.values.toSet() : chosen,
      ),
    ];
    final demo = favouriteDemo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        k.heading('Prova (bara ditt bygge)'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            demo == null
                ? 'Visa raderna på startsidan en i taget, utan att vänta på vädret.'
                : 'På startsidan nu: ${demo.text}',
            style: k.style(14, FontWeight.w600, soft: true),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Wrap(
            spacing: 8,
            children: [
              k.chip(
                'Nästa rad (${_next % lines.length + 1} av ${lines.length})',
                true,
                () => _show(lines[_next++ % lines.length]),
              ),
              if (demo != null) k.chip('Sluta prova', false, () => _show(null)),
            ],
          ),
        ),
      ],
    );
  }
}
