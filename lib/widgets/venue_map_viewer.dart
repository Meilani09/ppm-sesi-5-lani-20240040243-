import 'package:flutter/material.dart';

class _VenueRoom {
  const _VenueRoom({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  // Posisi & ukuran dalam pecahan (0..1) dari lebar/tinggi denah.
  final double left;
  final double top;
  final double width;
  final double height;
}

const List<_VenueRoom> _rooms = [
  _VenueRoom(
    id: 'aula',
    name: 'Aula Utama',
    description: 'Sesi pembukaan & seminar besar (kapasitas 300 kursi).',
    icon: Icons.theater_comedy_rounded,
    color: Color(0xFF4F3FE8),
    left: 0.03, top: 0.05, width: 0.45, height: 0.42,
  ),
  _VenueRoom(
    id: 'ai',
    name: 'Lab AI',
    description: 'Workshop AI & machine learning (40 komputer GPU).',
    icon: Icons.psychology_rounded,
    color: Color(0xFFC026D3),
    left: 0.52, top: 0.05, width: 0.22, height: 0.20,
  ),
  _VenueRoom(
    id: 'mobile',
    name: 'Lab Mobile',
    description: 'Workshop Flutter & Kotlin Multiplatform.',
    icon: Icons.smartphone_rounded,
    color: Color(0xFF2563EB),
    left: 0.76, top: 0.05, width: 0.21, height: 0.20,
  ),
  _VenueRoom(
    id: 'iot',
    name: 'IoT Corner',
    description: 'Praktik sensor, ESP32, dan MQTT.',
    icon: Icons.sensors_rounded,
    color: Color(0xFF059669),
    left: 0.52, top: 0.29, width: 0.22, height: 0.18,
  ),
  _VenueRoom(
    id: 'cyber',
    name: 'Cyber Room',
    description: 'Lab keamanan siber terisolasi untuk praktik hacking etis.',
    icon: Icons.shield_rounded,
    color: Color(0xFFE11D48),
    left: 0.76, top: 0.29, width: 0.21, height: 0.18,
  ),
  _VenueRoom(
    id: 'registrasi',
    name: 'Registrasi',
    description: 'Check-in peserta & pengambilan seminar kit.',
    icon: Icons.how_to_reg_rounded,
    color: Color(0xFFEC4899),
    left: 0.03, top: 0.53, width: 0.22, height: 0.27,
  ),
  _VenueRoom(
    id: 'galeri',
    name: 'Galeri Poster',
    description: 'Pameran poster seminar & karya mahasiswa.',
    icon: Icons.photo_library_rounded,
    color: Color(0xFFF59E0B),
    left: 0.29, top: 0.53, width: 0.22, height: 0.27,
  ),
  _VenueRoom(
    id: 'food',
    name: 'Food Court',
    description: 'Area makan, kopi, dan networking.',
    icon: Icons.restaurant_rounded,
    color: Color(0xFF0891B2),
    left: 0.55, top: 0.53, width: 0.42, height: 0.27,
  ),
];

/// Denah venue interaktif: geser, cubit untuk zoom, dan ketuk ruangan.
class VenueMapViewer extends StatefulWidget {
  const VenueMapViewer({super.key});

  @override
  State<VenueMapViewer> createState() => _VenueMapViewerState();
}

class _VenueMapViewerState extends State<VenueMapViewer> {
  final TransformationController _controller = TransformationController();
  String? _selectedId;
  Size _viewSize = Size.zero;

  static const double _minScale = 1;
  static const double _maxScale = 5;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  _VenueRoom? get _selected {
    for (final room in _rooms) {
      if (room.id == _selectedId) return room;
    }
    return null;
  }

  void _zoomTo(double target) {
    final scale = target.clamp(_minScale, _maxScale);
    final dx = -_viewSize.width * (scale - 1) / 2;
    final dy = -_viewSize.height * (scale - 1) / 2;
    _controller.value = Matrix4.translationValues(dx, dy, 0)..scale(scale);
  }

  void _zoomBy(double factor) =>
      _zoomTo(_controller.value.getMaxScaleOnAxis() * factor);

  void _reset() => _controller.value = Matrix4.identity();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selected = _selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Cubit untuk zoom, geser untuk menjelajah, ketuk ruangan untuk detail.',
                style: textTheme.bodySmall,
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Perbesar',
              onPressed: () => _zoomBy(1.4),
              icon: const Icon(Icons.zoom_in_rounded),
            ),
            IconButton.filledTonal(
              tooltip: 'Perkecil',
              onPressed: () => _zoomBy(1 / 1.4),
              icon: const Icon(Icons.zoom_out_rounded),
            ),
            IconButton.filledTonal(
              tooltip: 'Reset',
              onPressed: _reset,
              icon: const Icon(Icons.center_focus_strong_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 1.5,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.primary.withAlpha(18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: scheme.outline, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: InteractiveViewer(
                transformationController: _controller,
                minScale: _minScale,
                maxScale: _maxScale,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    _viewSize = Size(w, h);

                    return Stack(
                      children: [
                        for (final room in _rooms)
                          Positioned(
                            left: room.left * w,
                            top: room.top * h,
                            width: room.width * w,
                            height: room.height * h,
                            child: _RoomTile(
                              room: room,
                              selected: room.id == _selectedId,
                              onTap: () => setState(() {
                                _selectedId =
                                    room.id == _selectedId ? null : room.id;
                              }),
                            ),
                          ),
                        Positioned(
                          left: 0.35 * w,
                          top: 0.86 * h,
                          width: 0.3 * w,
                          height: 0.11 * h,
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: scheme.onSurface.withAlpha(24),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'PINTU MASUK',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: selected == null
              ? Card(
                  key: const ValueKey<String>('hint'),
                  margin: EdgeInsets.zero,
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_rounded),
                        SizedBox(width: 10),
                        Expanded(child: Text('Ketuk salah satu ruangan di denah.')),
                      ],
                    ),
                  ),
                )
              : Card(
                  key: ValueKey<String>(selected.id),
                  margin: EdgeInsets.zero,
                  color: selected.color.withAlpha(30),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: selected.color,
                          child: Icon(selected.icon, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selected.name,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(selected.description),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({
    required this.room,
    required this.selected,
    required this.onTap,
  });

  final _VenueRoom room;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.all(1.5),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: selected ? room.color : room.color.withAlpha(60),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: room.color,
            width: selected ? 3 : 1.2,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                room.icon,
                color: selected ? Colors.white : room.color,
                size: 22,
              ),
              const SizedBox(height: 2),
              Text(
                room.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  color: selected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
