# APNEO

Aplikasi Flutter untuk melihat dan memesan sesi kursus freediving. Buat booking, lihat slot dan peserta, buka tiket, bagikan jadwal, atau batalkan booking sebelum sesi dimulai. Profil dan riwayat memakai data demo lokal di SQLite. Akun pada satu instalasi berbagi dataset, sementara instalasi pada perangkat berbeda punya database masing-masing.

## Menjalankan aplikasi

```powershell
flutter pub get
flutter doctor
flutter devices
flutter run -d <ID_PERANGKAT_ANDROID>
```

Gunakan username `raka` dan kata sandi `arus123`. Tombol **Isi akun demo** mengisi formulir untuk akun tersebut. Akun `naya` memakai kata sandi yang sama dan bisa dipakai untuk menunjukkan bahwa satu booking memengaruhi slot yang dilihat akun lain pada instalasi yang sama. Semua nama peserta, lokasi, dan jadwal pada dataset berfungsi sebagai contoh. Tanggal sesi dibuat relatif terhadap hari pertama kali database dibuka dan ditampilkan dalam WIB.

Untuk melihat aplikasi di Chrome, jalankan `flutter run -d chrome`. SQLite di Chrome memakai WebAssembly dan IndexedDB. `web/sqlite3.wasm` dan `web/sqflite_sw.js` sudah disertakan. Buat ulang dengan `dart run sqflite_common_ffi_web:setup --force` setelah memperbarui dependensi SQLite web. Di Chrome, tombol tiket membuka halaman Flutter dan tombol bagikan menyalin jadwal. Kedua perilaku Android untuk tugas perlu didemokan dari aplikasi Android. [Dokumentasi SQLite untuk web](https://pub.dev/documentation/sqflite_common_ffi_web/latest/)

## Eksperimen Kelompok 2 — Activities and Intents

**Pertanyaan eksperimen.** Jika judul, waktu, dan lokasi sesi yang sama dikirim melalui dua jenis intent, bagaimana Android memilih penerimanya dan bagaimana mahasiswa dapat memeriksa bahwa data terkirim dengan benar?

**Hipotesis.** Intent eksplisit membuka `TicketActivity` karena kode menunjuk langsung ke kelas tersebut. Intent implisit `ACTION_SEND` dengan MIME `text/plain` membuka pemilih aplikasi karena penerima dipilih berdasarkan aksi dan tipe data. Kedua jalur membawa jadwal yang sama. Jalur tiket juga menerima kode booking untuk tampilan internal.

### Lingkungan dan data

- Acuan pengembangan memakai Flutter stable 3.47.9, Dart 3.13.7, Android SDK API 36, JDK 21, Gradle 9.3.1, Sqflite 2.4.6, dan VS Code. Saat merekam, catat versi Android aktual, model perangkat atau AVD, serta aplikasi penerima yang digunakan. `flutter doctor -v` dan `adb shell getprop ro.build.version.release` menyediakan informasi itu.
- Pada database baru, sesi **Dasar Freedive di Kolam** mulai dengan dua peserta dari kapasitas empat. Masuk sebagai `raka`, buka **Sesi → Kolam → Dasar Freedive di Kolam**, lalu pilih **Booking sesi**. Pastikan slot tersisa berubah dari dua menjadi satu dan nama akun tampil di peserta. Buka **Booking → Akan datang** dan pakai booking itu untuk kedua skenario.
- Untuk melihat log demo, jalankan `adb logcat -s ApneoIntent:I` di terminal lain. Kalau mau mengulang dari awal, buka detail sesi, batalkan booking, lalu booking lagi. Pakai satu booking yang sama untuk kedua skenario.

### Prosedur dan bukti

1. **A — Buka tiket.** Tap **Buka tiket** pada kartu booking. Catat layar yang terbuka, salin judul, jadwal, lokasi, dan kode, lalu tekan kembali. Cocokkan dengan data di detail sesi. Ambil tangkapan layar tiket dan log `TicketActivity received session extras`.
2. **B — Bagikan jadwal.** Pada kartu yang sama, tap **Bagikan jadwal**. Ambil tangkapan layar pemilih Android. Pilih aplikasi catatan atau buka draf pesan dan cocokkan judul, jadwal, serta lokasi dengan skenario A. Simpan tangkapan layar draf tanpa mengirimnya dan catat log `Implicit share requested: ACTION_SEND text/plain`.
3. Ulangi kedua skenario dan catat jumlah pengulangan. Untuk tiap percobaan, rekam jenis intent, Activity atau aplikasi yang menerima, tiga data jadwal yang cocok atau berbeda, dan apakah tombol kembali mengembalikan pengguna ke booking. Pisahkan hasil yang diamati dari hipotesis.
4. Kaitkan hasil dengan peran Activity, tujuan eksplisit, aksi dan MIME type, `Intent` extras, serta pemilih aplikasi Android. Jelaskan keterbatasannya. Hasil pemilih bergantung pada versi Android dan aplikasi yang terpasang. Dataset serta login bersifat lokal dan memakai akun fiktif untuk praktikum. [Intent Android](https://developer.android.com/guide/components/intents-filters) · [Flutter platform channels](https://docs.flutter.dev/platform-integration/platform-channels)

Kode Android berada di `MainActivity.kt` dan `TicketActivity.kt`. Tombol Flutter meneruskan data lewat `lib/ticket_actions.dart`. Tiket internal terdaftar dengan `exported=false`. Tombol bagikan mengirim teks jadwal ke pemilih Android, tanpa kode booking atau data anggota.

`flutter test` memeriksa bahwa kedua tombol mengirim judul, jadwal, dan tempat yang sama ke platform channel, dan hanya tombol tiket mengirim kode booking. Pengamatan perilaku Activity dan pemilih aplikasi dilakukan pada perangkat Android.

### Usulan pembagian video (12 menit)

- **00:00–02:00 — Pembuka.** Perkenalan, masalah, pertanyaan, dan hipotesis.
- **02:00–04:30 — Persiapan.** Lingkungan Android, data awal, dan alur booking yang menjadi kontrol kedua percobaan.
- **04:30–08:15 — Demo.** Demo langsung A dan B dari booking yang sama, termasuk layar tiket, pemilih, dan penerima draf.
- **08:15–12:00 — Analisis.** Bandingkan catatan hasil dan Logcat, jelaskan kaitan konsep, keterbatasan, lalu simpulkan.

Sebutkan nama dan peran saat membuka bagian masing-masing. Masukkan bukti pengujian Android yang benar-benar direkam dan tautan video yang bisa diakses ke laporan PDF.
