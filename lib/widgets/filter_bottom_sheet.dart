import 'package:flutter/material.dart';

import '../models/event_item.dart';

/// Kondisi filter daftar seminar.
class EventFilter {
  const EventFilter({this.categories = const {}, this.onlyFree = false});

  final Set<EventCategory> categories;
  final bool onlyFree;

  bool get isActive => categories.isNotEmpty || onlyFree;
  int get activeCount => categories.length + (onlyFree ? 1 : 0);

  EventFilter copyWith({Set<EventCategory>? categories, bool? onlyFree}) {
    return EventFilter(
      categories: categories ?? this.categories,
      onlyFree: onlyFree ?? this.onlyFree,
    );
  }

  bool matches(EventItem event) {
    final categoryOk = categories.isEmpty || categories.contains(event.category);
    final priceOk = !onlyFree || event.isFree;
    return categoryOk && priceOk;
  }
}

/// Menampilkan bottom sheet filter. Mengembalikan filter baru atau null jika ditutup.
Future<EventFilter?> showEventFilterSheet(
  BuildContext context,
  EventFilter current,
) {
  return showModalBottomSheet<EventFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => _FilterSheet(initial: current),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});

  final EventFilter initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late Set<EventCategory> _categories;
  late bool _onlyFree;

  @override
  void initState() {
    super.initState();
    _categories = {...widget.initial.categories};
    _onlyFree = widget.initial.onlyFree;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Filter Seminar',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Text('Kategori', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in EventCategory.values)
                  FilterChip(
                    avatar: Icon(
                      category.icon,
                      size: 18,
                      color: _categories.contains(category)
                          ? Colors.white
                          : category.colorFor(brightness),
                    ),
                    label: Text(category.label),
                    selected: _categories.contains(category),
                    selectedColor: category.color,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _categories.contains(category)
                          ? Colors.white
                          : null,
                    ),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _categories.add(category);
                      } else {
                        _categories.remove(category);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hanya seminar gratis'),
              value: _onlyFree,
              onChanged: (value) => setState(() => _onlyFree = value),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      _categories.clear();
                      _onlyFree = false;
                    }),
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(
                      EventFilter(categories: _categories, onlyFree: _onlyFree),
                    ),
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
