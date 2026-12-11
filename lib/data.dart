import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'learn.dart';

const instagramPackage = 'com.instagram.android';

/// Membaca waktu pemakaian dari Android (lihat MainActivity.kt).
class Usage {
  static const _ch = MethodChannel('lebih_baik/usage');

  static Future<bool> hasPermission() async =>
      await _ch.invokeMethod<bool>('hasPermission') ?? false;

  static Future<void> openSettings() => _ch.invokeMethod('openSettings');

  /// Menit per hari, [days] hari terakhir; elemen terakhir = hari ini.
  static Future<List<int>> minutesPerDay(String package, {int days = 7}) async {
    final r = await _ch.invokeMethod<List<dynamic>>(
        'minutesPerDay', {'package': package, 'days': days});
    return (r ?? []).map((e) => (e as num).toInt()).toList();
  }
}

/// Target harian yang dicentang manual.
class Task {
  const Task(this.id, this.label, this.hint, this.miniLabel, this.miniHint);
  final String id, label, hint;

  /// Versi super kecil untuk hari "Lagi malas". Memulai itu bagian tersulit.
  final String miniLabel, miniHint;
}

const tasks = [
  Task('olahraga', 'Olahraga 10 menit',
      'Push-up, squat, plank. Pakai baju olahraga = sudah menang.',
      '1 push-up saja', 'Satu kali. Kalau mau lanjut, bonus.'),
  Task('belajar', 'Belajar 15 menit', 'Satu langkah kecil dari daftar "Lagi semangat".',
      'Belajar 2 menit', 'Baca tugasnya, kerjakan 2 menit. Boleh berhenti setelah itu.'),
];

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Penyimpanan lokal di HP (tidak dikirim ke mana pun).
class Store {
  Store(this._p);
  final SharedPreferences _p;

  static Future<Store> open() async => Store(await SharedPreferences.getInstance());

  /// Daftar & pilihan tugas "Belajar hari ini".
  late final learn = Learn(_p);

  // Batas Instagram per hari (menit).
  int get limit => _p.getInt('limit') ?? 90;
  Future<void> setLimit(int m) => _p.setInt('limit', m);

  // Mode "Lagi malas" per tanggal: target berubah jadi versi mini, tetap dihitung.
  bool lazyOn(DateTime d) => _p.getBool('lazy_${dayKey(d)}') ?? false;
  Future<void> setLazy(DateTime d, bool v) => _p.setBool('lazy_${dayKey(d)}', v);

  // Centang target per tanggal.
  Set<String> doneOn(DateTime d) => (_p.getStringList('done_${dayKey(d)}') ?? []).toSet();
  Future<void> toggle(DateTime d, String id) {
    final s = doneOn(d);
    s.contains(id) ? s.remove(id) : s.add(id);
    return _p.setStringList('done_${dayKey(d)}', s.toList());
  }

  // Simpan menit Instagram per hari, karena Android hanya menyimpan riwayat beberapa hari.
  int? igOn(DateTime d) => _p.getInt('ig_${dayKey(d)}');
  Future<void> saveIg(DateTime d, int m) => _p.setInt('ig_${dayKey(d)}', m);
}

/// Satu hari: menit Instagram + target yang tercapai.
class Day {
  Day(this.date, this.igMinutes, this.done, this.limit);
  final DateTime date;
  final int? igMinutes; // null = data tidak ada
  final Set<String> done;
  final int limit;

  bool get igOk => igMinutes != null && igMinutes! <= limit;
  int get score => done.length + (igOk ? 1 : 0); // dari 3
  bool get success => score >= 2; // cukup 2 dari 3 target untuk dihitung "hari berhasil"
}

/// Mengumpulkan [n] hari terakhir (terakhir = hari ini). [fresh] = menit dari Android.
List<Day> buildDays(Store s, List<int> fresh, {int n = 7}) {
  final today = DateTime.now();
  final out = <Day>[];
  for (var i = n - 1; i >= 0; i--) {
    final d = DateTime(today.year, today.month, today.day - i);
    final idx = fresh.length - 1 - i;
    // Hari lalu: ambil yang terbesar dari data Android & simpanan (riwayat Android bisa terhapus -> 0).
    final saved = s.igOn(d);
    final live = idx >= 0 ? fresh[idx] : null;
    final m = i == 0 ? (live ?? saved) : _maxOrNull(live, saved);
    out.add(Day(d, m, s.doneOn(d), s.limit));
  }
  return out;
}

int? _maxOrNull(int? a, int? b) => a == null ? b : (b == null ? a : (a > b ? a : b));

/// Hari beruntun yang "berhasil", dengan aturan "jangan putus 2 kali":
/// bolos 1 hari dimaafkan (tidak menambah, tidak memutus); bolos 2 hari berturut-turut = putus.
/// Hari ini belum selesai, jadi tidak memutus rantai.
int streak(List<Day> days) {
  var n = 0;
  var prevMissed = false;
  for (var i = days.length - 1; i >= 0; i--) {
    final isToday = i == days.length - 1;
    if (days[i].success) {
      n++;
      prevMissed = false;
    } else if (!isToday) {
      if (prevMissed) break;
      prevMissed = true;
    }
  }
  return n;
}

/// Kemarin bolos? Berarti hari ini wajib kembali supaya rantai tidak putus.
bool yesterdayMissed(List<Day> days) => days.length >= 2 && !days[days.length - 2].success;

String fmtMin(int m) => m < 60 ? '$m m' : '${m ~/ 60} j ${(m % 60).toString().padLeft(2, '0')} m';
