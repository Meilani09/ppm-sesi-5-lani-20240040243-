import '../models/event_item.dart';

DateTime _inDays(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day).add(Duration(days: days));
}

/// Data contoh. Tanggal dibuat relatif terhadap hari ini agar selalu
/// bisa dipilih pada showDatePicker.
final List<EventItem> sampleEvents = [
  EventItem(
    id: 'e1',
    title: 'Generative AI untuk Produktivitas Kampus',
    speaker: 'Dr. Rina Kusuma',
    category: EventCategory.ai,
    startDate: _inDays(7),
    endDate: _inDays(7),
    time: '09.00 - 12.00 WIB',
    location: 'Aula Utama',
    price: 0,
    quota: 150,
    registered: 112,
    description:
        'Pelajari cara memanfaatkan AI generatif untuk merangkum materi, '
        'menyusun laporan, dan membuat asisten belajar pribadi secara etis.',
  ),
  EventItem(
    id: 'e2',
    title: 'Workshop Fine-Tuning LLM',
    speaker: 'Andi Wijaya, M.T.',
    category: EventCategory.ai,
    startDate: _inDays(10),
    endDate: _inDays(11),
    time: '08.30 - 16.00 WIB',
    location: 'Lab AI',
    price: 75000,
    quota: 40,
    registered: 40,
    description:
        'Dua hari praktik menyiapkan dataset, melatih, dan mengevaluasi '
        'model bahasa kecil untuk kebutuhan domain kampus.',
  ),
  EventItem(
    id: 'e3',
    title: 'Flutter: Dari Nol ke Rilis',
    speaker: 'Nugraha, M.Kom',
    category: EventCategory.mobile,
    startDate: _inDays(9),
    endDate: _inDays(9),
    time: '13.00 - 17.00 WIB',
    location: 'Lab Mobile',
    price: 50000,
    quota: 60,
    registered: 31,
    description:
        'Bangun aplikasi Flutter lengkap, mulai dari UI, state management, '
        'hingga publikasi ke Play Store.',
  ),
  EventItem(
    id: 'e4',
    title: 'Kotlin Multiplatform Day',
    speaker: 'Yulhan Wahyudin, M.Kom',
    category: EventCategory.mobile,
    startDate: _inDays(14),
    endDate: _inDays(15),
    time: '09.00 - 15.00 WIB',
    location: 'Lab Mobile',
    price: 100000,
    quota: 80,
    registered: 22,
    description:
        'Berbagi kode bisnis antara Android dan iOS dengan Kotlin '
        'Multiplatform, lengkap dengan studi kasus aplikasi nyata.',
  ),
  EventItem(
    id: 'e5',
    title: 'IoT Smart Campus dengan ESP32',
    speaker: 'Ir. Budi Santoso',
    category: EventCategory.iot,
    startDate: _inDays(8),
    endDate: _inDays(8),
    time: '10.00 - 15.00 WIB',
    location: 'IoT Corner',
    price: 35000,
    quota: 50,
    registered: 28,
    description:
        'Rakit sensor suhu dan kehadiran berbasis ESP32 yang terhubung '
        'ke dashboard kampus secara real-time.',
  ),
  EventItem(
    id: 'e6',
    title: 'Edge Computing & MQTT untuk Pemula',
    speaker: 'Dewi Lestari, M.Kom',
    category: EventCategory.iot,
    startDate: _inDays(16),
    endDate: _inDays(16),
    time: '09.00 - 12.00 WIB',
    location: 'IoT Corner',
    price: 0,
    quota: 70,
    registered: 12,
    description:
        'Pengenalan arsitektur edge, protokol MQTT, dan praktik singkat '
        'mengirim data sensor ke broker.',
  ),
  EventItem(
    id: 'e7',
    title: 'Ethical Hacking 101',
    speaker: 'Rizky Pratama, CEH',
    category: EventCategory.cybersecurity,
    startDate: _inDays(12),
    endDate: _inDays(13),
    time: '09.00 - 16.00 WIB',
    location: 'Cyber Room',
    price: 60000,
    quota: 60,
    registered: 47,
    description:
        'Mengenal siklus peretasan etis, reconnaissance, hingga pelaporan '
        'celah keamanan pada lingkungan lab yang aman.',
  ),
  EventItem(
    id: 'e8',
    title: 'Pengamanan Aplikasi Mobile (OWASP MASVS)',
    speaker: 'Maya Anggraini, M.T.',
    category: EventCategory.cybersecurity,
    startDate: _inDays(18),
    endDate: _inDays(18),
    time: '13.00 - 16.30 WIB',
    location: 'Cyber Room',
    price: 85000,
    quota: 45,
    registered: 9,
    description:
        'Checklist keamanan aplikasi mobile: penyimpanan data, komunikasi '
        'jaringan, dan proteksi terhadap reverse engineering.',
  ),
];
