import 'package:flutter/material.dart';

import '../learn.dart';
import '../theme.dart';

/// Daftar tugas belajar: tambah (termasuk ide "Lagi semangat") atau hapus (geser ke samping).
class LearnListScreen extends StatefulWidget {
  const LearnListScreen({super.key, required this.learn});
  final Learn learn;
  @override
  State<LearnListScreen> createState() => _LearnListScreenState();
}

class _LearnListScreenState extends State<LearnListScreen> {
  Future<void> _add() async {
    final text = TextEditingController();
    var source = Source.semangat;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.surface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            const Text('Tugas belajar baru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text('Buat sekecil mungkin, sekitar 15 menit.',
                style: TextStyle(fontSize: 13, color: C.muted)),
            const SizedBox(height: 12),
            TextField(
              controller: text,
              autofocus: true,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(
                hintText: 'Contoh: cari tahu cara kerja bot Telegram',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              for (final s in Source.values)
                ChoiceChip(
                  label: Text(sourceLabel[s]!),
                  selected: source == s,
                  onSelected: (_) => setSheet(() => source = s),
                ),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, text.text.trim().isNotEmpty),
                style: FilledButton.styleFrom(foregroundColor: C.bg),
                child: const Text('Simpan'),
              ),
            ),
          ]),
        ),
      ),
    );
    if (ok == true) {
      await widget.learn.add(text.text.trim(), source);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.learn.items;
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas belajar'), backgroundColor: C.bg),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        foregroundColor: C.bg,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              'Aplikasi memilih 1 tugas tiap hari, mendahulukan yang belum pernah dikerjakan. '
              'Geser tugas ke samping untuk menghapus.',
              style: TextStyle(fontSize: 13, color: C.muted),
            ),
          ),
          for (final s in Source.values) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
              child: Caps('${sourceLabel[s]!} (${items.where((e) => e.source == s).length})'),
            ),
            for (final it in items.where((e) => e.source == s))
              Dismissible(
                key: ValueKey(it.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete_outline, color: C.amber),
                ),
                onDismissed: (_) async {
                  await widget.learn.remove(it.id);
                  setState(() {});
                },
                child: Card(
                  color: C.surface,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: C.border),
                  ),
                  child: ListTile(
                    title: Text(it.text, style: const TextStyle(fontSize: 14)),
                    trailing: widget.learn.lastDone(it.id) == null
                        ? null
                        : const Icon(Icons.check, color: C.green, size: 18),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
