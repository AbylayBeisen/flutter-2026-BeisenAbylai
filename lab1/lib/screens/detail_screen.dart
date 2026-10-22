import 'dart:async';
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/format.dart';

class DetailArgs {
  const DetailArgs({
    required this.event,
    required this.userName,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleJoin,
    required this.onSwitchToProfile,
  });

  final Event event;
  final String userName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleJoin;
  final VoidCallback onSwitchToProfile;
}

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.args});

  final DetailArgs args;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Event _event = widget.args.event;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handlePrimaryAction() async {
    if (widget.args.userName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please set your name in profile first'),
          action: SnackBarAction(
            label: 'Profile',
            onPressed: widget.args.onSwitchToProfile,
          ),
        ),
      );
      return;
    }

    final isJoined = _event.containsUser(widget.args.userName);
    final action = isJoined ? 'Leave' : 'Register';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$action \x27${_event.title}\x27?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      widget.args.onToggleJoin();
      setState(() {
        final newAttendees = List<String>.from(_event.attendees);
        if (isJoined) {
          newAttendees.remove(widget.args.userName);
        } else {
          newAttendees.add(widget.args.userName);
        }
        _event = _event.copyWith(attendees: newAttendees);
      });
    }
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete event?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      widget.args.onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isJoined = _event.containsUser(widget.args.userName);
    final canJoin = isJoined || !_event.isFull;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') widget.args.onEdit();
                if (value == 'delete') _confirmDelete();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            SizedBox(
              height: 200,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/header.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colorScheme.primary, colorScheme.tertiary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ),
                  Container(color: Colors.black45),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        CircleAvatar(
                          backgroundColor: categoryColor(_event.category, colorScheme),
                          child: Icon(_event.category.icon, color: colorScheme.onPrimary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _event.category.label,
                                  style: textTheme.labelSmall,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _event.title,
                                style: textTheme.titleLarge?.copyWith(color: Colors.white),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        switch (_event.countdown) {
                          Upcoming(duration: final d) => 'In ${d.inDays}d ${d.inHours % 24}h',
                          Started() => 'Started',
                          Ended() => 'Ended',
                        },
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            TabBar(
              tabs: [
                const Tab(text: 'About'),
                Tab(text: 'Attendees (${_event.count})'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(16.0),
                    children: [
                      ListTile(
                        leading: const Icon(Icons.calendar_today),
                        title: Text(formatDate(_event.when)),
                      ),
                      ListTile(
                        leading: Icon(_event.mode ? Icons.link : Icons.location_on),
                        title: Text(_event.location),
                      ),
                      ListTile(
                        leading: const Icon(Icons.people),
                        title: Text('${_event.places.taken} / ${_event.limit} places taken'),
                        subtitle: Text('${_event.places.free} left'),
                      ),
                      if (_event.description != null) ...[
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(_event.description!),
                        ),
                      ],
                    ],
                  ),
                  _event.attendees.isEmpty
                      ? const Center(child: Text('Nobody registered yet'))
                      : ListView.separated(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _event.attendees.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final name = _event.attendees[index];
                      final isYou = name == widget.args.userName;
                      return ListTile(
                        title: Text(
                          name,
                          style: TextStyle(
                            fontWeight: isYou ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: isYou
                            ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('You'),
                        )
                            : null,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: FilledButton(
              onPressed: canJoin && !_event.isPast ? _handlePrimaryAction : null,
              child: Text(isJoined ? 'Leave Event' : 'Register'),
            ),
          ),
        ),
      ),
    );
  }
}