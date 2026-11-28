import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/event_item.dart';

/// Label kategori berwarna (AI / Mobile / IoT / Cybersecurity).
class CategoryTag extends StatelessWidget {
  const CategoryTag({super.key, required this.category});

  final EventCategory category;

  @override
  Widget build(BuildContext context) {
    final tone = category.colorFor(Theme.of(context).brightness);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withAlpha(38),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(category.icon, size: 14, color: tone),
          const SizedBox(width: 4),
          Text(
            category.label,
            style: TextStyle(
              color: tone,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu seminar interaktif: animasi masuk bertahap, efek tekan (mengecil),
/// efek hover (terangkat), bar kuota beranimasi, dan getaran halus saat diketuk.
class EventCard extends StatefulWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.index = 0,
  });

  final EventItem event;
  final VoidCallback onTap;
  final int index;

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tone = event.category.colorFor(Theme.of(context).brightness);
    final progress = (event.registered / event.quota).clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + (widget.index % 5) * 80),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 22 * (1 - value)),
          child: child,
        ),
      ),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : (_hovered ? 1.015 : 1),
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: Card(
          clipBehavior: Clip.antiAlias,
          elevation: _hovered || _pressed ? 8 : 2,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onTap();
            },
            onHighlightChanged: (value) => setState(() => _pressed = value),
            onHover: (value) => setState(() => _hovered = value),
            splashColor: tone.withAlpha(40),
            highlightColor: tone.withAlpha(20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tone.withAlpha(34), tone.withAlpha(0)],
                  begin: Alignment.topLeft,
                  end: Alignment.center,
                ),
                border: Border(left: BorderSide(color: tone, width: 6)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryTag(category: event.category),
                        if (event.isAlmostFull) ...[
                          const SizedBox(width: 8),
                          _UrgencyBadge(remaining: event.remaining),
                        ],
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: event.isFree
                                ? scheme.tertiary.withAlpha(40)
                                : scheme.primary.withAlpha(32),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            event.isFree ? 'GRATIS' : formatRupiah(event.price),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: event.isFree
                                  ? scheme.tertiary
                                  : scheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.mic_external_on_rounded,
                          size: 16,
                          color: scheme.onSurface.withAlpha(160),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            event.speaker,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        _InfoItem(
                          icon: Icons.calendar_month_rounded,
                          text: formatDateRange(event.startDate, event.endDate),
                        ),
                        _InfoItem(icon: Icons.schedule_rounded, text: event.time),
                        _InfoItem(icon: Icons.place_rounded, text: event.location),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Bar kuota mengisi dari kosong saat kartu muncul.
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 7,
                          color: event.isAlmostFull ? scheme.secondary : tone,
                          backgroundColor: tone.withAlpha(36),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.isFull
                                ? 'Kuota penuh'
                                : 'Sisa ${event.remaining} dari ${event.quota} kursi',
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: event.isFull ? scheme.error : null,
                            ),
                          ),
                        ),
                        AnimatedSlide(
                          offset: _hovered || _pressed
                              ? const Offset(0.3, 0)
                              : Offset.zero,
                          duration: const Duration(milliseconds: 160),
                          child: Icon(Icons.chevron_right_rounded, color: tone),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lencana "Sisa N kursi!" yang berdenyut pelan untuk menarik perhatian.
class _UrgencyBadge extends StatefulWidget {
  const _UrgencyBadge({required this.remaining});

  final int remaining;

  @override
  State<_UrgencyBadge> createState() => _UrgencyBadgeState();
}

class _UrgencyBadgeState extends State<_UrgencyBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ScaleTransition(
      scale: Tween<double>(begin: 1, end: 1.08).animate(
        CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: scheme.secondary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department_rounded,
              size: 13,
              color: scheme.onSecondary,
            ),
            const SizedBox(width: 2),
            Text(
              'Sisa ${widget.remaining}!',
              style: TextStyle(
                color: scheme.onSecondary,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface.withAlpha(170);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Poster seminar bergradient untuk galeri (tanpa gambar eksternal).
/// Mengecil saat ditekan dan sedikit membesar saat di-hover.
class EventPoster extends StatefulWidget {
  const EventPoster({
    super.key,
    required this.event,
    this.onTap,
    this.large = false,
  });

  final EventItem event;
  final VoidCallback? onTap;
  final bool large;

  @override
  State<EventPoster> createState() => _EventPosterState();
}

class _EventPosterState extends State<EventPoster> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final large = widget.large;
    final base = event.category.color;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedScale(
      scale: _pressed ? 0.95 : (_hovered ? 1.04 : 1),
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.lerp(base, Colors.white, 0.12)!,
                base,
                Color.lerp(base, Colors.black, 0.45)!,
              ],
              stops: const [0, 0.45, 1],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: InkWell(
            onTap: widget.onTap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    widget.onTap!();
                  },
            onHighlightChanged: (value) => setState(() => _pressed = value),
            onHover: (value) => setState(() => _hovered = value),
            splashColor: Colors.white.withAlpha(50),
            child: Stack(
              children: [
                // Lingkaran dekoratif ala poster festival.
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: large ? 150 : 90,
                    height: large ? 150 : 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(24),
                    ),
                  ),
                ),
                Positioned(
                  right: -14,
                  bottom: -14,
                  child: Icon(
                    event.category.icon,
                    size: large ? 190 : 110,
                    color: Colors.white.withAlpha(40),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(large ? 22 : 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(50),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          event.category.label.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            event.title,
                            maxLines: large ? 6 : 4,
                            overflow: TextOverflow.ellipsis,
                            style: (large
                                    ? textTheme.headlineSmall
                                    : textTheme.titleSmall)
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        formatDateRange(event.startDate, event.endDate),
                        style: TextStyle(
                          color: Colors.white.withAlpha(225),
                          fontWeight: FontWeight.w600,
                          fontSize: large ? 14 : 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
