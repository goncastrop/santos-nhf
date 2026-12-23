import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import '../../client.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// Usage metrics: who comes, who comes back and what they play.
///
/// Everything is computed by the server from what the game already stores
/// (see `StatsService`), so there is no history of things that leave no
/// trace, like opening a saint's page.
class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  AppStats? _stats;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final stats = await client.adminStats.overview();
      if (mounted) {
        setState(() {
          _stats = stats;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    return Scaffold(
      appBar: AppBar(
        title: const Text('MÉTRICAS'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _error != null && stats == null
          ? ErrorView(error: _error!, onRetry: _load)
          : stats == null
          ? const LoadingView()
          : RefreshIndicator(
              onRefresh: _load,
              child: _StatsBody(stats: stats),
            ),
    );
  }
}

class _StatsBody extends StatelessWidget {
  const _StatsBody({required this.stats});

  final AppStats stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final s = stats;
    final local = s.generatedAt.toLocal();
    final time =
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        Text(
          'Calculado a las $time con lo que guarda el juego. Alguien está '
          'activo un día si ese día recibió una carta, vio una pregunta, '
          'jugó un duelo o La Letanía, respondió en la trivia, canjeó un '
          'código o leyó una ficha. Los días son de Argentina.',
          style: textTheme.bodySmall?.copyWith(color: Palette.parchmentDim),
        ),
        const SizedBox(height: 24),
        const Eyebrow('Jugadores'),
        const SizedBox(height: 12),
        _TileGrid(
          tiles: [
            _Tile('Activos hoy', s.activeToday),
            _Tile('Activos 7 días', s.active7d),
            _Tile('Activos 30 días', s.active30d),
            _Tile('Cuentas', s.totalPlayers),
            _Tile('Nuevas hoy', s.newToday),
            _Tile('Nuevas 7 días', s.new7d),
            _Tile(
              'Abrieron el mazo',
              s.starterOpened,
              note: _percent(s.starterOpened, s.totalPlayers),
            ),
            _Tile('Teléfonos con avisos', s.pushDevices),
          ],
        ),
        const SizedBox(height: 32),
        const Eyebrow('Últimos 30 días'),
        const SizedBox(height: 12),
        _DailyChart(days: s.days),
        const SizedBox(height: 32),
        const Eyebrow('¿Vuelven?'),
        const SizedBox(height: 8),
        Text(
          'Cuentas creadas cada semana y cuántas volvieron en los 7 días '
          'siguientes y entre el día 8 y el 30. Se mide cuando esos días '
          'ya pasaron.',
          style: textTheme.bodySmall?.copyWith(color: Palette.parchmentDim),
        ),
        const SizedBox(height: 12),
        _CohortTable(cohorts: s.cohorts),
        const SizedBox(height: 32),
        const Eyebrow('Álbum'),
        const SizedBox(height: 12),
        _Buckets(
          buckets: s.cardBuckets,
          caption:
              '${s.albumsComplete} con el álbum completo de '
              '${s.publishedSaints} santos',
        ),
        const SizedBox(height: 32),
        const Eyebrow('Lecturas'),
        const SizedBox(height: 8),
        Text(
          'Fichas abiertas y clics a YouTube en los últimos 30 días. Con '
          'cuenta, cada jugador suma una vez por santo y por día; sin cuenta '
          'suma cada visita. Los admins no cuentan.',
          style: textTheme.bodySmall?.copyWith(color: Palette.parchmentDim),
        ),
        const SizedBox(height: 12),
        _TileGrid(
          tiles: [
            _Tile('Fichas leídas', s.views30d),
            _Tile(
              'Clics a YouTube',
              s.youtube30d,
              note: _percent(s.youtube30d, s.views30d),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _TopSaints(saints: s.topSaints),
        const SizedBox(height: 32),
        const Eyebrow('Juegos'),
        const SizedBox(height: 12),
        _Facts(
          rows: [
            (
              Icons.help_outline_rounded,
              'Pregunta del día',
              '${_percent(s.quizCorrect, s.quizAnswered) ?? '—'} de aciertos '
                  'en ${s.quizAnswered} respuestas',
            ),
            (
              Icons.local_fire_department_outlined,
              'Rachas',
              '${s.liveStreaks} vivas · la más larga, ${s.longestStreak}',
            ),
            (
              Icons.sports_kabaddi_outlined,
              'Duelos',
              '${s.duelsTotal} en total, ${s.duelsVsMachine} contra el '
                  'Sacristán · ${s.duelsFinished} terminados, '
                  '${s.duelsDeclined} rechazados, ${s.duelsStale} quietos '
                  'hace más de una semana',
            ),
            (
              Icons.auto_awesome_outlined,
              'La Letanía',
              '${s.litanyRuns} corridas, ${s.litanyFinished} terminadas · '
                  'promedio ${s.litanyAverage}, récord ${s.litanyBest}',
            ),
            (
              Icons.podcasts_rounded,
              'Trivia en vivo',
              s.liveGames == 0
                  ? 'Todavía no se jugó'
                  : '${s.liveGames} ${s.liveGames == 1 ? 'partida' : 'partidas'} · ${s.liveLastPlayers} en la '
                        'última, ${s.liveAveragePlayers} de promedio',
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Eyebrow('Amigos y códigos'),
        const SizedBox(height: 12),
        _Facts(
          rows: [
            (
              Icons.people_outline_rounded,
              'Amistades',
              '${s.friendships} · ${s.playersWithFriends} jugadores con al '
                  'menos un amigo',
            ),
            (
              Icons.qr_code_2_rounded,
              'Códigos canjeados',
              '${s.redemptions} · ${s.redemptions7d} en los últimos 7 días',
            ),
          ],
        ),
      ],
    );
  }
}

String? _percent(int part, int whole) =>
    whole == 0 ? null : '${(part * 100 / whole).round()} %';

/// `yyyy-MM-dd` as `dd/MM`.
String _shortDay(String key) {
  final parts = key.split('-');
  return parts.length == 3 ? '${parts[2]}/${parts[1]}' : key;
}

class _Tile {
  const _Tile(this.label, this.value, {this.note});

  final String label;
  final int value;
  final String? note;
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640 ? 4 : 2;
        const gap = 8.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final t in tiles)
              SizedBox(
                width: width,
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: Palette.parchmentDim,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${t.value}',
                              style: textTheme.headlineSmall?.copyWith(
                                color: Palette.parchment,
                              ),
                            ),
                            if (t.note != null) ...[
                              const SizedBox(width: 6),
                              Text(
                                t.note!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Palette.gold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

enum _Series {
  active('Activos'),
  newPlayers('Cuentas nuevas'),
  dailyCards('Cartas del día'),
  duels('Duelos'),
  litany('Letanía'),
  live('Trivia'),
  views('Fichas leídas'),
  youtube('Clics a YouTube');

  const _Series(this.label);

  final String label;

  int of(DailyStat d) => switch (this) {
    _Series.active => d.active,
    _Series.newPlayers => d.newPlayers,
    _Series.dailyCards => d.dailyCards,
    _Series.duels => d.duels,
    _Series.litany => d.litanyRuns,
    _Series.live => d.liveAnswers,
    _Series.views => d.views,
    _Series.youtube => d.youtube,
  };
}

const _axisWidth = 34.0;

/// A Y axis with round steps: 0 and up to four more ticks, the last one at
/// or above the highest bar.
class _Axis {
  const _Axis(this.top, this.ticks);

  factory _Axis.forMax(int max) {
    if (max <= 4) {
      final top = max < 1 ? 1 : max;
      return _Axis(top, [for (var t = 0; t <= top; t++) t]);
    }
    // Smallest step among 1, 2, 5, 10, 20, 50… that fits in four ticks.
    var magnitude = 1;
    while (magnitude * 10 <= max / 4) {
      magnitude *= 10;
    }
    final step = [
      1,
      2,
      5,
      10,
    ].map((f) => f * magnitude).firstWhere((s) => s * 4 >= max);
    final top = (max / step).ceil() * step;
    return _Axis(top, [for (var t = 0; t <= top; t += step) t]);
  }

  final int top;
  final List<int> ticks;
}

/// Bars for one series over the last days, with a chooser and the value of
/// the touched day.
class _DailyChart extends StatefulWidget {
  const _DailyChart({required this.days});

  final List<DailyStat> days;

  @override
  State<_DailyChart> createState() => _DailyChartState();
}

class _DailyChartState extends State<_DailyChart> {
  var _series = _Series.active;
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final days = widget.days;
    final values = [for (final d in days) _series.of(d)];
    final max = values.fold(0, (a, b) => a > b ? a : b);
    final total = values.fold(0, (a, b) => a + b);
    final selected = _selected == null || _selected! >= days.length
        ? null
        : _selected!;
    const chartHeight = 140.0;
    final axis = _Axis.forMax(max);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in _Series.values)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: s == _series,
                    onSelected: (_) => setState(() {
                      _series = s;
                      _selected = null;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              selected == null
                  ? _series == _Series.active
                        ? 'Máximo $max en un día'
                        : '$total en 30 días · máximo $max en un día'
                  : '${_shortDay(days[selected].day)}: ${values[selected]}',
              style: textTheme.bodyMedium?.copyWith(color: Palette.parchment),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: chartHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Y axis: the tick values, right-aligned on their line.
                  SizedBox(
                    width: _axisWidth,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final tick in axis.ticks)
                          Positioned(
                            right: 6,
                            bottom: chartHeight * tick / axis.top - 7,
                            child: Text(
                              '$tick',
                              style: textTheme.bodySmall?.copyWith(
                                color: Palette.parchmentDim,
                                fontSize: 10,
                                height: 1.2,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final slot = constraints.maxWidth / days.length;
                        void pick(Offset p) {
                          final i = (p.dx / slot).floor().clamp(
                            0,
                            days.length - 1,
                          );
                          if (i != _selected) setState(() => _selected = i);
                        }

                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (d) => pick(d.localPosition),
                          onHorizontalDragUpdate: (d) => pick(d.localPosition),
                          child: Stack(
                            children: [
                              for (final tick in axis.ticks)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: chartHeight * tick / axis.top,
                                  child: Container(
                                    height: 1,
                                    color: tick == 0
                                        ? Palette.goldDark
                                        : Palette.inkLine,
                                  ),
                                ),
                              // Fill the stack so the bars stand on the zero line.
                              Positioned.fill(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    for (var i = 0; i < days.length; i++)
                                      SizedBox(
                                        width: slot,
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: slot > 8 ? 1.5 : 0.5,
                                          ),
                                          child: Container(
                                            height:
                                                chartHeight *
                                                values[i] /
                                                axis.top,
                                            decoration: BoxDecoration(
                                              color: i == selected
                                                  ? Palette.goldLight
                                                  : Palette.gold,
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                    top: Radius.circular(2),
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
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              // Dates start where the bars do, past the Y axis.
              children: [
                const SizedBox(width: _axisWidth),
                for (final (n, key) in [
                  days.first.day,
                  days.last.day,
                ].indexed) ...[
                  if (n > 0) const Spacer(),
                  Text(
                    _shortDay(key),
                    style: textTheme.bodySmall?.copyWith(
                      color: Palette.parchmentDim,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CohortTable extends StatelessWidget {
  const _CohortTable({required this.cohorts});

  final List<CohortStat> cohorts;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final head = textTheme.bodySmall?.copyWith(color: Palette.parchmentDim);
    final cell = textTheme.bodyMedium?.copyWith(color: Palette.parchment);
    String rate(int back, int measured) =>
        measured == 0 ? '—' : '${_percent(back, measured)} ($back/$measured)';
    if (cohorts.isEmpty) {
      return Text(
        'No hubo cuentas nuevas en las últimas 8 semanas.',
        style: head,
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Table(
          columnWidths: const {
            0: FlexColumnWidth(1.1),
            1: FlexColumnWidth(0.8),
            2: FlexColumnWidth(1.4),
            3: FlexColumnWidth(1.4),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                for (final h in ['Semana', 'Cuentas', 'Semana 1', 'Día 8 a 30'])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(h, style: head),
                  ),
              ],
            ),
            for (final c in cohorts)
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Palette.inkLine)),
                ),
                children: [
                  for (final text in [
                    _shortDay(c.weekStart),
                    '${c.size}',
                    rate(c.back7, c.measured7),
                    rate(c.back30, c.measured30),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(text, style: cell),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Buckets extends StatelessWidget {
  const _Buckets({required this.buckets, required this.caption});

  final List<StatBucket> buckets;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final max = buckets.fold(0, (a, b) => a > b.count ? a : b.count);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final b in buckets)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        b.label,
                        style: textTheme.bodySmall?.copyWith(
                          color: Palette.parchmentDim,
                        ),
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) => Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: 12,
                            width: max == 0
                                ? 2
                                : 2 +
                                      (constraints.maxWidth - 2) *
                                          b.count /
                                          max,
                            decoration: BoxDecoration(
                              color: b.count == 0
                                  ? Palette.inkLine
                                  : Palette.gold,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${b.count}',
                        textAlign: TextAlign.right,
                        style: textTheme.bodyMedium?.copyWith(
                          color: Palette.parchment,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              caption,
              style: textTheme.bodySmall?.copyWith(color: Palette.gold),
            ),
          ],
        ),
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.rows});

  final List<(IconData, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              leading: Icon(rows[i].$1, color: Palette.gold),
              title: Text(rows[i].$2),
              subtitle: Text(rows[i].$3),
            ),
          ],
        ],
      ),
    );
  }
}

class _TopSaints extends StatelessWidget {
  const _TopSaints({required this.saints});

  final List<SaintReads> saints;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dim = textTheme.bodySmall?.copyWith(color: Palette.parchmentDim);
    if (saints.isEmpty) {
      return Text('Todavía nadie abrió una ficha.', style: dim);
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Table(
          columnWidths: const {
            0: FlexColumnWidth(),
            1: FixedColumnWidth(64),
            2: FixedColumnWidth(72),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                for (final (h, align) in [
                  ('Más leídos', TextAlign.left),
                  ('Fichas', TextAlign.right),
                  ('YouTube', TextAlign.right),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(h, style: dim, textAlign: align),
                  ),
              ],
            ),
            for (final r in saints)
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Palette.inkLine)),
                ),
                children: [
                  for (final (text, align) in [
                    (r.name, TextAlign.left),
                    ('${r.views}', TextAlign.right),
                    ('${r.youtube}', TextAlign.right),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        text,
                        textAlign: align,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: Palette.parchment,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
