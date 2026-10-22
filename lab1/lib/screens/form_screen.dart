import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/format.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.event});

  final Event? event;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _title = TextEditingController(text: widget.event?.title ?? '');
  late final _location = TextEditingController(text: widget.event?.location ?? '');
  late final _limit = TextEditingController(text: widget.event?.limit.toString() ?? '40');
  late final _description = TextEditingController(text: widget.event?.description ?? '');

  late EventCategory _category = widget.event?.category ?? EventCategory.tech;
  late DateTime _when = widget.event?.when ?? DateTime.now().add(const Duration(days: 1));
  late bool _mode = widget.event?.mode ?? false;

  late final String _initialSnapshot = _buildSnapshot();

  bool get _dirty => _buildSnapshot() != _initialSnapshot;

  String _buildSnapshot() => '${_title.text}|${_location.text}|${_limit.text}|${_description.text}|$_category|$_when|$_mode';

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _limit.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (time == null || !mounted) return;

    setState(() {
      _when = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final updated = Event(
        title: _title.text.trim(),
        category: _category,
        when: _when,
        location: _location.text.trim(),
        limit: int.parse(_limit.text),
        attendees: widget.event?.attendees ?? [],
        mode: _mode,
        description: _description.text.trim().isEmpty ? null : _description.text.trim(),
        favourite: widget.event?.favourite ?? false,
      );

      Navigator.of(context).pop(updated);
    }
  }

  Future<bool> _onWillPop() async {
    if (!_dirty) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Keep editing')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Discard')),
        ],
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.event == null ? 'New Event' : 'Edit Event')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              children: [
                TextFormField(
                  controller: _title,
                  maxLength: 60,
                  decoration: const InputDecoration(labelText: 'Title (3–60 chars)', border: OutlineInputBorder()),
                  validator: (v) {
                    final len = (v ?? '').trim().length;
                    if (len < 3 || len > 60) return 'Must be between 3 and 60 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<EventCategory>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: [
                    for (final c in EventCategory.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (c) => setState(() => _category = c!),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Online Mode'),
                  value: _mode,
                  onChanged: (m) => setState(() => _mode = m),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _location,
                  decoration: InputDecoration(
                    labelText: _mode ? 'Link (must contain ://)' : 'Venue / Place',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final val = (v ?? '').trim();
                    if (val.isEmpty) return 'Field is required';
                    if (_mode && !val.contains('://')) return 'Must be a valid link with ://';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _limit,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Limit (1–500)', border: OutlineInputBorder()),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n < 1 || n > 500) return 'Enter a number between 1 and 500';
                    if (widget.event != null && n < widget.event!.count) {
                      return 'Cannot be below current attendees count (${widget.event!.count})';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDateTime,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Date & Time', border: OutlineInputBorder()),
                    child: Text(formatDate(_when)),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description (optional)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save Event'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}