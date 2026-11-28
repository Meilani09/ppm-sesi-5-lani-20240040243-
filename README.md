# NusaEvent Hub (Tugas Sesi 5)

Aplikasi Flutter (Material 3) untuk seminar dan workshop kampus. Pengguna dapat melihat daftar seminar, menjelajahi galeri poster dan denah venue, lalu mendaftar dan mengelola tiket dalam satu aplikasi.

## Fitur

### Tab Seminar
- Daftar seminar dengan `ListView.builder` dan kartu yang dapat diketuk (`InkWell`).
- Filter kategori (AI, Mobile, IoT, Cybersecurity) lewat chip cepat dan `BottomSheet` filter, termasuk opsi "Hanya seminar gratis".
- Detail seminar dalam `BottomSheet`: jadwal, lokasi, harga, deskripsi, dan indikator kuota.
- Efek interaktif pada kartu: animasi masuk bertahap, mengecil saat ditekan, terangkat saat di-hover, dan bar kuota yang terisi dengan animasi.

### Tab Galeri & Denah
- Galeri poster dengan `GridView.builder` yang responsif (2 sampai 4 kolom). Poster dapat dibuka dalam dialog.
- Denah venue dengan `InteractiveViewer`: cubit untuk zoom, geser untuk menjelajah, tombol perbesar/perkecil/reset, dan ketuk ruangan untuk melihat detail.

### Formulir Pendaftaran
- `Form` dengan `GlobalKey<FormState>` dan validasi di setiap isian.
- Tipe peserta (Mahasiswa, Dosen, Umum), `showDatePicker` untuk tanggal kehadiran, pilihan seminar kit, slider donasi, dan persetujuan tata tertib.
- Ringkasan biaya yang dihitung otomatis, indikator loading saat memproses, dan `SnackBar` setelah berhasil.

### Tab Tiket
- Kartu tiket dengan kode unik berformat `NEH-xxxxx`.
- Geser ke kiri (`Dismissible`) atau tekan tombol **Batalkan**, lalu konfirmasi lewat `AlertDialog`.
- Aksi **URUNGKAN** pada `SnackBar` untuk memulihkan tiket yang baru dibatalkan.

## Aturan Validasi

| Isian | Aturan |
|---|---|
| Nama lengkap | Wajib, minimal 3 karakter, hanya huruf, spasi, titik, apostrof, dan tanda hubung |
| NIM / NIDN | Wajib untuk Mahasiswa dan Dosen, 8 sampai 12 digit angka; opsional untuk Umum |
| Email | Wajib dan berformat email yang valid |
| WhatsApp | Wajib, format `08xx`, `62xx`, atau `+628xx` (10 sampai 13 digit) |
| Tanggal kehadiran | Wajib dipilih, dalam rentang tanggal seminar |
| Tata tertib | Checkbox wajib dicentang |

Total pembayaran = harga tiket seminar + harga seminar kit + donasi.

| Seminar kit | Harga |
|---|---|
| Tanpa Kit | Rp 0 |
| Kit Basic | Rp 25.000 |
| Kit Premium | Rp 60.000 |

Donasi dipilih dengan slider dari Rp 0 sampai Rp 100.000.

## Tema

Palet **Electric Festival**: indigo elektrik, kuning-oranye, dan cyan di atas latar lavender (mode terang) atau navy-violet (mode gelap). Mode tampilan mengikuti pengaturan sistem.

| Peran | Mode terang | Mode gelap |
|---|---|---|
| Primary | `#4F3FE8` | `#A89BFF` |
| Secondary | `#FF9F1C` | `#FFC247` |
| Tertiary | `#0E7490` | `#4FE0D0` |
| Latar | `#F4F2FF` | `#0E0B24` |

Warna kategori: AI (fuchsia), Mobile (biru), IoT (hijau emerald), Cybersecurity (merah rose).

`AppColors` dan `AppTheme` berada di `main.dart`.

## Struktur Folder

```
lib/
├── models/
│   ├── event_item.dart
│   └── registration_ticket.dart
├── data/
│   └── sample_events.dart
├── widgets/
│   ├── event_card.dart
│   ├── filter_bottom_sheet.dart
│   └── venue_map_viewer.dart
├── screens/
│   ├── home_events_screen.dart
│   ├── event_registration_screen.dart
│   └── registered_tickets_screen.dart
└── main.dart
```

| Berkas | Isi |
|---|---|
| `models/event_item.dart` | `EventItem`, enum `EventCategory`, serta fungsi `formatRupiah`, `formatDate`, dan `formatDateRange` |
| `models/registration_ticket.dart` | `RegistrationTicket`, enum `ParticipantType` dan `SeminarKit` |
| `data/sample_events.dart` | 8 seminar contoh; tanggalnya relatif terhadap hari ini agar selalu bisa dipilih di date picker |
| `widgets/event_card.dart` | `CategoryTag`, `EventCard`, `EventPoster` |
| `widgets/filter_bottom_sheet.dart` | `EventFilter` dan `BottomSheet` filter |
| `widgets/venue_map_viewer.dart` | Denah venue interaktif |
| `screens/home_events_screen.dart` | Layar utama dengan tiga tab |
| `screens/event_registration_screen.dart` | Formulir pendaftaran |
| `screens/registered_tickets_screen.dart` | Isi tab Tiket |
| `main.dart` | Titik masuk aplikasi, `AppColors`, dan `AppTheme` |

## Cara Menjalankan

Prasyarat: Flutter SDK dengan Dart `^3.5.0`.

1. Buat folder platform (Android, iOS, web, dan lainnya) di dalam folder proyek:
   ```bash
   flutter create --org com.nusaputra.ppm --project-name tugas_sesi_5 .
   ```
   Jika ditanya soal berkas yang sudah ada, pertahankan berkas milikmu.
2. Pasang dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan aplikasi:
   ```bash
   flutter run
   ```
   Untuk menjalankan di browser Chrome:
   ```bash
   flutter run -d chrome
   ```
4. (Opsional) Jalankan pengujian:
   ```bash
   flutter test
   ```

## Pengujian

`test/widget_test.dart` berisi dua pengujian:
- Total pembayaran tiket sama dengan harga seminar ditambah seminar kit dan donasi.
- Aplikasi menampilkan daftar seminar, dan filter kategori AI menyisakan 2 kartu.

## Data

Aplikasi memakai data contoh lokal (tanpa server dan tanpa penyimpanan permanen). Tiket yang didaftarkan tersimpan di memori dan hilang saat aplikasi ditutup.
