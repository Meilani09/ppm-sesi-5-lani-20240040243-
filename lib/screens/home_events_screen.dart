import 'package:flutter/material.dart';

import '../data/sample_events.dart';
import '../models/event_item.dart';
import '../models/registration_ticket.dart';
import '../widgets/event_card.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/venue_map_viewer.dart';
import 'event_registration_screen.dart';
import 'registered_tickets_screen.dart';

class HomeEventsScreen extends StatefulWidget {
  const HomeEventsScreen({super.key});

  @override
  State<HomeEventsScreen> createState() => _HomeEventsScreenState();
}

class _HomeEventsScreenState extends State<HomeEventsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final List<RegistrationTicket> _tickets = [];
  EventFilter _filter = const EventFilter();
  int _galleryView = 0; // 0 = galeri poster, 1 = denah venue

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<EventItem> get _filteredEvents =>
      sampleEvents.where(_filter.matches).toList();

  // ---------------------------------------------------------------- actions
  Future<void> _openFilterSheet() async {
    final result = await showEventFilterSheet(context, _filter);
    if (result != null) setState(() => _filter = result);
  }

  void _toggleCategory(EventCategory category, bool selected) {
    final next = {..._filter.categories};
    if (selected) {
      next.add(category);
    } else {
      next.remove(category);
    }
    setState(() => _filter = _filter.copyWith(categories: next));
  }

  void _showEventDetail(EventItem event) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => _EventDetailSheet(
        event: event,
        onRegister: () {
          Navigator.of(sheetContext).pop();
          _openRegistration(event);
        },
      ),
    );
  }

  void _showPosterDialog(EventItem event) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 0.78,
                child: EventPoster(event: event, large: true),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Tutup'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        _showEventDetail(event);
                      },
                      child: const Text('Lihat Detail'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openRegistration(EventItem event) async {
    final ticket = await Navigator.of(context).push<RegistrationTicket>(
      MaterialPageRoute<RegistrationTicket>(
        builder: (_) => EventRegistrationScreen(event: event),
      ),
    );

    if (ticket == null || !mounted) return;

    setState(() => _tickets.insert(0, ticket));
    _tabController.animateTo(2);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Pendaftaran berhasil! Kode tiket: ${ticket.code}',
                ),
              ),
            ],
          ),
        ),
      );
  }

  void _cancelTicket(RegistrationTicket ticket) {
    final index = _tickets.indexOf(ticket);
    if (index < 0) return;

    setState(() => _tickets.removeAt(index));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Tiket ${ticket.code} dibatalkan.'),
          action: SnackBarAction(
            label: 'URUNGKAN',
            textColor: Theme.of(context).colorScheme.onTertiary,
            onPressed: () {
              setState(() {
                _tickets.insert(index.clamp(0, _tickets.length), ticket);
              });
            },
          ),
        ),
      );
  }

  // ---------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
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
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.celebration_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'NusaEvent Hub',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor:
              Theme.of(context).colorScheme.onSurface.withAlpha(150),
          indicatorColor: Theme.of(context).colorScheme.primary,
          indicatorWeight: 4,
          dividerColor: Colors.transparent,
          labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          tabs: [
            const Tab(icon: Icon(Icons.event_note_rounded), text: 'Seminar'),
            const Tab(
              icon: Icon(Icons.photo_library_rounded),
              text: 'Galeri & Denah',
            ),
            Tab(
              icon: Badge(
                isLabelVisible: _tickets.isNotEmpty,
                label: Text('${_tickets.length}'),
                child: const Icon(Icons.confirmation_number_rounded),
              ),
              text: 'Tiket',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSeminarTab(context),
          _buildGalleryTab(context),
          RegisteredTicketsScreen(
            tickets: _tickets,
            onCancel: _cancelTicket,
            onBrowse: () => _tabController.animateTo(0),
          ),
        ],
      ),
    );
  }

  Widget _buildSeminarTab(BuildContext context) {
    final events = _filteredEvents;
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(
                        Icons.apps_rounded,
                        size: 18,
                        color: _filter.categories.isEmpty
                            ? Theme.of(context).colorScheme.onPrimary
                            : Theme.of(context).colorScheme.primary,
                      ),
                      label: const Text('Semua'),
                      selectedColor: Theme.of(context).colorScheme.primary,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _filter.categories.isEmpty
                            ? Theme.of(context).colorScheme.onPrimary
                            : null,
                      ),
                      selected: _filter.categories.isEmpty,
                      onSelected: (_) => setState(
                        () => _filter = _filter.copyWith(categories: {}),
                      ),
                    ),
                  ),
                  for (final category in EventCategory.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: Icon(
                          category.icon,
                          size: 18,
                          color: _filter.categories.contains(category)
                              ? Colors.white
                              : category.colorFor(brightness),
                        ),
                        label: Text(category.label),
                        selected: _filter.categories.contains(category),
                        selectedColor: category.color,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _filter.categories.contains(category)
                              ? Colors.white
                              : null,
                        ),
                        onSelected: (selected) =>
                            _toggleCategory(category, selected),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${events.length} seminar ditemukan',
                      style: textTheme.titleSmall,
                    ),
                  ),
                  Badge(
                    isLabelVisible: _filter.isActive,
                    label: Text('${_filter.activeCount}'),
                    child: OutlinedButton.icon(
                      onPressed: _openFilterSheet,
                      icon: const Icon(Icons.tune_rounded),
                      label: const Text('Filter'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: events.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 64,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 12),
                            const Text('Tidak ada seminar yang cocok dengan filter.'),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => setState(
                                () => _filter = const EventFilter(),
                              ),
                              child: const Text('Reset filter'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        return EventCard(
                          key: ValueKey<String>(event.id),
                          event: event,
                          index: index,
                          onTap: () => _showEventDetail(event),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGalleryTab(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<int>(
                      value: 0,
                      icon: Icon(Icons.photo_library_rounded),
                      label: Text('Poster'),
                    ),
                    ButtonSegment<int>(
                      value: 1,
                      icon: Icon(Icons.map_rounded),
                      label: Text('Denah Venue'),
                    ),
                  ],
                  selected: {_galleryView},
                  onSelectionChanged: (selection) =>
                      setState(() => _galleryView = selection.first),
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _galleryView == 0
                    ? _PosterGrid(
                        key: const ValueKey<int>(0),
                        events: sampleEvents,
                        onTap: _showPosterDialog,
                      )
                    : const SingleChildScrollView(
                        key: ValueKey<int>(1),
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
                        child: VenueMapViewer(),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosterGrid extends StatelessWidget {
  const _PosterGrid({super.key, required this.events, required this.onTap});

  final List<EventItem> events;
  final ValueChanged<EventItem> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 820 ? 4 : (width >= 560 ? 3 : 2);

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.74,
          ),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return EventPoster(event: event, onTap: () => onTap(event));
          },
        );
      },
    );
  }
}

class _EventDetailSheet extends StatelessWidget {
  const _EventDetailSheet({required this.event, required this.onRegister});

  final EventItem event;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tone = event.category.colorFor(Theme.of(context).brightness);
    final progress = (event.registered / event.quota).clamp(0.0, 1.0);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [CategoryTag(category: event.category)]),
            const SizedBox(height: 12),
            Text(
              event.title,
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text('oleh ${event.speaker}', style: textTheme.bodyMedium),
            const SizedBox(height: 16),
            _DetailRow(
              Icons.calendar_month_rounded,
              formatDateRange(event.startDate, event.endDate),
            ),
            _DetailRow(Icons.schedule_rounded, event.time),
            _DetailRow(Icons.place_rounded, event.location),
            _DetailRow(
              Icons.payments_rounded,
              event.isFree ? 'Gratis' : formatRupiah(event.price),
            ),
            const SizedBox(height: 16),
            Text(event.description, style: textTheme.bodyLarge),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: tone,
                backgroundColor: tone.withAlpha(36),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              event.isFull
                  ? 'Kuota penuh (${event.quota}/${event.quota})'
                  : '${event.registered} terdaftar - sisa ${event.remaining} kursi',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: event.isFull ? null : onRegister,
                icon: const Icon(Icons.how_to_reg_rounded),
                label: Text(event.isFull ? 'Kuota Penuh' : 'Daftar Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}