import 'package:flutter/material.dart';

import '../../../core/widgets/state_views.dart';
import '../../mentors/domain/mentor.dart';
import '../domain/session_details.dart';
import 'session_detail_screen.dart';
import 'session_form_screen.dart';
import 'sessions_controller.dart';

class SessionsListScreen extends StatelessWidget {
  final SessionsController controller;
  final List<Mentor> mentors;
  final int? preselectedMentorId;
  final VoidCallback? onConsumePreselectedMentor;

  const SessionsListScreen({
    super.key,
    required this.controller,
    required this.mentors,
    this.preselectedMentorId,
    this.onConsumePreselectedMentor,
  });

  Future<void> _openForm(BuildContext context, {SessionDetails? existing}) async {
    final initialMentorId = existing?.session.mentorId ??
        preselectedMentorId ??
        (mentors.isNotEmpty ? mentors.first.id : 1);
    onConsumePreselectedMentor?.call();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SessionFormScreen(
          controller: controller,
          mentors: mentors,
          initialMentorId: initialMentorId,
          existingSession: existing?.session,
        ),
      ),
    );
  }

  Future<void> _openDetail(BuildContext context, SessionDetails item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SessionDetailScreen(
          details: item,
          controller: controller,
          mentors: mentors,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: ctrl.isBusy ? null : () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Text(
                  'Planned: ${ctrl.plannedCount}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  'Total: ${ctrl.details.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(context, ctrl)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, SessionsController ctrl) {
    switch (ctrl.state) {
      case SessionsViewState.loading:
        return const LoadingStateView();
      case SessionsViewState.error:
        return ErrorStateView(
          message: ctrl.errorMessage ?? 'Error loading sessions.',
          onRetry: ctrl.loadSessions,
        );
      case SessionsViewState.empty:
        return EmptyStateView(
          message: 'No mentorship sessions booked yet.',
          actionLabel: 'Book session',
          onAction: () => _openForm(context),
        );
      case SessionsViewState.content:
        final items = ctrl.details;
        return LayoutBuilder(
          builder: (context, constraints) {
            final useGrid = constraints.maxWidth >= 600;
            if (useGrid) {
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 2.1,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => _SessionCard(
                  item: items[index],
                  onTap: () => _openDetail(context, items[index]),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _SessionCard(
                item: items[index],
                onTap: () => _openDetail(context, items[index]),
              ),
            );
          },
        );
    }
  }
}

class _SessionCard extends StatelessWidget {
  final SessionDetails item;
  final VoidCallback onTap;

  const _SessionCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(item.session.topic),
        subtitle: Text(
          '${item.mentorName} (${item.mentorSpecialty}) · ${item.session.scheduledDate}',
        ),
        trailing: Chip(label: Text(item.session.status)),
      ),
    );
  }
}