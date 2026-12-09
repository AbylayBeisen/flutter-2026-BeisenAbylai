import 'package:flutter/material.dart';

import '../../../core/widgets/state_views.dart';
import '../domain/mentor.dart';
import 'mentor_detail_screen.dart';
import 'mentors_controller.dart';

class MentorsListScreen extends StatefulWidget {
  final MentorsController controller;
  final void Function(Mentor mentor)? onBookMentor;

  const MentorsListScreen({
    super.key,
    required this.controller,
    this.onBookMentor,
  });

  @override
  State<MentorsListScreen> createState() => _MentorsListScreenState();
}

class _MentorsListScreenState extends State<MentorsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(Mentor mentor) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MentorDetailScreen(
          mentor: mentor,
          onBookMentor: widget.onBookMentor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    return Column(
      children: [
        if (ctrl.isFromCache)
          StaleCacheBanner(
            message: ctrl.cachedAt != null
                ? 'Showing cached mentors from ${ctrl.cachedAt!.toIso8601String().substring(0, 16)}.'
                : 'Showing cached mentors while offline.',
            onRetry: ctrl.loadFirstPage,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: ctrl.onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search by name or topic',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  ctrl.onSearchChanged('');
                  setState(() {});
                },
              ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: ctrl.specialties.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final spec = ctrl.specialties[index];
              final selected = ctrl.selectedSpecialty == spec;
              return ChoiceChip(
                label: Text(spec),
                selected: selected,
                onSelected: (_) => ctrl.setSpecialtyFilter(spec),
              );
            },
          ),
        ),
        Expanded(child: _buildBody(context, ctrl)),
      ],
    );
  }

  Widget _buildBody(BuildContext context, MentorsController ctrl) {
    switch (ctrl.state) {
      case MentorsViewState.loading:
        return const LoadingStateView();
      case MentorsViewState.error:
        return ErrorStateView(
          message: ctrl.errorMessage ?? 'Error loading mentors.',
          onRetry: ctrl.loadFirstPage,
        );
      case MentorsViewState.empty:
        return EmptyStateView(
          message: 'No mentors match the current filter.',
          actionLabel: 'Reset filters',
          onAction: () {
            _searchController.clear();
            ctrl.onSearchChanged('');
            ctrl.setSpecialtyFilter('All');
          },
        );
      case MentorsViewState.content:
        final items = ctrl.visibleMentors;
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
                  childAspectRatio: 2.2,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) => _MentorCard(
                  mentor: items[index],
                  onTap: () => _openDetail(items[index]),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length + (ctrl.canLoadMore ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == items.length) {
                  return Center(
                    child: OutlinedButton(
                      onPressed: ctrl.isLoadingMore ? null : ctrl.loadMore,
                      child: ctrl.isLoadingMore
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text('Load more'),
                    ),
                  );
                }
                final mentor = items[index];
                return _MentorCard(
                  mentor: mentor,
                  onTap: () => _openDetail(mentor),
                );
              },
            );
          },
        );
    }
  }
}

class _MentorCard extends StatelessWidget {
  final Mentor mentor;
  final VoidCallback onTap;

  const _MentorCard({
    required this.mentor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(mentor.fullName),
        subtitle: Text('${mentor.specialty} · ${mentor.department}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star, size: 18),
            const SizedBox(width: 4),
            Text(mentor.rating.toStringAsFixed(1)),
          ],
        ),
      ),
    );
  }
}