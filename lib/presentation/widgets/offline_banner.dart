import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  final bool isOffline;
  final bool isSyncing;

  const OfflineBanner({
    super.key,
    required this.isOffline,
    this.isSyncing = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!isOffline && !isSyncing) return const SizedBox.shrink();

    final gradientColors = isOffline
        ? [const Color(0xFFD97706), const Color(0xFFB45309)] // Warm Amber Gradient
        : [const Color(0xFF4F46E5), const Color(0xFF0EA5E9)]; // Electric Indigo-Cyan Gradient

    final message = isOffline
        ? 'Offline Mode — Changes saved locally & queued for sync'
        : 'Syncing pending mutations with server...';

    final icon = isOffline ? Icons.wifi_off_rounded : Icons.sync_rounded;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

