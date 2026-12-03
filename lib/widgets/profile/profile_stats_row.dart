import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import '../../utils/app_tokens.dart';
import '../common/animated_counter.dart';

class ProfileStatsRow extends StatelessWidget {
  final int completedTasksCount;
  final int pendingTasksCount;
  final int totalTasksCount;

  const ProfileStatsRow({
    super.key,
    required this.completedTasksCount,
    required this.pendingTasksCount,
    required this.totalTasksCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatCard(
          context,
          label: 'Total Tugas',
          count: totalTasksCount,
          color: const Color(0xFF0284C7),
          icon: Icons.assignment_rounded,
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          context,
          label: 'Selesai',
          count: completedTasksCount,
          color: const Color(0xFF10B981),
          icon: Icons.check_circle_rounded,
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          context,
          label: 'Belum Selesai',
          count: pendingTasksCount,
          color: const Color(0xFFEF4444),
          icon: Icons.schedule_rounded,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String label,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: ThemeService.cardBg(context),
          borderRadius: AppRadius.rLg,
          border: Border.all(color: ThemeService.borderColor(context)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x05000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            AnimatedCounter(
              count: count,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: ThemeService.textPrimary(context),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: ThemeService.textSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
