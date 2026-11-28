# NusaEvent Hub (Tugas Sesi 5)

Aplikasi Flutter (Material 3) untuk seminar & workshop kampus: daftar seminar,
galeri poster, denah venue interaktif, dan pendaftaran tiket.

## Cara Menjalankan
1. Buat folder platform (android/ios/dll):
   `flutter create --org com.nusaputra.ppm --project-name tugas_sesi_5 .`
   (jika ditanya soal berkas yang sudah ada, pertahankan berkas milik Anda)
2. `flutter pub get`
3. `flutter run`
4. (opsional) `flutter test`

## Fitur
- **Tab Seminar & Workshop**: `ListView.builder`, kartu `InkWell`, filter kategori
  (AI, Mobile, IoT, Cybersecurity) lewat chip cepat dan `BottomSheet`.
- **Tab Galeri & Denah**: `GridView.builder` (responsif 2-4 kolom) dan denah venue
  dengan `InteractiveViewer` (geser, cubit untuk zoom, ketuk ruangan).
- **Tab Tiket**: `Dismissible` (geser ke kiri) + `AlertDialog` konfirmasi pembatalan.
- **Formulir pendaftaran**: `GlobalKey<FormState>`, validasi nama/NIM/email/WhatsApp,
  tipe peserta, `showDatePicker`, paket seminar kit, donasi, persetujuan tata tertib,
  indikator loading, dan `SnackBar` setelah berhasil.

## Tema
Palet **Electric Festival**: indigo elektrik, kuning-oranye, dan cyan di atas
latar lavender (terang) atau navy-violet (gelap). `AppColors` & `AppTheme`
ada di `main.dart`.

## Struktur
lib/
  models/ (event_item.dart, registration_ticket.dart)
  data/ (sample_events.dart)
  widgets/ (event_card.dart, filter_bottom_sheet.dart, venue_map_viewer.dart)
  screens/ (home_events_screen.dart, event_registration_screen.dart, registered_tickets_screen.dart)
  main.dart

Helper `formatRupiah`, `formatDate`, `formatDateRange` ada di `models/event_item.dart`.
