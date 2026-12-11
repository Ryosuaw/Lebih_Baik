import 'package:flutter_test/flutter_test.dart';
import 'package:lebih_baik/data.dart';
import 'package:lebih_baik/learn.dart';
import 'package:shared_preferences/shared_preferences.dart';

Day _d(int ago, {int? ig, Set<String> done = const {}}) {
  final n = DateTime.now();
  return Day(DateTime(n.year, n.month, n.day - ago), ig, done, 90);
}

void main() {
  test('skor: Instagram di bawah batas dihitung otomatis', () {
    expect(_d(0, ig: 60).score, 1);
    expect(_d(0, ig: 120, done: {'olahraga'}).score, 1);
    expect(_d(0, ig: 30, done: {'olahraga', 'belajar'}).score, 3);
    expect(_d(0).score, 0); // data Instagram tidak ada = belum tercapai
  });

  test('hari beruntun: hari ini yang belum selesai tidak memutus rantai', () {
    final days = [
      _d(3, ig: 200),
      _d(2, ig: 60, done: {'belajar'}),
      _d(1, ig: 80, done: {'olahraga'}),
      _d(0, ig: 10),
    ];
    expect(streak(days), 2);
    days[3] = _d(0, ig: 10, done: {'belajar'});
    expect(streak(days), 3);
  });

  test('jangan putus 2 kali: bolos 1 hari dimaafkan, 2 hari berturut-turut putus', () {
    final ok = {'olahraga', 'belajar'};
    // berhasil, bolos, berhasil, (hari ini belum) -> 2, satu bolos dimaafkan
    var days = [_d(3, done: ok), _d(2, ig: 200), _d(1, done: ok), _d(0, ig: 200)];
    expect(streak(days), 2);
    // berhasil, bolos, bolos, hari ini berhasil -> putus, hanya hari ini
    days = [_d(3, done: ok), _d(2, ig: 200), _d(1, ig: 200), _d(0, done: ok)];
    expect(streak(days), 1);
    // kemarin bolos: rantai masih ada, tapi hari ini wajib kembali
    days = [_d(2, done: ok), _d(1, ig: 200), _d(0, ig: 200)];
    expect(streak(days), 1);
    expect(yesterdayMissed(days), isTrue);
  });

  test('belajar hari ini: tetap sama, Ganti memberi tugas lain, daftar bisa ditambah', () async {
    SharedPreferences.setMockInitialValues({});
    final learn = Learn(await SharedPreferences.getInstance());
    final first = learn.today()!;
    expect(learn.today()!.id, first.id); // dibuka ulang = tugas sama
    await learn.shuffle();
    expect(learn.today()!.id, isNot(first.id));
    final n = learn.items.length;
    await learn.add('Coba bot Telegram', Source.semangat);
    expect(learn.items.length, n + 1);
    await learn.remove(learn.items.last.id);
    expect(learn.items.length, n);
  });

  test('format menit', () {
    expect(fmtMin(45), '45 m');
    expect(fmtMin(72), '1 j 12 m');
    expect(fmtMin(125), '2 j 05 m');
  });
}
