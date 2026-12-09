import 'dart:io';

import 'package:flutter/material.dart';

import '../../mentors/domain/mentor.dart';
import '../domain/session_details.dart';
import 'session_form_screen.dart';
import 'sessions_controller.dart';

class SessionDetailScreen extends StatelessWidget {
  final SessionDetails details;
  final SessionsController controller;
  final List<Mentor> mentors;

  const SessionDetailScreen({
    super.key,
    required this.details,
    required this.controller,
    required this.mentors,
  });

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete session?'),
        content: Text('Remove "${details.session.topic}" from your sessions?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final ok = await controller.deleteSession(details.session.id);
    if (!context.mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pop();
    } else {
      final msg = controller.errorMessage ?? 'Delete failed.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = details.session;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Details'),
        actions: [
          IconButton(
            onPressed: controller.isBusy
                ? null
                : () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SessionFormScreen(
                    controller: controller,
                    mentors: mentors,
                    initialMentorId: session.mentorId,
                    existingSession: session,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: controller.isBusy ? null : () => _confirmAndDelete(context),
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.topic,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text('Mentor: ${details.mentorName}'),
              Text('Specialty: ${details.mentorSpecialty}'),
              Text('Department: ${details.mentorDepartment}'),
              Text('Date & Time: ${session.scheduledDate}'),
              Text('Status: ${session.status}'),
              if (session.notes != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Notes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(session.notes!),
              ],
              if (session.photoPath != null) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(session.photoPath!),
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Text('Attachment unavailable.'),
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