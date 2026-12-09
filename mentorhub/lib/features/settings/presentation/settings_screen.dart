import 'package:flutter/material.dart';

import 'about_screen.dart';
import 'settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  final SettingsController controller;
  final VoidCallback onClearCache;
  final VoidCallback onLogout;

  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onClearCache,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('Dark Theme'),
          subtitle: const Text('Switch between light and dark appearance'),
          value: controller.isDark,
          onChanged: controller.setDarkMode,
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.cleaning_services_outlined),
          title: const Text('Clear Mentors Cache'),
          onTap: () {
            onClearCache();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Catalogue cache cleared.')),
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AboutScreen(),
              ),
            );
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign Out'),
          onTap: onLogout,
        ),
      ],
    );
  }
}