import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_sesi_5/data/sample_events.dart';
import 'package:tugas_sesi_5/main.dart';
import 'package:tugas_sesi_5/models/registration_ticket.dart';
import 'package:tugas_sesi_5/widgets/event_card.dart';

void main() {
  test('Total pembayaran tiket = harga + kit + donasi', () {
    final event = sampleEvents.firstWhere((e) => e.id == 'e3'); // Rp 50.000
    final ticket = RegistrationTicket(
      code: 'NEH-12345',
      event: event,
      name: 'Dimas Pratama',
      nim: '2024001015',
      email: 'dimas@example.com',
      whatsapp: '081234567890',
      participantType: ParticipantType.mahasiswa,
      attendanceDate: event.startDate,
      kit: SeminarKit.basic, // Rp 25.000
      donation: 10000,
      registeredAt: DateTime.now(),
    );
    expect(ticket.totalPaid, 85000);
  });

  testWidgets('Aplikasi menampilkan seminar dan filter kategori bekerja',
      (tester) async {
    await tester.pumpWidget(const NusaEventApp());
    await tester.pumpAndSettle();

    expect(find.text('NusaEvent Hub'), findsOneWidget);
    expect(find.byType(EventCard), findsWidgets);

    await tester.tap(find.widgetWithText(FilterChip, 'AI'));
    await tester.pumpAndSettle();

    expect(find.byType(EventCard), findsNWidgets(2));
  });
}
