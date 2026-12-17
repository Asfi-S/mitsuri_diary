import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../data/asfin_memory.dart';
import '../l10n/app_localizations.dart';
import '../models/diary_entry.dart';
import '../services/mood_analytics.dart';

/// Статистика настрою: підсумки, графік, розподіл і настрій за тегами.
/// Оновлюється сама при зміні записів.
class MoodStats extends StatefulWidget {
  const MoodStats({super.key});

  @override
  State<MoodStats> createState() => _MoodStatsState();
}

class _MoodStatsState extends State<MoodStats> {
  StatsPeriod _period = StatsPeriod.month;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(t.moodStats)),
      body: ValueListenableBuilder<Box<DiaryEntry>>(
        valueListenable: AsfinMemory.notesBox!.listenable(),
        builder: (context, box, _) {
          final data = computeMoodStats(AsfinMemory.live(box.values), _period);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _periodSelector(t),
              const SizedBox(height: 16),
              _summary(t, data),
              const SizedBox(height: 16),
              if (data.total == 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: Text(t.noEntriesForPeriod)),
                )
              else ...[
                _section(t.moodTrend, _trend(context, data)),
                _section(t.moodDistribution, _distribution(data)),
                if (data.byTag.isNotEmpty) _section(t.moodByTag, _byTag(data)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _periodSelector(AppLocalizations t) {
    return SegmentedButton<StatsPeriod>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: StatsPeriod.week, label: Text(t.periodWeek)),
        ButtonSegment(value: StatsPeriod.month, label: Text(t.periodMonth)),
        ButtonSegment(value: StatsPeriod.year, label: Text(t.periodYear)),
        ButtonSegment(value: StatsPeriod.all, label: Text(t.periodAll)),
      ],
      selected: {_period},
      onSelectionChanged: (s) => setState(() => _period = s.first),
    );
  }

  Widget _summary(AppLocalizations t, MoodStatsData data) {
    Widget tile(String value, String label) => Expanded(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
              child: Column(
                children: [
                  Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
        );

    final avg = data.average;
    return Row(
      children: [
        tile("${data.total}", t.entriesLabel),
        tile(avg == null ? "—" : "${moodEmoji(avg.round())} ${(avg + 1).toStringAsFixed(1)}",
            t.averageMood),
        tile("🔥 ${data.streak}", t.streakDays),
      ],
    );
  }

  Widget _section(String title, Widget child) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(height: 12),
                child,
              ],
            ),
          ),
        ),
      );

  Widget _trend(BuildContext context, MoodStatsData data) {
    final locale = Localizations.localeOf(context).languageCode;
    final fmt = _period.byMonth ? DateFormat.MMM(locale) : DateFormat.Md(locale);
    final pts = data.trend;
    final labels = pts.isEmpty
        ? const <String>[]
        : [fmt.format(pts.first.start), if (pts.length > 2) fmt.format(pts[pts.length ~/ 2].start), fmt.format(pts.last.start)];

    return Column(
      children: [
        SizedBox(
          height: 160,
          child: Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text(moodEmojis.last), Text(moodEmojis[2]), Text(moodEmojis.first)],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CustomPaint(
                  painter: _TrendPainter(
                    pts.map((p) => p.average).toList(),
                    color: Colors.pinkAccent,
                    grid: Theme.of(context).dividerColor,
                  ),
                  size: Size.infinite,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 28),
          child: Row(
            mainAxisAlignment: labels.length == 1 ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
            children: [for (final l in labels) Text(l, style: const TextStyle(fontSize: 11))],
          ),
        ),
      ],
    );
  }

  Widget _distribution(MoodStatsData data) {
    final max = data.distribution.reduce((a, b) => a > b ? a : b);
    return Column(
      children: List.generate(moodEmojis.length, (i) {
        final i2 = moodEmojis.length - 1 - i; // найкращий настрій зверху
        final n = data.distribution[i2];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Text(moodEmojis[i2], style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: max == 0 ? 0 : n / max,
                    minHeight: 12,
                    color: Colors.pinkAccent,
                    backgroundColor: Colors.pinkAccent.withValues(alpha: .12),
                  ),
                ),
              ),
              SizedBox(width: 44, child: Text("$n", textAlign: TextAlign.right)),
            ],
          ),
        );
      }),
    );
  }

  Widget _byTag(MoodStatsData data) {
    final top = data.byTag.take(10);
    return Column(
      children: [
        for (final tm in top)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text("#${tm.tag}", overflow: TextOverflow.ellipsis)),
                Text("${moodEmoji(tm.average.round())} ${(tm.average + 1).toStringAsFixed(1)}"),
                SizedBox(
                  width: 44,
                  child: Text("×${tm.count}", textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Лінійний графік середнього настрою (0–5). Пропуски (дні без записів) не з'єднуються.
class _TrendPainter extends CustomPainter {
  final List<double?> values;
  final Color color;
  final Color grid;

  _TrendPainter(this.values, {required this.color, required this.grid});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 5; i++) {
      final y = size.height * (1 - i / 5);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (values.isEmpty) return;

    double x(int i) => values.length == 1 ? size.width / 2 : size.width * i / (values.length - 1);
    double y(double v) => size.height * (1 - v / 5);

    final line = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = color;

    Path? path;
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) {
        if (path != null) canvas.drawPath(path, line);
        path = null;
        continue;
      }
      final p = Offset(x(i), y(v));
      if (path == null) {
        path = Path()..moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
      if (values.length <= 31) canvas.drawCircle(p, 3.5, dot);
    }
    if (path != null) canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.values != values || old.color != color || old.grid != grid;
}
