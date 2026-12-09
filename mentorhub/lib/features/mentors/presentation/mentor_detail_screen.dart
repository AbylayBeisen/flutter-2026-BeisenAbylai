import 'package:flutter/material.dart';

import '../domain/mentor.dart';

class MentorDetailScreen extends StatelessWidget {
  final Mentor mentor;
  final void Function(Mentor mentor)? onBookMentor;

  const MentorDetailScreen({
    super.key,
    required this.mentor,
    this.onBookMentor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(mentor.fullName)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mentor.specialty,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Department: ${mentor.department} · Rating: ${mentor.rating.toStringAsFixed(1)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                mentor.bio,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (onBookMentor != null) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onBookMentor!(mentor);
                    },
                    icon: const Icon(Icons.event_available),
                    label: const Text('Book Session with Mentor'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}