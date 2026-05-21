import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../providers/events_provider.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../domain/entities/event_entity.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsState = ref.watch(eventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Events'),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.muted,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Icon(Icons.tune_rounded, size: 20),
            ),
            onPressed: () => _showFilterSheet(context, ref),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(eventsProvider.notifier).refresh(),
        color: AppTheme.primary,
        child: _buildBody(context, ref, eventsState),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/events/create'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Event'),
      ).animate().scale(delay: 300.ms, duration: 400.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, EventsState state) {
    if (state.isLoading && state.events.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      );
    }

    if (state.error != null && state.events.isEmpty) {
      return AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Something went wrong',
        subtitle: state.error!,
        actionLabel: 'Retry',
        onAction: () => ref.read(eventsProvider.notifier).refresh(),
      );
    }

    final events = state.filteredEvents;

    if (events.isEmpty) {
      return AppEmptyState(
        icon: Icons.event_outlined,
        title: 'No events yet',
        subtitle: state.filterStatus != null
            ? 'No ${state.filterStatus!.name} events found'
            : 'Create your first event to get started',
        actionLabel: 'Create Event',
        onAction: () => context.go('/events/create'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _EventCard(event: event),
        ).animate().fadeIn(
          delay: Duration(milliseconds: 50 * index),
          duration: 400.ms,
        ).slideX(begin: 0.05);
      },
    );
  }

  void _showFilterSheet(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.read(eventsProvider).filterStatus;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.neutral300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Filter Events',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: currentFilter == null,
                  onTap: () {
                    ref.read(eventsProvider.notifier).setFilter(null);
                    Navigator.pop(context);
                  },
                ),
                ...EventStatus.values.map((status) => _FilterChip(
                  label: status.name[0].toUpperCase() + status.name.substring(1),
                  isSelected: currentFilter == status,
                  color: _statusColor(status),
                  onTap: () {
                    ref.read(eventsProvider.notifier).setFilter(status);
                    Navigator.pop(context);
                  },
                )),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventEntity event;

  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.go('/events/${event.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Status + Date
          Row(
            children: [
              _StatusBadge(status: event.status),
              const Spacer(),
              Icon(Icons.schedule_rounded, size: 14, color: AppTheme.mutedForeground),
              const SizedBox(width: 4),
              Text(
                app_date.DateUtils.timeAgo(event.startDate),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Title
          Text(
            event.title,
            style: Theme.of(context).textTheme.headlineSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          if (event.description != null) ...[
            const SizedBox(height: 4),
            Text(
              event.description!,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: 12),

          // Info row
          Row(
            children: [
              _InfoChip(
                icon: Icons.location_on_outlined,
                label: event.venue,
              ),
              const SizedBox(width: 8),
              _InfoChip(
                icon: Icons.calendar_today_outlined,
                label: app_date.DateUtils.formatShortDate(event.startDate),
              ),
            ],
          ),

          // Capacity bar
          if (event.capacity != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.people_outline_rounded, size: 16, color: AppTheme.mutedForeground),
                const SizedBox(width: 6),
                Text(
                  '${event.attendeeCount}/${event.capacity}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: event.attendeeCount / event.capacity!,
                      minHeight: 4,
                      backgroundColor: AppTheme.muted,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _statusColor(event.status),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final EventStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.name[0].toUpperCase() + status.name.substring(1),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.mutedForeground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppTheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? chipColor.withValues(alpha: 0.1) : AppTheme.muted,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(
            color: isSelected ? chipColor : AppTheme.border,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? chipColor : AppTheme.mutedForeground,
          ),
        ),
      ),
    );
  }
}

Color _statusColor(EventStatus status) {
  return switch (status) {
    EventStatus.upcoming => AppTheme.info,
    EventStatus.ongoing => AppTheme.success,
    EventStatus.ended => AppTheme.neutral400,
    EventStatus.cancelled => AppTheme.destructive,
  };
}
