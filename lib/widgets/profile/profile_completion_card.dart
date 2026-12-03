import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class ProfileCompletionCard extends StatelessWidget {
  final int completedTasksCount;
  final int totalTasksCount;

  const ProfileCompletionCard({
    super.key,
    required this.completedTasksCount,
    required this.totalTasksCount,
  });

  @override
  Widget build(BuildContext context) {
    final completionRate = totalTasksCount == 0
        ? 0
        : ((completedTasksCount / totalTasksCount) * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeService.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ThemeService.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tingkat Penyelesaian Praktikum',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: ThemeService.textPrimary(context),
                ),
              ),
              Text(
                '$completionRate%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0284C7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: totalTasksCount == 0
                  ? 0.0
                  : completedTasksCount / totalTasksCount,
              minHeight: 8,
              backgroundColor: ThemeService.inputBg(context),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF0284C7)),
            ),
          ),
        ],
      ),
    );
  }
}
