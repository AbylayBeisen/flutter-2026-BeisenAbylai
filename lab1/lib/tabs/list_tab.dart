import 'package:flutter/material.dart';
import '../models/event.dart';
import '../widgets/event_tile.dart';

class ListTab extends StatefulWidget {
  const ListTab({
    super.key,
    required this.events,
    required this.onEventTap,
    required this.onFavouriteToggle,
    required this.onAddPressed,
  });

  final List<Event> events;
  final ValueChanged<Event> onEventTap;
  final ValueChanged<Event> onFavouriteToggle;
  final VoidCallback onAddPressed;

  @override
  State<ListTab> createState() => _ListTabState();
}

class _ListTabState extends State<ListTab> {
  final _search = TextEditingController();
  EventCategory? _category;
  bool _past = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.toLowerCase();
    final filtered = widget.events.where((e) {
      if (query.isNotEmpty && !e.title.toLowerCase().contains(query)) {
        return false;
      }
      if (_category != null && e.category != _category) {
        return false;
      }
      if (!_past && e.isPast) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search events...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _search.clear();
                    setState(() {});
                  },
                )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _category == null,
                  onSelected: (s) {
                    if (s) setState(() => _category = null);
                  },
                ),
                const SizedBox(width: 8),
                for (final c in EventCategory.values) ...[
                  ChoiceChip(
                    label: Text(c.label),
                    selected: _category == c,
                    onSelected: (s) {
                      if (s) setState(() => _category = c);
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                FilterChip(
                  label: const Text('Past items'),
                  selected: _past,
                  onSelected: (s) => setState(() => _past = s),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No events found'),
                ],
              ),
            )
                : LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 600) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 360,
                      mainAxisExtent: 110,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => EventTile(
                      event: filtered[index],
                      onTap: () => widget.onEventTap(filtered[index]),
                      onFavouriteToggle: () => widget.onFavouriteToggle(filtered[index]),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => EventTile(
                    event: filtered[index],
                    onTap: () => widget.onEventTap(filtered[index]),
                    onFavouriteToggle: () => widget.onFavouriteToggle(filtered[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: widget.onAddPressed,
        child: const Icon(Icons.add),
      ),
    );
  }
}