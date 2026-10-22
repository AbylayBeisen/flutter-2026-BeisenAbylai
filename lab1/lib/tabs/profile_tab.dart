import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../models/event.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.profile,
    required this.events,
    required this.onProfileChanged,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final Profile profile;
  final List<Event> events;
  final ValueChanged<Profile> onProfileChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late final _nameController = TextEditingController(text: widget.profile.name);
  late final _groupController = TextEditingController(text: widget.profile.group);

  @override
  void dispose() {
    _nameController.dispose();
    _groupController.dispose();
    super.dispose();
  }

  void _save() {
    widget.onProfileChanged(Profile(
      name: _nameController.text.trim(),
      group: _groupController.text.trim(),
    ));
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final registeredCount = widget.profile.name.isEmpty
        ? 0
        : widget.events.where((e) => e.containsUser(widget.profile.name)).length;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Text('User Profile', style: textTheme.headlineSmall),
        const SizedBox(height: 16),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _groupController,
          decoration: const InputDecoration(
            labelText: 'Group (e.g. IT-2302)',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'You are on $registeredCount event lists',
              style: textTheme.titleMedium,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Theme Mode', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: Text('System')),
            ButtonSegment(value: ThemeMode.light, label: Text('Light')),
            ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
          ],
          selected: {widget.themeMode},
          onSelectionChanged: (selected) => widget.onThemeModeChanged(selected.first),
        ),
      ],
    );
  }
}