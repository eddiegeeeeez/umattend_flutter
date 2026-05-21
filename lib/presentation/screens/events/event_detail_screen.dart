import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../providers/events_provider.dart';
import '../../providers/service_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../domain/entities/event_entity.dart';

class EventDetailScreen extends ConsumerWidget {
  final String eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventDetailProvider(eventId));

    return Scaffold(
      body: eventAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppTheme.destructive),
              const SizedBox(height: 16),
              Text('Failed to load event', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(eventDetailProvider(eventId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (event) {
          if (event == null) {
            return const Center(child: Text('Event not found'));
          }
          return _EventDetailBody(event: event);
        },
      ),
    );
  }
}

class _EventDetailBody extends ConsumerWidget {
  final EventEntity event;

  const _EventDetailBody({required this.event});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        // Hero App Bar
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              backgroundColor: Colors.black.withValues(alpha: 0.3),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => context.go('/events'),
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Icon(
                    _eventIcon(event.status),
                    size: 56,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      event.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status + Actions
                Row(
                  children: [
                    _StatusChip(status: event.status),
                    const Spacer(),
                    if (event.status == EventStatus.ongoing) ...[
                      ElevatedButton.icon(
                        onPressed: () => _handleCheckIn(context, ref),
                        icon: const Icon(Icons.login_rounded, size: 18),
                        label: const Text('Check In'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.success,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ).animate().fadeIn(duration: 400.ms),

                const SizedBox(height: 24),

                // Info Cards
                _DetailCard(
                  icon: Icons.calendar_today_rounded,
                  title: 'Date & Time',
                  value: app_date.DateUtils.formatDateRange(event.startDate, event.endDate),
                  color: AppTheme.info,
                ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideX(begin: 0.05),

                const SizedBox(height: 12),

                _DetailCard(
                  icon: Icons.location_on_rounded,
                  title: 'Venue',
                  value: event.venue,
                  color: AppTheme.primary,
                ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideX(begin: 0.05),

                if (event.capacity != null) ...[
                  const SizedBox(height: 12),
                  _DetailCard(
                    icon: Icons.people_rounded,
                    title: 'Capacity',
                    value: '${event.attendeeCount} / ${event.capacity} attendees',
                    color: AppTheme.success,
                    trailing: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: event.attendeeCount / event.capacity!,
                        minHeight: 6,
                        backgroundColor: AppTheme.muted,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.success),
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideX(begin: 0.05),
                ],

                const SizedBox(height: 24),

                // Description
                if (event.description != null) ...[
                  Text('About', style: Theme.of(context).textTheme.headlineMedium)
                    .animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: 8),
                  Text(
                    event.description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.mutedForeground,
                      height: 1.6,
                    ),
                  ).animate().fadeIn(delay: 450.ms),
                  const SizedBox(height: 24),
                ],

                // QR Code
                if (event.qrCode != null) ...[
                  Text('Event QR Code', style: Theme.of(context).textTheme.headlineMedium)
                    .animate().fadeIn(delay: 500.ms),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        boxShadow: AppTheme.shadowSm,
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: QrImageView(
                        data: event.qrCode!,
                        version: QrVersions.auto,
                        size: 180,
                        gapless: true,
                      ),
                    ),
                  ).animate().fadeIn(delay: 550.ms).scale(begin: const Offset(0.9, 0.9)),
                ],

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _handleCheckIn(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(eventRepositoryProvider);
    final result = await repo.checkIn(event.id);

    if (context.mounted) {
      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message),
              backgroundColor: AppTheme.destructive,
            ),
          );
        },
        (record) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Checked in successfully!'),
              backgroundColor: AppTheme.success,
            ),
          );
          ref.invalidate(eventDetailProvider(event.id));
        },
      );
    }
  }

  IconData _eventIcon(EventStatus status) {
    return switch (status) {
      EventStatus.upcoming => Icons.event_rounded,
      EventStatus.ongoing => Icons.play_circle_rounded,
      EventStatus.ended => Icons.check_circle_rounded,
      EventStatus.cancelled => Icons.cancel_rounded,
    };
  }
}

class _StatusChip extends StatelessWidget {
  final EventStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _getColor();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            status.name[0].toUpperCase() + status.name.substring(1),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getColor() {
    return switch (status) {
      EventStatus.upcoming => AppTheme.info,
      EventStatus.ongoing => AppTheme.success,
      EventStatus.ended => AppTheme.neutral400,
      EventStatus.cancelled => AppTheme.destructive,
    };
  }
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final Widget? trailing;

  const _DetailCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 2),
                Text(value, style: Theme.of(context).textTheme.titleMedium),
                if (trailing != null) ...[
                  const SizedBox(height: 8),
                  trailing!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
