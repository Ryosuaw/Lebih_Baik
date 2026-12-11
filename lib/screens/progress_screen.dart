import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';

const _singkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.week, required this.lastWeek});
  final List<Day> week, lastWeek;

  static int? _avg(List<Day> days) {
    final v = days.where((d) => d.igMinutes != null).map((d) => d.igMinutes!).toList();
    return v.isEmpty ? null : (v.reduce((a, b) => a + b) / v.length).round();
  }

  @override
  Widget build(BuildContext context) {
    final avg = _avg(week), prev = _avg(lastWeek);
    final reached = week.fold<int>(0, (s, d) => s + d.score);
    final first = week.first.date, last = week.last.date;

    String? delta;
    Color deltaColor = C.green;
    if (avg != null && prev != null) {
      final d = avg - prev;
      delta = d <= 0 ? 'âˆ’${fmtMin(-d)} dari minggu lalu' : '+${fmtMin(d)} dari minggu lalu';
      deltaColor = d <= 0 ? C.green : C.amber;
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text('${first.day}/${first.month} â€“ ${last.day}/${last.month}',
            style: const TextStyle(fontSize: 13, color: C.muted)),
        const SizedBox(height: 4),
        const Text('Progres',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: _Stat('Rata-rata Instagram', avg == null ? 'â€“' : fmtMin(avg),
                delta ?? 'Belum ada pembanding', delta == null ? C.soft : deltaColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Stat('Target tercapai', '$reached / ${week.length * 3}',
                '${(reached / (week.length * 3) * 100).round()}% 7 hari ini', C.soft),
          ),
        ]),
        const SizedBox(height: 16),
        Panel(child: _IgChart(week)),
        const SizedBox(height: 16),
        Panel(child: _Grid(week)),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.sub, this.subColor);
  final String label, value, sub;
  final Color subColor;
  @override
  Widget build(BuildContext context) => Panel(
        padding: 14,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, color: C.muted)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(sub, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: subColor)),
        ]),
      );
}

/// Grafik batang Instagram per hari + garis batas.
class _IgChart extends StatelessWidget {
  const _IgChart(this.week);
  final List<Day> week;

  @override
  Widget build(BuildContext context) {
    final limit = week.last.limit;
    const area = 140.0;
    final top = [limit, ...week.map((d) => d.igMinutes ?? 0)].reduce((a, b) => a > b ? a : b);
    final scale = area / (top * 1.1);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(
            child: Text('Instagram per hari',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
        Container(width: 14, height: 2, color: C.amber),
        const SizedBox(width: 6),
        Text('batas ${fmtMin(limit)}', style: const TextStyle(fontSize: 12, color: C.muted)),
      ]),
      const SizedBox(height: 14),
      SizedBox(
        height: area + 18,
        child: Stack(children: [
          Positioned(
            left: 0, right: 0, bottom: limit * scale,
            child: Container(height: 2, color: C.amber.withValues(alpha: 0.8)),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final d in week)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text(d.igMinutes == null ? 'â€“' : '${d.igMinutes}m',
                        style: const TextStyle(fontSize: 11, color: C.soft)),
                    const SizedBox(height: 4),
                    Container(
                      height: ((d.igMinutes ?? 0) * scale).clamp(2.0, area),
                      decoration: BoxDecoration(
                        color: d.igMinutes == null
                            ? C.border
                            : (d.igOk ? C.green : C.amber),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                      ),
                    ),
                  ]),
                ),
              ),
          ]),
        ]),
      ),
      const Divider(height: 1, color: C.border),
      const SizedBox(height: 6),
      Row(children: [
        for (final d in week)
          Expanded(
            child: Text(_singkat[d.date.weekday - 1],
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: C.muted)),
          ),
      ]),
    ]);
  }
}

/// Kotak-kotak: target mana yang tercapai tiap hari.
class _Grid extends StatelessWidget {
  const _Grid(this.week);
  final List<Day> week;

  Widget _row(String name, bool Function(Day) ok) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          SizedBox(width: 92, child: Text(name, style: const TextStyle(fontSize: 13, color: C.soft))),
          for (final d in week)
            Expanded(
              child: Container(
                height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: ok(d) ? C.green : Colors.transparent,
                  border: Border.all(color: ok(d) ? C.green : C.empty),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Target harian', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      _row('Olahraga', (d) => d.done.contains('olahraga')),
      _row('Belajar', (d) => d.done.contains('belajar')),
      _row('Instagram', (d) => d.igOk),
      const Row(children: [
        _Legend(filled: true, text: 'tercapai'),
        SizedBox(width: 14),
        _Legend(filled: false, text: 'belum'),
      ]),
    ]);
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.filled, required this.text});
  final bool filled;
  final String text;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          width: 12, height: 12,
          decoration: BoxDecoration(
            color: filled ? C.green : Colors.transparent,
            border: Border.all(color: filled ? C.green : C.empty),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: C.muted)),
      ]);
}
