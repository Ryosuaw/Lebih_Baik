import 'package:flutter/material.dart';

/// Warna aplikasi (sama dengan mockup).
class C {
  static const bg = Color(0xFF0F1115);
  static const surface = Color(0xFF181B21);
  static const nav = Color(0xFF14171C);
  static const border = Color(0xFF262A32);
  static const text = Color(0xFFE6E8EB);
  static const soft = Color(0xFFC4C9D1);
  static const muted = Color(0xFF9AA1AC);
  static const green = Color(0xFF34D399);
  static const greenDark = Color(0xFF2F6B52);
  static const amber = Color(0xFFF5A524);
  static const empty = Color(0xFF3A3F48);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: C.green, secondary: C.amber, surface: C.surface, onSurface: C.text,
    ),
    scaffoldBackgroundColor: C.bg,
  );
  return base.copyWith(
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: C.nav,
      indicatorColor: Color(0xFF12281F),
    ),
  );
}

/// Kotak dasar berbingkai.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = 18, this.onTap});
  final Widget child;
  final double padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: C.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: C.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      ),
    );
  }
}

/// Judul kecil huruf kapital.
class Caps extends StatelessWidget {
  const Caps(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      style: const TextStyle(
          fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1, color: C.muted));
}

/// Bar progres tipis.
class Bar extends StatelessWidget {
  const Bar(this.value, {super.key, this.color = C.green});
  final double value;
  final Color color;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          value: value.clamp(0.0, 1.0), minHeight: 8,
          backgroundColor: C.border, color: color,
        ),
      );
}
