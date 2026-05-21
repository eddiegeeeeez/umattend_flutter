import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Reusable status badge widget
class AppBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool showDot;

  const AppBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.showDot = true,
  });

  // Preset constructors for common statuses
  factory AppBadge.upcoming() => const AppBadge(label: 'Upcoming', color: AppTheme.info);
  factory AppBadge.ongoing() => const AppBadge(label: 'Ongoing', color: AppTheme.success);
  factory AppBadge.ended() => const AppBadge(label: 'Ended', color: AppTheme.neutral400);
  factory AppBadge.cancelled() => const AppBadge(label: 'Cancelled', color: AppTheme.destructive);
  factory AppBadge.active() => const AppBadge(label: 'Active', color: AppTheme.success);

  @override
  Widget build(BuildContext context) {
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
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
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
