import 'package:flutter/material.dart';

import 'data.dart';
import 'screens/learn_list_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'theme.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '0,1% Lebih Baik',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const Home(),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  Store? _store;
  bool _permission = false;
  List<int> _fresh = [];
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Muat ulang setiap kali aplikasi dibuka lagi (misalnya setelah dari Instagram atau Setelan).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final store = _store ?? await Store.open();
    final ok = await Usage.hasPermission();
    var fresh = <int>[];
    if (ok) {
      fresh = await Usage.minutesPerDay(instagramPackage, days: 7);
      // Simpan supaya riwayat tetap ada walau Android menghapusnya.
      final days = buildDays(store, fresh, n: 7);
      for (final d in days) {
        if (d.igMinutes != null) await store.saveIg(d.date, d.igMinutes!);
      }
    }
    if (!mounted) return;
    setState(() {
      _store = store;
      _permission = ok;
      _fresh = fresh;
    });
  }

  Future<void> _toggle(String id) async {
    final store = _store!;
    final now = DateTime.now();
    final wasDone = store.doneOn(now).contains(id);
    await store.toggle(now, id);
    // Belajar: catat tugas mana yang dikerjakan, supaya tidak cepat terulang.
    final item = store.learn.today();
    if (id == 'belajar' && item != null) await store.learn.markDone(item.id, !wasDone);
    setState(() {});
  }

  Future<void> _shuffleLearn() async {
    await _store!.learn.shuffle();
    setState(() {});
  }

  Future<void> _openLearnList() async {
    await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => LearnListScreen(learn: _store!.learn)));
    setState(() {});
  }

  Future<void> _setLimit(int m) async {
    await _store!.setLimit(m);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    if (store == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final week = buildDays(store, _fresh, n: 7);
    final month = buildDays(store, _fresh, n: 60);
    final pages = [
      TodayScreen(
        today: week.last,
        yesterday: week[week.length - 2],
        streak: streak(month),
        permission: _permission,
        onToggle: _toggle,
        onSetLimit: _setLimit,
        learnItem: store.learn.today(),
        onShuffleLearn: _shuffleLearn,
        onOpenLearnList: _openLearnList,
        lazy: store.lazyOn(DateTime.now()),
        onSetLazy: (v) async {
          await store.setLazy(DateTime.now(), v);
          setState(() {});
        },
        missedYesterday: yesterdayMissed(month),
      ),
      ProgressScreen(week: week, lastWeek: buildDays(store, _fresh, n: 14).take(7).toList()),
    ];
    return Scaffold(
      body: SafeArea(child: RefreshIndicator(onRefresh: _load, child: pages[_tab])),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.check_circle_outline),
              selectedIcon: Icon(Icons.check_circle),
              label: 'Hari ini'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Progres'),
        ],
      ),
    );
  }
}
