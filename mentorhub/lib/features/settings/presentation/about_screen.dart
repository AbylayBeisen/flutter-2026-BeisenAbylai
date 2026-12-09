import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final host = Uri.tryParse(AppConfig.catalogueBaseUrl)?.host ?? AppConfig.catalogueBaseUrl;
    return Scaffold(
      appBar: AppBar(title: const Text('About MentorHub')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ListTile(
            title: const Text('Version'),
            subtitle: const Text(AppConfig.appVersion),
          ),
          ListTile(
            title: const Text('Mode'),
            subtitle: Text(AppConfig.useFakes ? 'USE_FAKES=true' : 'USE_FAKES=false'),
          ),
          ListTile(
            title: const Text('Environment'),
            subtitle: const Text(AppConfig.envName),
          ),
          ListTile(
            title: const Text('Host'),
            subtitle: Text(host),
          ),
        ],
      ),
    );
  }
}