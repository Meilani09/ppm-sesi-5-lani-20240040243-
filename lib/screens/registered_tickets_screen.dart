import 'package:flutter/material.dart';

import '../models/event_item.dart';
import '../models/registration_ticket.dart';
import '../widgets/event_card.dart';

/// Isi tab "Tiket Terdaftar".
class RegisteredTicketsScreen extends StatelessWidget {
  const RegisteredTicketsScreen({
    super.key,
    required this.tickets,
    required this.onCancel,
    required this.onBrowse,
  });

  final List<RegistrationTicket> tickets;
  final ValueChanged<RegistrationTicket> onCancel;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (tickets.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withAlpha(30),
                ),
                child: Icon(
                  Icons.confirmation_number_outlined,
                  size: 64,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada tiket aktif',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              const Text(
                'Pilih seminar favoritmu lalu daftar untuk mendapat tiket.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onBrowse,
                icon: const Icon(Icons.event_note_rounded),
                label: const Text('Lihat Seminar'),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Row(
                children: [
                  Icon(Icons.swipe_left_rounded, size: 18, color: scheme.secondary),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Geser tiket ke kiri untuk membatalkan pendaftaran.'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: tickets.length,
                itemBuilder: (context, index) {
                  final ticket = tickets[index];
                  return Dismissible(
                    key: ValueKey<String>(ticket.code),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) => _confirmCancel(context, ticket),
                    onDismissed: (_) => onCancel(ticket),
                    background: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.only(right: 24),
                      alignment: Alignment.centerRight,
                      decoration: BoxDecoration(
                        color: scheme.error,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Batalkan',
                            style: TextStyle(
                              color: scheme.onError,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.delete_rounded, color: scheme.onError),
                        ],
                      ),
                    ),
                    child: _TicketCard(
                      ticket: ticket,
                      onCancelTap: () async {
                        final ok = await _confirmCancel(context, ticket);
                        if (ok) onCancel(ticket);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> _confirmCancel(BuildContext context, RegistrationTicket ticket) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final scheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, color: scheme.error, size: 36),
        title: const Text('Batalkan tiket?'),
        content: Text(
          'Pendaftaran "${ticket.event.title}" atas nama ${ticket.name} '
          'akan dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.onCancelTap});

  final RegistrationTicket ticket;
  final VoidCallback onCancelTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = ticket.event.category.color;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [base, Color.lerp(base, Colors.black, 0.4)!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.event.category.label.toUpperCase(),
                        style: TextStyle(
                          color: Colors.white.withAlpha(210),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ticket.event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.confirmation_number_rounded,
                  color: Colors.white70,
                  size: 36,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _KeyValue('Peserta', ticket.name),
                _KeyValue('Tipe / ID',
                    '${ticket.participantType.label}${ticket.nim.isEmpty ? '' : ' - ${ticket.nim}'}'),
                _KeyValue('Hadir', formatDate(ticket.attendanceDate)),
                _KeyValue('Lokasi', ticket.event.location),
                _KeyValue('Seminar Kit', ticket.kit.label),
                _KeyValue(
                  'Total Bayar',
                  ticket.totalPaid == 0 ? 'Gratis' : formatRupiah(ticket.totalPaid),
                  emphasize: true,
                ),
              ],
            ),
          ),
          Row(
            children: List.generate(
              26,
              (_) => Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: scheme.outline,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kode Tiket', style: Theme.of(context).textTheme.bodySmall),
                      Text(
                        ticket.code,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: onCancelTap,
                  style: TextButton.styleFrom(foregroundColor: scheme.error),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Batalkan'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue(this.label, this.value, {this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: TextStyle(color: scheme.onSurface.withAlpha(150)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: emphasize ? FontWeight.w900 : FontWeight.w600,
                color: emphasize ? scheme.primary : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
