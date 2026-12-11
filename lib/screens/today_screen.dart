import 'package:flutter/material.dart';

import '../data.dart';
import '../learn.dart';
import '../theme.dart';

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];

String fmtDate(DateTime d) => '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]}';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.today,
    required this.yesterday,
    required this.streak,
    required this.permission,
    required this.onToggle,
    required this.onSetLimit,
    required this.learnItem,
    required this.onShuffleLearn,
    required this.onOpenLearnList,
    required this.lazy,
    required this.onSetLazy,
    required this.missedYesterday,
  });

  final bool lazy, missedYesterday;
  final void Function(bool) onSetLazy;

  final Day today, yesterday;
  final int streak;
  final bool permission;
  final void Function(String id) onToggle;
  final void Function(int minutes) onSetLimit;
  final LearnItem? learnItem;
  final VoidCallback onShuffleLearn, onOpenLearnList;

  @override
  Widget build(BuildContext context) {
    final score = today.score;
    final cheer = score == 3
        ? 'Semua tercapai. Hari ini 0,1% lebih baik dari kemarin.'
        : score == 2
            ? (lazy ? 'Hari malas pun tetap berhasil. Itu yang penting.' : 'Satu lagi. Cukup yang kecil saja.')
            : missedYesterday
                ? 'Kemarin bolos, tidak apa-apa. Asal hari ini kembali, rantai tidak putus.'
                : 'Mulai dari yang paling gampang dulu.';

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(fmtDate(today.date), style: const TextStyle(fontSize: 13, color: C.muted)),
              const SizedBox(height: 4),
              const Text('Hari ini',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: C.surface, border: Border.all(color: C.border),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.local_fire_department_outlined, size: 16, color: C.amber),
              const SizedBox(width: 6),
              Text('$streak hari beruntun',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Caps('Kemajuan hari ini'),
            const SizedBox(height: 6),
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic,
                children: [
              Text('$score/3',
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: C.green)),
              const SizedBox(width: 8),
              const Text('target tercapai', style: TextStyle(fontSize: 14, color: C.soft)),
            ]),
            const SizedBox(height: 6),
            Bar(score / 3),
            const SizedBox(height: 10),
            Text(cheer, style: const TextStyle(fontSize: 13, color: C.soft)),
          ]),
        ),
        const SizedBox(height: 16),
        permission ? _InstagramCard(today, yesterday, onSetLimit) : const _PermissionCard(),
        const SizedBox(height: 16),
        Row(children: [
          const Expanded(child: Caps('Target kecil')),
          FilterChip(
            avatar: Icon(Icons.bedtime_outlined, size: 16, color: lazy ? C.bg : C.soft),
            label: const Text('Lagi malas'),
            selected: lazy,
            showCheckmark: false,
            selectedColor: C.amber,
            labelStyle: TextStyle(color: lazy ? C.bg : C.soft, fontWeight: FontWeight.w600),
            side: BorderSide(color: lazy ? C.amber : C.border),
            onSelected: onSetLazy,
          ),
        ]),
        if (lazy)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('Target diperkecil. Tetap dihitung, karena memulai itu bagian tersulit.',
                style: TextStyle(fontSize: 12, color: C.amber)),
          ),
        const SizedBox(height: 10),
        for (final t in tasks.where((t) => t.id != 'belajar')) ...[
          _TaskTile(t, today.done.contains(t.id), () => onToggle(t.id), lazy: lazy),
          const SizedBox(height: 10),
        ],
        _LearnCard(
          item: learnItem,
          lazy: lazy,
          done: today.done.contains('belajar'),
          onDone: () => onToggle('belajar'),
          onShuffle: onShuffleLearn,
          onOpenList: onOpenLearnList,
        ),
      ],
    );
  }
}

/// "Belajar hari ini": satu tugas konkret, bisa diganti.
class _LearnCard extends StatelessWidget {
  const _LearnCard({
    required this.item,
    required this.lazy,
    required this.done,
    required this.onDone,
    required this.onShuffle,
    required this.onOpenList,
  });
  final LearnItem? item;
  final bool done, lazy;
  final VoidCallback onDone, onShuffle, onOpenList;

  @override
  Widget build(BuildContext context) {
    final it = item;
    return Material(
      color: C.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: done ? C.greenDark : C.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(lazy ? 'Belajar hari ini · 2 menit' : 'Belajar hari ini · 15 menit',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
            if (it != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  border: Border.all(color: C.border),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(sourceLabel[it.source]!,
                    style: const TextStyle(fontSize: 11, color: C.soft)),
              ),
            IconButton(
              tooltip: 'Daftar tugas belajar',
              onPressed: onOpenList,
              icon: const Icon(Icons.list_alt, color: C.muted, size: 22),
            ),
          ]),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              it?.text ?? 'Daftar tugas kosong. Ketuk ikon daftar untuk menambah.',
              style: TextStyle(
                fontSize: 14, height: 1.4,
                color: done ? C.muted : C.text,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (lazy && !done)
            const Padding(
              padding: EdgeInsets.only(top: 6, right: 8),
              child: Text('Mode malas: baca tugasnya, kerjakan 2 menit, boleh berhenti.',
                  style: TextStyle(fontSize: 12, color: C.amber)),
            ),
          const SizedBox(height: 12),
          Row(children: [
            if (!done && it != null)
              OutlinedButton.icon(
                onPressed: onShuffle,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Ganti'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: C.soft, side: const BorderSide(color: C.border)),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: done
                  ? TextButton.icon(
                      onPressed: onDone,
                      icon: const Icon(Icons.check_circle, color: C.green, size: 18),
                      label: const Text('Selesai (ketuk untuk batal)',
                          style: TextStyle(color: C.green)),
                    )
                  : FilledButton.icon(
                      onPressed: it == null ? null : onDone,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Selesai'),
                      style: FilledButton.styleFrom(foregroundColor: C.bg),
                    ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard();
  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Izinkan baca waktu Instagram',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        const Text(
          'Supaya waktu Instagram tercatat otomatis, izinkan "Akses data penggunaan" untuk '
          'aplikasi ini. Datanya hanya disimpan di HP Anda.',
          style: TextStyle(fontSize: 13, color: C.soft),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: Usage.openSettings, child: const Text('Buka pengaturan')),
      ]),
    );
  }
}

class _InstagramCard extends StatelessWidget {
  const _InstagramCard(this.today, this.yesterday, this.onSetLimit);
  final Day today, yesterday;
  final void Function(int) onSetLimit;

  Future<void> _pickLimit(BuildContext context) async {
    final m = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: C.surface,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Batas Instagram per hari', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          for (final v in [30, 60, 90, 120, 180])
            ListTile(
              title: Text(fmtMin(v)),
              trailing: v == today.limit ? const Icon(Icons.check, color: C.green) : null,
              onTap: () => Navigator.pop(context, v),
            ),
        ]),
      ),
    );
    if (m != null) onSetLimit(m);
  }

  @override
  Widget build(BuildContext context) {
    final used = today.igMinutes ?? 0;
    final limit = today.limit;
    final over = used > limit;
    final y = yesterday.igMinutes;
    String compare = '';
    if (y != null) {
      final diff = y - used;
      compare = diff >= 0 ? '${fmtMin(diff)} lebih sedikit' : '${fmtMin(-diff)} lebih banyak';
    }

    return Panel(
      onTap: () => _pickLimit(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
                color: const Color(0xFF2A2113), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.camera_alt_outlined, size: 20, color: C.amber),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Instagram hari ini', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              Text('Dibaca otomatis · ketuk untuk ubah batas',
                  style: TextStyle(fontSize: 12, color: C.muted)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: over ? const Color(0xFF2A2113) : const Color(0xFF12281F),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(over ? 'Lewat batas' : 'Aman',
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: over ? C.amber : C.green)),
          ),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic,
            children: [
          Text(fmtMin(used), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
          const SizedBox(width: 6),
          Text('dari batas ${fmtMin(limit)}', style: const TextStyle(fontSize: 13, color: C.muted)),
        ]),
        const SizedBox(height: 10),
        Bar(used / limit, color: over ? C.amber : C.green),
        const SizedBox(height: 10),
        Text.rich(TextSpan(style: const TextStyle(fontSize: 13, color: C.soft), children: [
          TextSpan(text: over ? 'Lewat ${fmtMin(used - limit)}. ' : 'Sisa ${fmtMin(limit - used)}. '),
          if (y != null) TextSpan(text: 'Kemarin ${fmtMin(y)}: '),
          if (y != null)
            TextSpan(
                text: compare,
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: y >= used ? C.green : C.amber)),
        ])),
      ]),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile(this.task, this.done, this.onTap, {this.lazy = false});
  final Task task;
  final bool done, lazy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: C.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: done ? C.greenDark : C.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 28, height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? C.green : Colors.transparent,
                border: Border.all(color: done ? C.green : const Color(0xFF5A616C), width: 2),
              ),
              child: done ? const Icon(Icons.check, size: 16, color: C.bg) : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(lazy ? task.miniLabel : task.label,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(lazy ? task.miniHint : task.hint,
                    style: const TextStyle(fontSize: 12, color: C.muted)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
