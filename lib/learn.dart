import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

/// Sumber tugas belajar.
enum Source { kuliah, porto, semangat }

const sourceLabel = {
  Source.kuliah: 'Kuliah',
  Source.porto: 'Porto',
  Source.semangat: 'Lagi semangat',
};

class LearnItem {
  LearnItem(this.id, this.text, this.source);
  final String id, text;
  final Source source;

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'source': source.name};
  static LearnItem fromJson(Map<String, dynamic> m) =>
      LearnItem(m['id'] as String, m['text'] as String, Source.values.byName(m['source'] as String));
}

/// Daftar awal: tugas kecil ±15 menit, supaya tidak perlu mikir mau belajar apa.
final _seed = <(Source, String)>[
  (Source.kuliah, 'Buka tugas yang deadline-nya paling dekat, kerjakan 1 bagian saja.'),
  (Source.kuliah, 'Tulis 3 poin penting dari materi kuliah minggu ini.'),
  (Source.kuliah, 'Baca ulang catatan 1 mata kuliah, tandai 1 hal yang belum paham.'),
  (Source.kuliah, 'Cari 1 video (maks. 15 menit) tentang materi yang belum paham.'),
  (Source.kuliah, 'Data Mining: jelaskan 1 operator Altair yang pernah dipakai, dengan kata sendiri.'),
  (Source.kuliah, 'Masukkan semua deadline minggu ini ke Google Calendar.'),
  (Source.kuliah, 'Rapikan 1 folder tugas kuliah: beri nama file yang jelas.'),
  (Source.porto, 'Baca fungsi hasPermission di MainActivity.kt, tulis 1 kalimat artinya.'),
  (Source.porto, 'Ubah 1 warna di theme.dart, jalankan, lihat hasilnya.'),
  (Source.porto, 'Baca fungsi streak di data.dart: kapan hari beruntun putus?'),
  (Source.porto, 'Cari tahu: apa itu MethodChannel di Flutter? Tulis 2 kalimat.'),
  (Source.porto, 'Baca _TaskTile di today_screen.dart: bagian mana yang membuat centang hijau?'),
  (Source.porto, 'Tulis 3 kalimat cerita aplikasi ini untuk README: masalah, solusi, hasil.'),
  (Source.porto, 'Pelajari 1 widget Flutter (Row, Column, atau Stack) dari dokumentasi resmi.'),
  (Source.porto, 'Pelajari 1 perintah git (status, add, commit), lalu coba sekali.'),
  (Source.porto, 'Tambah 1 tes kecil di test/widget_test.dart (contoh: fmtMin(5)).'),
  (Source.semangat, 'Tulis 3 hal yang bikin penasaran akhir-akhir ini.'),
  (Source.semangat, 'Pilih 1 hal dari daftar "Lagi semangat", cari 1 artikel tentangnya.'),
  (Source.semangat, 'Tonton 1 video tentang orang yang membangun sesuatu dari nol, catat 1 pelajaran.'),
  (Source.semangat, 'Tulis 1 ide proyek kecil, walau terdengar konyol.'),
];

class Learn {
  Learn(this._p);
  final SharedPreferences _p;
  final _rnd = Random();

  List<LearnItem> get items {
    final raw = _p.getString('learn_items');
    if (raw == null) {
      return [for (var i = 0; i < _seed.length; i++) LearnItem('s$i', _seed[i].$2, _seed[i].$1)];
    }
    return (jsonDecode(raw) as List).map((e) => LearnItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _save(List<LearnItem> l) =>
      _p.setString('learn_items', jsonEncode(l.map((e) => e.toJson()).toList()));

  Future<void> add(String text, Source s) =>
      _save([...items, LearnItem('u${DateTime.now().millisecondsSinceEpoch}', text, s)]);

  Future<void> remove(String id) => _save(items.where((e) => e.id != id).toList());

  /// Kapan terakhir tugas ini diselesaikan (untuk menghindari mengulang yang baru dikerjakan).
  String? lastDone(String id) => _p.getString('learn_last_$id');

  /// Tugas hari ini. Dipilih sekali per hari lalu disimpan, jadi tidak berubah saat aplikasi dibuka ulang.
  LearnItem? today() {
    final l = items;
    if (l.isEmpty) return null;
    final key = 'learn_${dayKey(DateTime.now())}';
    final id = _p.getString(key);
    final found = l.where((e) => e.id == id);
    if (found.isNotEmpty) return found.first;
    final pick = _pick(l, exclude: null);
    _p.setString(key, pick.id);
    return pick;
  }

  /// "Ganti": ambil tugas lain, diutamakan yang belum pernah / paling lama tidak dikerjakan.
  Future<void> shuffle() async {
    final l = items;
    if (l.length < 2) return;
    final pick = _pick(l, exclude: today()?.id);
    await _p.setString('learn_${dayKey(DateTime.now())}', pick.id);
  }

  LearnItem _pick(List<LearnItem> l, {String? exclude}) {
    final pool = l.where((e) => e.id != exclude).toList();
    // Belum pernah dikerjakan dulu; kalau semua sudah, ambil dari separuh yang paling lama.
    final fresh = pool.where((e) => lastDone(e.id) == null).toList();
    if (fresh.isNotEmpty) return fresh[_rnd.nextInt(fresh.length)];
    pool.sort((a, b) => lastDone(a.id)!.compareTo(lastDone(b.id)!));
    final old = pool.take((pool.length / 2).ceil()).toList();
    return old[_rnd.nextInt(old.length)];
  }

  Future<void> markDone(String id, bool done) async {
    final k = 'learn_last_$id';
    done ? await _p.setString(k, dayKey(DateTime.now())) : await _p.remove(k);
  }
}
