import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/events_provider.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../domain/entities/attendance_entity.dart';

class AttendanceHistoryScreen extends ConsumerWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(attendanceHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: historyAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
        error: (error, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Something went wrong',
          subtitle: error.toString(),
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(attendanceHistoryProvider),
        ),
        data: (records) {
          if (records.isEmpty) {
            return const AppEmptyState(
              icon: Icons.history_rounded,
              title: 'No attendance records',
              subtitle: 'Your attendance history will appear here after you check in to events.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(attendanceHistoryProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HistoryCard(record: records[index]),
                ).animate().fadeIn(
                  delay: Duration(milliseconds: 50 * index),
                  duration: 300.ms,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final AttendanceEntity record;

  const _HistoryCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final isActive = record.isCheckedIn;
    final statusColor = isActive ? AppTheme.success : AppTheme.neutral400;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          // Status indicator
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Icon(
              isActive ? Icons.login_rounded : Icons.logout_rounded,
              color: statusColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),

          // Event info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.eventTitle ?? 'Event',
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                if (record.eventVenue != null)
                  Text(
                    record.eventVenue!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (record.checkInTime != null) ...[
                      Icon(Icons.login_rounded, size: 12, color: AppTheme.mutedForeground),
                      const SizedBox(width: 4),
                      Text(
                        app_date.DateUtils.formatDateTime(record.checkInTime!),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: Text(
              isActive ? 'Active' : 'Done',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
