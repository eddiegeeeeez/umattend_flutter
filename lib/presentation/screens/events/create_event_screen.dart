import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/events_provider.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../../core/theme/app_theme.dart';

class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key});

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _venueController = TextEditingController();
  final _capacityController = TextEditingController();

  DateTime? _startDate;
  TimeOfDay? _startTime;
  DateTime? _endDate;
  TimeOfDay? _endTime;

  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _venueController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Event'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go('/events'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Title
            AppTextField(
              label: 'Event Title',
              hint: 'e.g. Tech Summit 2024',
              controller: _titleController,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Title is required';
                if (value.length < 3) return 'Title must be at least 3 characters';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Description
            AppTextField(
              label: 'Description',
              hint: 'Tell attendees what this event is about...',
              controller: _descriptionController,
              maxLines: 4,
            ),
            const SizedBox(height: 20),

            // Venue
            AppTextField(
              label: 'Venue',
              hint: 'e.g. UM Auditorium, Building A',
              controller: _venueController,
              prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Venue is required';
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Start Date & Time
            Text('Start', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _DatePickerButton(
                  label: _startDate != null
                      ? DateFormat('MMM dd, yyyy').format(_startDate!)
                      : 'Select date',
                  icon: Icons.calendar_today_rounded,
                  onTap: () => _selectDate(context, isStart: true),
                )),
                const SizedBox(width: 12),
                Expanded(child: _DatePickerButton(
                  label: _startTime != null
                      ? _startTime!.format(context)
                      : 'Select time',
                  icon: Icons.schedule_rounded,
                  onTap: () => _selectTime(context, isStart: true),
                )),
              ],
            ),
            const SizedBox(height: 20),

            // End Date & Time
            Text('End', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _DatePickerButton(
                  label: _endDate != null
                      ? DateFormat('MMM dd, yyyy').format(_endDate!)
                      : 'Select date',
                  icon: Icons.calendar_today_rounded,
                  onTap: () => _selectDate(context, isStart: false),
                )),
                const SizedBox(width: 12),
                Expanded(child: _DatePickerButton(
                  label: _endTime != null
                      ? _endTime!.format(context)
                      : 'Select time',
                  icon: Icons.schedule_rounded,
                  onTap: () => _selectTime(context, isStart: false),
                )),
              ],
            ),
            const SizedBox(height: 20),

            // Capacity
            AppTextField(
              label: 'Capacity (Optional)',
              hint: 'Max number of attendees',
              controller: _capacityController,
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Icons.people_outline_rounded, size: 20),
            ),
            const SizedBox(height: 32),

            // Submit
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleCreateEvent,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Create Event',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, {required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
      firstDate: isStart ? DateTime.now() : (_startDate ?? DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _selectTime(BuildContext context, {required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: (isStart ? _startTime : _endTime) ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  Future<void> _handleCreateEvent() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null || _startTime == null) {
      _showError('Please select start date and time');
      return;
    }
    if (_endDate == null || _endTime == null) {
      _showError('Please select end date and time');
      return;
    }

    final startDateTime = DateTime(
      _startDate!.year, _startDate!.month, _startDate!.day,
      _startTime!.hour, _startTime!.minute,
    );
    final endDateTime = DateTime(
      _endDate!.year, _endDate!.month, _endDate!.day,
      _endTime!.hour, _endTime!.minute,
    );

    if (endDateTime.isBefore(startDateTime)) {
      _showError('End time must be after start time');
      return;
    }

    setState(() => _isLoading = true);

    final success = await ref.read(eventsProvider.notifier).createEvent(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
      venue: _venueController.text.trim(),
      startDate: startDateTime,
      endDate: endDateTime,
      capacity: _capacityController.text.isNotEmpty
          ? int.tryParse(_capacityController.text)
          : null,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Event created successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        context.go('/events');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.destructive),
    );
  }
}

class _DatePickerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _DatePickerButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.mutedForeground),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: label.startsWith('Select')
                      ? AppTheme.mutedForeground
                      : AppTheme.foreground,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
