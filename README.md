# 0,1% Lebih Baik

Aplikasi Android untuk memperbaiki kebiasaan sedikit demi sedikit: kurangi scroll Instagram, olahraga, dan belajar. Saya membuatnya untuk diri sendiri, karena saya bisa menghabiskan sekitar 4 jam sehari di Instagram, sering tidur jam 2 pagi, dan semangat belajar saya datang tidak menentu.

Prinsipnya: kalau hari ini belum bisa 1% lebih baik, 0,1% pun cukup.

> Tangkapan layar menyusul.

## Masalah yang ingin saya selesaikan

- **Lupa waktu saat scroll.** Saya baru sadar sudah berjam-jam setelah melihat menu Kesejahteraan digital, dan saat itu sudah terlambat.
- **"Belajar" terlalu umum.** Kalau target hanya "belajar 15 menit", saya bingung harus mulai dari mana, lalu tidak mulai sama sekali.
- **Malas datang dan pergi.** Aplikasi kebiasaan biasa langsung mereset hari beruntun ke 0 setelah satu hari bolos, dan saya jadi berhenti memakainya.
- **Pelupa.** Mencatat manual setiap hari tidak akan bertahan.

## Fitur

| Fitur | Cara kerja |
|---|---|
| **Waktu Instagram otomatis** | Aplikasi membaca catatan pemakaian Android langsung dari sistem. Saya tidak perlu mengetik apa pun. Ketuk kartunya untuk mengubah batas harian (bawaan 1 j 30 m). |
| **Belajar hari ini** | Aplikasi memilih satu tugas konkret sekitar 15 menit dari daftar *Kuliah*, *Porto*, dan *Lagi semangat*. Tombol **Ganti** mengambil tugas lain dan mendahulukan yang belum pernah dikerjakan. Daftarnya bisa ditambah atau dihapus. |
| **Mode "Lagi malas"** | Satu ketukan mengecilkan target: olahraga jadi 1 push-up, belajar jadi 2 menit. Target versi kecil tetap dihitung, karena memulai adalah bagian tersulit. |
| **Jangan putus 2 kali** | Bolos satu hari dimaafkan. Hari beruntun baru putus kalau saya bolos dua hari berturut-turut. |
| **Progres mingguan** | Grafik Instagram 7 hari dengan garis batas, rata-rata dibanding minggu lalu, dan kotak target per hari. |

Satu hari dihitung berhasil kalau 2 dari 3 target tercapai: olahraga, belajar, dan Instagram di bawah batas (yang terakhir tercentang otomatis).

## Privasi

Aplikasi hanya meminta satu izin, `PACKAGE_USAGE_STATS`, untuk membaca waktu pemakaian. Aplikasi **tidak punya izin internet**, jadi data tidak bisa keluar dari HP. Semua tersimpan lokal lewat `shared_preferences`.

## Bagian teknis yang menarik

**Membaca waktu pemakaian tanpa paket pihak ketiga.** Flutter tidak bisa membaca data pemakaian Android secara langsung. Saya menulis jembatan sendiri di Kotlin ([`MainActivity.kt`](android/app/src/main/kotlin/com/naskala/lebih_baik/MainActivity.kt)) dan memanggilnya dari Dart lewat `MethodChannel`.

Saya menghitung menit dari kejadian mentah `ACTIVITY_RESUMED` dan `ACTIVITY_PAUSED`, karena `queryUsageStats` harian sering memakai rentang waktu yang tidak mulai dari tengah malam. Kasus yang ikut ditangani:

- Instagram punya beberapa layar (activity). Waktu dihitung dari layar pertama tampil sampai layar terakhir tertutup, jadi perpindahan antarlayar tidak terhitung dua kali.
- Instagram yang sudah terbuka sebelum tengah malam tetap terhitung mulai pukul 00:00.
- Instagram yang masih terbuka sekarang terhitung sampai detik ini.

Saya mencocokkan hasilnya dengan menghitung ulang dari log `dumpsys usagestats` HP saya. Aplikasi menunjukkan 24 menit, hitungan ulang 24,8 menit (aplikasi membulatkan ke bawah).

**Riwayat tidak hilang.** Android menghapus log pemakaian lama setelah beberapa hari, jadi aplikasi menyimpan menit tiap hari dan memakai nilai terbesar antara data Android dan simpanan.

## Struktur kode

```
lib/
  main.dart                  navigasi, memuat data saat aplikasi dibuka lagi
  data.dart                  Usage (MethodChannel), Store, skor harian, hari beruntun
  learn.dart                 daftar & pemilihan tugas "Belajar hari ini"
  theme.dart                 warna & komponen dasar
  screens/
    today_screen.dart        layar Hari ini
    progress_screen.dart     layar Progres
    learn_list_screen.dart   kelola daftar tugas belajar
android/.../MainActivity.kt  pembaca waktu pemakaian (Kotlin)
test/widget_test.dart        tes skor, hari beruntun, format waktu, tugas belajar
```

## Menjalankan

Butuh Flutter (Dart SDK ^3.11) dan HP Android.

```bash
flutter pub get
flutter test
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Saat pertama dibuka, ketuk **Buka pengaturan** lalu izinkan **Akses data penggunaan** untuk *0,1% Lebih Baik*.

`adb install -r` memperbarui aplikasi tanpa menghapus data. `flutter install` menghapus aplikasi lama lebih dulu, sehingga data dan izinnya ikut hilang.

## Rencana berikutnya

- Pengingat di jam yang saya pilih, misalnya "Belum olahraga. Cukup 1 push-up."
- Catatan malas: satu ketukan untuk mencatat penyebab malas (ngantuk, sedih, scroll), supaya polanya terlihat.
- Perkiraan jam tidur dari kapan layar terakhir mati dan pertama menyala.
- Catatan uang bulanan.

## Status

Saya memakai aplikasi ini sendiri sejak 12 Desember 2026. Hasilnya akan saya tulis di sini setelah beberapa minggu.
