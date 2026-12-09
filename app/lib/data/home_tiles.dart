/// Rutorna under Kommande dagar på startsidan, de som går att flytta och
/// dölja (Inställningar → Startsidan). Ordningen här är standardordningen:
/// som startsidan såg ut innan den gick att ändra. Nu-rutan, timmarna,
/// dagarna och rutorna som bara dyker upp ibland (varningar, regnradarn,
/// väglaget, tipsen) står fast.
enum HomeTile { wind, uv, sun, rain, models, humidity, feelsLike, pollen }

/// Rutornas form: små står två och två, Sol och måne är hög och har två små
/// staplade bredvid sig, pollen tar hela bredden.
enum TileShape { small, tall, wide }

extension HomeTileShape on HomeTile {
  TileShape get shape => switch (this) {
    HomeTile.sun => TileShape.tall,
    HomeTile.pollen => TileShape.wide,
    _ => TileShape.small,
  };
}

/// En rad på startsidan.
sealed class TileRow {
  const TileRow();
}

/// Två små rutor bredvid varandra.
class PairRow extends TileRow {
  const PairRow(this.a, this.b);
  final HomeTile a, b;
}

/// Sol och måne med en eller två små rutor staplade bredvid sig; [sunFirst]
/// när Sol och måne kom före dem i ordningen (står då till vänster).
class SunRow extends TileRow {
  const SunRow(this.sun, this.beside, {required this.sunFirst});
  final HomeTile sun;
  final List<HomeTile> beside;
  final bool sunFirst;
}

/// En ruta över hela bredden: pollen, eller en ruta som blev ensam.
class WideRow extends TileRow {
  const WideRow(this.tile);
  final HomeTile tile;
}

/// Raderna för rutorna i vald ordning (de dolda redan borttagna). Den som
/// ordnar om ska inte behöva tänka på par och rader: små rutor paras ihop
/// i tur och ordning, Sol och måne tar de små rutorna närmast före sig
/// (högst två) och fyller på med dem efter, och en ensam liten ruta får hela
/// bredden. Inga hål, vad som än döljs.
List<TileRow> tileRows(List<HomeTile> tiles) {
  final rows = <TileRow>[];
  bool small(int i) => i < tiles.length && tiles[i].shape == TileShape.small;
  bool tall(int i) => i < tiles.length && tiles[i].shape == TileShape.tall;
  var i = 0;
  while (i < tiles.length) {
    final t = tiles[i];
    switch (t.shape) {
      case TileShape.wide:
        rows.add(WideRow(t));
        i++;
      case TileShape.tall:
        final beside = <HomeTile>[];
        i++;
        while (beside.length < 2 && small(i)) {
          beside.add(tiles[i++]);
        }
        rows.add(
          beside.isEmpty ? WideRow(t) : SunRow(t, beside, sunFirst: true),
        );
      case TileShape.small:
        // Två små och sedan Sol och måne: de två staplas bredvid den
        // (standardordningen: vind och UV till vänster, Sol och måne till
        // höger).
        if (small(i + 1) && tall(i + 2)) {
          rows.add(SunRow(tiles[i + 2], [t, tiles[i + 1]], sunFirst: false));
          i += 3;
        } else if (tall(i + 1)) {
          // En liten före Sol och måne: fyll på med en efter, om det finns.
          final sun = tiles[i + 1];
          final beside = [t];
          i += 2;
          if (small(i)) beside.add(tiles[i++]);
          rows.add(SunRow(sun, beside, sunFirst: false));
        } else if (small(i + 1)) {
          rows.add(PairRow(t, tiles[i + 1]));
          i += 2;
        } else {
          rows.add(WideRow(t));
          i++;
        }
    }
  }
  return rows;
}

/// Ordningen ur det sparade: kända rutor i sparad ordning, sedan de som
/// saknas (nya rutor i senare versioner) sist, så att de syns.
List<HomeTile> tileOrder(List<String>? saved) {
  if (saved == null) return [...HomeTile.values];
  final byName = HomeTile.values.asNameMap();
  final order = <HomeTile>[];
  for (final n in saved) {
    final t = byName[n];
    if (t != null && !order.contains(t)) order.add(t);
  }
  for (final t in HomeTile.values) {
    if (!order.contains(t)) order.add(t);
  }
  return order;
}
