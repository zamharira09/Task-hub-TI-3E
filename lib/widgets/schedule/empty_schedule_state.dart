import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class EmptyScheduleState extends StatelessWidget {
  final String dayName;

  const EmptyScheduleState({super.key, required this.dayName});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.5)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0284C7)
                  .withValues(alpha: isDark ? 0.2 : 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_available_rounded,
              color: Color(0xFF0284C7),
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tidak ada jadwal',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: ThemeService.textPrimary(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tidak ada perkuliahan untuk hari $dayName.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: ThemeService.textSecondary(context),
            ),
          ),
        ],
      ),
    );
  }
}
