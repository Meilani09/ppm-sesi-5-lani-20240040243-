import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/event_item.dart';
import '../models/registration_ticket.dart';
import '../widgets/event_card.dart';

/// Formulir pendaftaran. Saat sukses, layar ini `pop` dengan [RegistrationTicket].
class EventRegistrationScreen extends StatefulWidget {
  const EventRegistrationScreen({super.key, required this.event});

  final EventItem event;

  @override
  State<EventRegistrationScreen> createState() =>
      _EventRegistrationScreenState();
}

class _EventRegistrationScreenState extends State<EventRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _waController = TextEditingController();

  ParticipantType _participantType = ParticipantType.mahasiswa;
  DateTime? _attendanceDate;
  SeminarKit _kit = SeminarKit.none;
  double _donation = 0;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _waController.dispose();
    super.dispose();
  }

  int get _total => widget.event.price + _kit.price + _donation.round();

  // ---------------------------------------------------------------- validators
  String? _validateName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Nama lengkap wajib diisi';
    if (text.length < 3) return 'Nama minimal 3 karakter';
    if (!RegExp(r"^[A-Za-z .'-]+$").hasMatch(text)) {
      return 'Nama hanya boleh berisi huruf';
    }
    return null;
  }

  String? _validateNim(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return _participantType == ParticipantType.umum
          ? null
          : 'NIM / ID wajib diisi';
    }
    if (!RegExp(r'^\d{8,12}$').hasMatch(text)) {
      return 'NIM / ID harus 8-12 digit angka';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(text)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validateWhatsapp(String? value) {
    final text = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (text.isEmpty) return 'Nomor WhatsApp wajib diisi';
    if (!RegExp(r'^(\+62|62|0)8\d{8,11}$').hasMatch(text)) {
      return 'Gunakan format 08xx / +628xx (10-13 digit)';
    }
    return null;
  }

  // ---------------------------------------------------------------- actions
  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first =
        widget.event.startDate.isBefore(today) ? today : widget.event.startDate;
    final last =
        widget.event.endDate.isBefore(first) ? first : widget.event.endDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: _attendanceDate ?? first,
      firstDate: first,
      lastDate: last,
      helpText: 'Pilih tanggal kehadiran',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null) {
      setState(() => _attendanceDate = picked);
      field.didChange(picked);
    }
  }

  String _generateCode() {
    final random = Random();
    final number = random.nextInt(90000) + 10000;
    return 'NEH-$number';
  }

  Future<void> _submit() async {
    if (_submitting) return;

    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Periksa kembali isian yang belum valid.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    // Simulasi proses ke server.
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;

    final ticket = RegistrationTicket(
      code: _generateCode(),
      event: widget.event,
      name: _nameController.text.trim(),
      nim: _nimController.text.trim(),
      email: _emailController.text.trim(),
      whatsapp: _waController.text.trim(),
      participantType: _participantType,
      attendanceDate: _attendanceDate!,
      kit: _kit,
      donation: _donation.round(),
      registeredAt: DateTime.now(),
    );

    Navigator.of(context).pop(ticket);
  }

  // ---------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final event = widget.event;

    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Pendaftaran Tiket',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          backgroundColor: Theme.of(context).colorScheme.surface,
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          elevation: 0,
          scrolledUnderElevation: 0,
          shape: Border(
            bottom: BorderSide(
              color: Theme.of(context).colorScheme.outline,
              width: 1.5,
            ),
          ),
        ),
        body: Stack(
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _EventSummary(event: event),
                          const SizedBox(height: 20),

                          // ---------------- Data peserta
                          const _SectionTitle('Data Peserta', Icons.person_rounded),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nama Lengkap',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            validator: _validateName,
                          ),
                          const SizedBox(height: 14),
                          Text('Tipe Peserta', style: textTheme.labelLarge),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ParticipantType>(
                              showSelectedIcon: false,
                              segments: [
                                for (final type in ParticipantType.values)
                                  ButtonSegment<ParticipantType>(
                                    value: type,
                                    icon: Icon(type.icon),
                                    label: Text(type.label),
                                  ),
                              ],
                              selected: {_participantType},
                              onSelectionChanged: (selection) {
                                setState(() => _participantType = selection.first);
                                // Validasi ulang NIM karena aturan berbeda per tipe.
                                _formKey.currentState?.validate();
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _nimController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(12),
                            ],
                            decoration: InputDecoration(
                              labelText: _participantType == ParticipantType.umum
                                  ? 'NIM / ID (opsional)'
                                  : 'NIM / NIDN',
                              prefixIcon: const Icon(Icons.numbers_rounded),
                            ),
                            validator: _validateNim,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: _validateEmail,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _waController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
                              LengthLimitingTextInputFormatter(18),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Nomor WhatsApp',
                              hintText: '08123456789',
                              prefixIcon: Icon(Icons.chat_outlined),
                            ),
                            validator: _validateWhatsapp,
                          ),
                          const SizedBox(height: 24),

                          // ---------------- Tanggal kehadiran
                          const _SectionTitle(
                            'Tanggal Kehadiran',
                            Icons.event_available_rounded,
                          ),
                          const SizedBox(height: 12),
                          FormField<DateTime>(
                            validator: (value) =>
                                value == null ? 'Pilih tanggal kehadiran' : null,
                            builder: (field) => InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _pickDate(field),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Tanggal Kehadiran',
                                  prefixIcon:
                                      const Icon(Icons.calendar_month_rounded),
                                  suffixIcon:
                                      const Icon(Icons.arrow_drop_down_rounded),
                                  errorText: field.errorText,
                                ),
                                child: Text(
                                  _attendanceDate == null
                                      ? 'Ketuk untuk memilih tanggal'
                                      : formatDate(_attendanceDate!),
                                  style: TextStyle(
                                    color: _attendanceDate == null
                                        ? scheme.onSurface.withAlpha(140)
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ---------------- Seminar kit
                          const _SectionTitle(
                            'Paket Seminar Kit',
                            Icons.card_giftcard_rounded,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final kit in SeminarKit.values)
                                ChoiceChip(
                                  label: Text(
                                    kit.price == 0
                                        ? kit.label
                                        : '${kit.label} - ${formatRupiah(kit.price)}',
                                  ),
                                  selected: _kit == kit,
                                  selectedColor: scheme.primary,
                                  labelStyle: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: _kit == kit ? scheme.onPrimary : null,
                                  ),
                                  checkmarkColor: scheme.onPrimary,
                                  onSelected: (_) => setState(() => _kit = kit),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              _kit.description,
                              key: ValueKey<SeminarKit>(_kit),
                              style: textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ---------------- Donasi
                          const _SectionTitle('Donasi (opsional)', Icons.favorite_rounded),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Slider(
                                  value: _donation,
                                  min: 0,
                                  max: 100000,
                                  divisions: 20,
                                  label: formatRupiah(_donation),
                                  onChanged: (value) =>
                                      setState(() => _donation = value),
                                ),
                              ),
                              SizedBox(
                                width: 96,
                                child: Text(
                                  formatRupiah(_donation),
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.secondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // ---------------- Persetujuan
                          FormField<bool>(
                            initialValue: false,
                            validator: (value) => value == true
                                ? null
                                : 'Anda harus menyetujui tata tertib',
                            builder: (field) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Card(
                                  margin: EdgeInsets.zero,
                                  child: CheckboxListTile(
                                    value: field.value ?? false,
                                    onChanged: (value) => field.didChange(value),
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    title: const Text(
                                      'Saya menyetujui tata tertib acara',
                                      style: TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: const Text(
                                      'Hadir tepat waktu, membawa kartu identitas, '
                                      'dan menjaga ketertiban selama acara.',
                                    ),
                                  ),
                                ),
                                if (field.errorText != null)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 12, top: 6),
                                    child: Text(
                                      field.errorText!,
                                      style: TextStyle(
                                        color: scheme.error,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ---------------- Ringkasan biaya
                          Card(
                            margin: EdgeInsets.zero,
                            color: scheme.primary.withAlpha(24),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  _CostRow(
                                    'Tiket seminar',
                                    event.isFree ? 'Gratis' : formatRupiah(event.price),
                                  ),
                                  _CostRow(
                                    _kit.label,
                                    _kit.price == 0 ? '-' : formatRupiah(_kit.price),
                                  ),
                                  _CostRow(
                                    'Donasi',
                                    _donation == 0 ? '-' : formatRupiah(_donation),
                                  ),
                                  const Divider(height: 24),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Total', style: textTheme.titleMedium),
                                      TweenAnimationBuilder<double>(
                                        tween: Tween<double>(end: _total.toDouble()),
                                        duration: const Duration(milliseconds: 400),
                                        curve: Curves.easeOut,
                                        builder: (context, value, child) => Text(
                                          value == 0 ? 'Gratis' : formatRupiah(value),
                                          style: textTheme.titleLarge?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: scheme.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _submitting ? null : _submit,
                              icon: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Icon(Icons.how_to_reg_rounded),
                              label: Text(
                                _submitting ? 'Memproses...' : 'Daftar Sekarang',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_submitting)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black45,
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text(
                              'Memproses pendaftaran...',
                              style: textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EventSummary extends StatelessWidget {
  const _EventSummary({required this.event});

  final EventItem event;

  @override
  Widget build(BuildContext context) {
    final base = event.category.color;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [base, Color.lerp(base, Colors.black, 0.4)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: base.withAlpha(80),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.category.label.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withAlpha(210),
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            event.title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _SummaryInfo(
                Icons.calendar_month_rounded,
                formatDateRange(event.startDate, event.endDate),
              ),
              _SummaryInfo(Icons.place_rounded, event.location),
              _SummaryInfo(Icons.schedule_rounded, event.time),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryInfo extends StatelessWidget {
  const _SummaryInfo(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white70),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.icon);

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: scheme.primary.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: scheme.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
      ],
    );
  }
}

class _CostRow extends StatelessWidget {
  const _CostRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}