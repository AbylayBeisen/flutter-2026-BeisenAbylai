import 'package:flutter/material.dart';
import '../models/event.dart';
import '../widgets/event_tile.dart';

class FavouritesTab extends StatelessWidget {
  const FavouritesTab({
    super.key,
    required this.events,
    required this.onEventTap,
    required this.onFavouriteToggle,
  });

  final List<Event> events;
  final ValueChanged<Event> onEventTap;
  final ValueChanged<Event> onFavouriteToggle;

  @override
  Widget build(BuildContext context) {
    final favs = events.where((e) => e.favourite).toList();

    if (favs.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No favourite events yet'),
          ],
        ),
      );
    }

    return LayoutBuilder(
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
            itemCount: favs.length,
            itemBuilder: (context, index) => EventTile(
              event: favs[index],
              onTap: () => onEventTap(favs[index]),
              onFavouriteToggle: () => onFavouriteToggle(favs[index]),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16.0),
          itemCount: favs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) => EventTile(
            event: favs[index],
            onTap: () => onEventTap(favs[index]),
            onFavouriteToggle: () => onFavouriteToggle(favs[index]),
          ),
        );
      },
    );
  }
}