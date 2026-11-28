import 'package:flutter/material.dart';

import 'event_item.dart';

enum ParticipantType {
  mahasiswa('Mahasiswa', Icons.school_rounded),
  dosen('Dosen', Icons.badge_rounded),
  umum('Umum', Icons.groups_rounded);

  const ParticipantType(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum SeminarKit {
  none('Tanpa Kit', 0, 'Tidak memakai seminar kit'),
  basic('Kit Basic', 25000, 'Tote bag + notebook'),
  premium('Kit Premium', 60000, 'Tote bag, notebook, merchandise, sertifikat cetak');

  const SeminarKit(this.label, this.price, this.description);

  final String label;
  final int price;
  final String description;
}

class RegistrationTicket {
  const RegistrationTicket({
    required this.code,
    required this.event,
    required this.name,
    required this.nim,
    required this.email,
    required this.whatsapp,
    required this.participantType,
    required this.attendanceDate,
    required this.kit,
    required this.donation,
    required this.registeredAt,
  });

  final String code;
  final EventItem event;
  final String name;
  final String nim;
  final String email;
  final String whatsapp;
  final ParticipantType participantType;
  final DateTime attendanceDate;
  final SeminarKit kit;
  final int donation;
  final DateTime registeredAt;

  int get totalPaid => event.price + kit.price + donation;
}
