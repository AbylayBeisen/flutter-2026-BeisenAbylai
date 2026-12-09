import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/errors/app_logger.dart';
import '../../mentors/domain/mentor.dart';
import '../domain/session.dart';
import 'sessions_controller.dart';

class SessionFormScreen extends StatefulWidget {
  final SessionsController controller;
  final List<Mentor> mentors;
  final int initialMentorId;
  final MentorshipSession? existingSession;

  const SessionFormScreen({
    super.key,
    required this.controller,
    required this.mentors,
    required this.initialMentorId,
    this.existingSession,
  });

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late int _selectedMentorId;
  late String _status;
  late TextEditingController _topicController;
  late TextEditingController _dateController;
  late TextEditingController _notesController;
  String? _photoPath;

  bool get _isEdit => widget.existingSession != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingSession;
    _selectedMentorId = existing?.mentorId ?? widget.initialMentorId;
    _status = existing?.status ?? 'planned';
    _topicController = TextEditingController(text: existing?.topic ?? '');
    _dateController = TextEditingController(
      text: existing?.scheduledDate ?? '2026-12-15 16:00',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _photoPath = existing?.photoPath;
  }

  @override
  void dispose() {
    _topicController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 75);
      if (picked != null && mounted) {
        setState(() {
          _photoPath = picked.path;
        });
      }
    } catch (e, st) {
      logError('SessionFormScreen', e, st);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open image source.')),
        );
      }
    }
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }
    FocusScope.of(context).unfocus();
    final session = MentorshipSession(
      id: widget.existingSession?.id ?? '',
      mentorId: _selectedMentorId,
      topic: _topicController.text.trim(),
      scheduledDate: _dateController.text.trim(),
      status: _status,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      photoPath: _photoPath,
    );
    final ok = await widget.controller.saveSession(session, isEdit: _isEdit);
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pop();
    } else {
      final msg = widget.controller.errorMessage ?? 'Save failed.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = widget.controller.isBusy;
    final mentorItems = widget.mentors.isNotEmpty
        ? widget.mentors
        : [
      Mentor(
        id: _selectedMentorId,
        fullName: 'Mentor #$_selectedMentorId',
        specialty: 'Mentorship',
        department: 'General',
        rating: 4.8,
        bio: '',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Session' : 'New Session'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: mentorItems.any((m) => m.id == _selectedMentorId)
                      ? _selectedMentorId
                      : mentorItems.first.id,
                  decoration: const InputDecoration(
                    labelText: 'Mentor',
                    border: OutlineInputBorder(),
                  ),
                  items: mentorItems
                      .map(
                        (m) => DropdownMenuItem<int>(
                      value: m.id,
                      child: Text('${m.fullName} · ${m.specialty}'),
                    ),
                  )
                      .toList(),
                  onChanged: isBusy
                      ? null
                      : (value) {
                    if (value != null) {
                      setState(() => _selectedMentorId = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _topicController,
                  enabled: !isBusy,
                  decoration: const InputDecoration(
                    labelText: 'Topic',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Topic is required';
                    }
                    if (value.trim().length < 3) {
                      return 'Topic must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _dateController,
                  enabled: !isBusy,
                  decoration: const InputDecoration(
                    labelText: 'Date & Time',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Schedule is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'planned', child: Text('planned')),
                    DropdownMenuItem(value: 'completed', child: Text('completed')),
                  ],
                  onChanged: isBusy
                      ? null
                      : (value) {
                    if (value != null) {
                      setState(() => _status = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  enabled: !isBusy,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isBusy ? null : () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Gallery'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isBusy ? null : () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera),
                        label: const Text('Camera'),
                      ),
                    ),
                  ],
                ),
                if (_photoPath != null) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(_photoPath!),
                      height: 160,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Text('Attachment selected.'),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isBusy ? null : _save,
                  child: isBusy
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : Text(_isEdit ? 'Save Changes' : 'Create Session'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}