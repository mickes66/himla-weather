import 'package:flutter/material.dart';

import '../data/tips.dart';
import 'icons.dart';
import 'look.dart';
import '../data/language.dart';

/// Vardagstipsen som gäller just nu, med en symbol var och ett kryss för
/// "visa inte igen".
class TipsTile extends StatelessWidget {
  const TipsTile(this.tips, this.p, {super.key});

  final List<Tip> tips;
  final Palette p;

  static Glyph _glyph(TipKind kind) => switch (kind) {
    TipKind.car => Glyph.tyre,
    TipKind.garden => Glyph.apple,
    TipKind.aurora => Glyph.aurora,
    TipKind.mushroom => Glyph.mushroom,
  };

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: 'Nunito',
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: p.ink,
      height: 1.35,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, tip) in tips.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlyphIcon(_glyph(tip.kind), size: 34),
              const SizedBox(width: 12),
              Expanded(child: Text(tip.text, style: style)),
              Semantics(
                button: true,
                label: tr.tipDismiss,
                excludeSemantics: true,
                child: InkResponse(
                  radius: 20,
                  onTap: () => TipDismissals.dismiss(tip),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: p.inkSoft,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
