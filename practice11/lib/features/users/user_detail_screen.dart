import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Username: ${user.username}'),
            const SizedBox(height: 8),
            Text('Email: ${user.email}'),
            const SizedBox(height: 8),
            Text('Phone: ${user.phone}'),
            const SizedBox(height: 8),
            Text('Website: ${user.website ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('City: ${user.address.city}'),
            const SizedBox(height: 8),
            Text('Company: ${user.company.name}'),
            if (kDebugMode) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Clipboard.setData(const ClipboardData(text: 'mock_token_123'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Token copied to clipboard')),
                  );
                },
                child: const Text('Copy token to clipboard'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
