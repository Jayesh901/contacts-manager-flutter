import 'package:flutter/material.dart';
import '../../domain/entities/sync_status.dart';

class SyncBadge extends StatelessWidget {
  final SyncStatus status;
  final bool compact;

  const SyncBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    Color bgColor;
    IconData icon;
    String label;

    switch (status) {
      case SyncStatus.synced:
        color = const Color(0xFF10B981); // Emerald Green
        bgColor = const Color(0xFF10B981).withValues(alpha: 0.12);
        icon = Icons.check_circle_rounded;
        label = 'Synced';
        break;
      case SyncStatus.pending:
        color = const Color(0xFFF59E0B); // Amber Orange
        bgColor = const Color(0xFFF59E0B).withValues(alpha: 0.12);
        icon = Icons.sync_rounded;
        label = 'Pending';
        break;
      case SyncStatus.failed:
        color = const Color(0xFFEF4444); // Crimson Red
        bgColor = const Color(0xFFEF4444).withValues(alpha: 0.12);
        icon = Icons.error_rounded;
        label = 'Failed';
        break;
    }

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

