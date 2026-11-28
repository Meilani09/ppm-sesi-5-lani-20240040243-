import 'package:flutter/material.dart';

enum EventCategory {
  ai('AI', Icons.psychology_rounded, Color(0xFFC026D3), Color(0xFFE879F9)),
  mobile('Mobile', Icons.smartphone_rounded, Color(0xFF2563EB), Color(0xFF60A5FA)),
  iot('IoT', Icons.sensors_rounded, Color(0xFF059669), Color(0xFF34D399)),
  cybersecurity(
    'Cybersecurity',
    Icons.shield_rounded,
    Color(0xFFE11D48),
    Color(0xFFFB7185),
  );

  const EventCategory(this.label, this.icon, this.color, this.darkColor);

  final String label;
  final IconData icon;
  final Color color;
  final Color darkColor;

  /// Warna yang tetap terbaca di mode terang maupun gelap.
  Color colorFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : color;
}

class EventItem {
  const EventItem({
    required this.id,
    required this.title,
    required this.speaker,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.time,
    required this.location,
    required this.price,
    required this.quota,
    required this.registered,
    required this.description,
  });

  final String id;
  final String title;
  final String speaker;
  final EventCategory category;
  final DateTime startDate;
  final DateTime endDate;
  final String time;
  final String location;

  /// Harga tiket dalam Rupiah (0 = gratis).
  final int price;
  final int quota;
  final int registered;
  final String description;

  bool get isFree => price == 0;
  int get remaining => quota - registered;
  bool get isFull => remaining <= 0;

  /// Sisa kursi tinggal 20% atau kurang (dan belum penuh).
  bool get isAlmostFull => !isFull && remaining <= quota * 0.2;
}

// ---------------------------------------------------------------------------
// Helper format tanggal & Rupiah (dipakai oleh widgets dan screens).
// ---------------------------------------------------------------------------
const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];
const List<String> _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

/// 85000 -> "Rp 85.000"
String formatRupiah(num value) {
  final digits = value.round().abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  final sign = value < 0 ? '-' : '';
  return '${sign}Rp $buffer';
}

/// "Sen, 7 Des 2026"
String formatDate(DateTime d) =>
    '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

/// "7 Des 2026" atau "7-8 Des 2026" atau "30 Nov - 2 Des 2026"
String formatDateRange(DateTime start, DateTime end) {
  final sameDay =
      start.year == end.year && start.month == end.month && start.day == end.day;
  if (sameDay) return '${start.day} ${_months[start.month - 1]} ${start.year}';
  if (start.year == end.year && start.month == end.month) {
    return '${start.day}-${end.day} ${_months[start.month - 1]} ${start.year}';
  }
  return '${start.day} ${_months[start.month - 1]} - '
      '${end.day} ${_months[end.month - 1]} ${end.year}';
}
