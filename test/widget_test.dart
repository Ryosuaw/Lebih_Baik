import 'package:flutter_test/flutter_test.dart';
import 'package:lebih_baik/data.dart';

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

  test('format menit', () {
    expect(fmtMin(45), '45 m');
    expect(fmtMin(72), '1 j 12 m');
    expect(fmtMin(125), '2 j 05 m');
  });
}
