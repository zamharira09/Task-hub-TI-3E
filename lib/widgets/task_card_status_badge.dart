import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/theme_service.dart';
import '../utils/subject_helper.dart';
import '../utils/task_filter_helper.dart';

class TaskCardStatusBadge extends StatelessWidget {
  final Task task;
  final bool isDone;

  const TaskCardStatusBadge({
    super.key,
    required this.task,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    final subjectColor = SubjectHelper.getSubjectColor(task.subject);
    final now = DateTime.now();
    final overdue = TaskFilterHelper.isOverdue(task.deadline, isDone, now);
    final urgent = TaskFilterHelper.isUrgent(task.deadline, isDone, now);
    final isDark = ThemeService.isDarkMode(context);

    return Row(
      children: [
        // Subject Badge - takes available room
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
            decoration: BoxDecoration(
              color: isDone
                  ? (isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : const Color(0xFFF1F5F9))
                  : subjectColor.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isDone
                    ? (isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0))
                    : subjectColor.withValues(alpha: isDark ? 0.25 : 0.2),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  SubjectHelper.getSubjectIcon(task.subject),
                  size: 12.5,
                  color: isDone
                      ? (isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B))
                      : subjectColor,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    task.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isDone
                          ? (isDark
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF64748B))
                          : (isDark
                                ? Colors.white.withValues(alpha: 0.9)
                                : subjectColor),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        // Status Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3.5),
          decoration: BoxDecoration(
            color: isDone
                ? (isDark
                      ? const Color(0xFF064E3B).withValues(alpha: 0.35)
                      : const Color(0xFFECFDF5))
                : (overdue
                      ? (isDark
                            ? const Color(0xFF7F1D1D).withValues(alpha: 0.35)
                            : const Color(0xFFFEF2F2))
                      : (urgent
                            ? (isDark
                                  ? const Color(0xFF78350F)
                                        .withValues(alpha: 0.35)
                                  : const Color(0xFFFFFBEB))
                            : (isDark
                                  ? const Color(0xFF075985)
                                        .withValues(alpha: 0.25)
                                  : const Color(0xFFF0F9FF)))),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isDone
                  ? const Color(0xFF10B981).withValues(alpha: 0.5)
                  : (overdue
                        ? const Color(0xFFEF4444).withValues(alpha: 0.5)
                        : (urgent
                              ? const Color(0xFFF59E0B).withValues(alpha: 0.6)
                              : (isDark
                                    ? const Color(0xFF0284C7)
                                          .withValues(alpha: 0.4)
                                    : const Color(0xFFBAE6FD)))),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : (overdue
                          ? Icons.error_outline_rounded
                          : (urgent
                                ? Icons.schedule_rounded
                                : Icons.hourglass_top_rounded)),
                size: 11,
                color: isDone
                    ? (isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF059669))
                    : (overdue
                          ? (isDark
                                ? const Color(0xFFFCA5A5)
                                : const Color(0xFFDC2626))
                          : (urgent
                                ? (isDark
                                      ? const Color(0xFFFDE68A)
                                      : const Color(0xFFD97706))
                                : const Color(0xFF0284C7))),
              ),
              const SizedBox(width: 3.5),
              Text(
                isDone
                    ? 'Selesai'
                    : (overdue
                          ? 'Terlewat'
                          : (urgent ? 'Mendesak' : 'Tertunda')),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: isDone
                      ? (isDark
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFF059669))
                      : (overdue
                            ? (isDark
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFFDC2626))
                            : (urgent
                                  ? (isDark
                                        ? const Color(0xFFFDE68A)
                                        : const Color(0xFFD97706))
                                  : const Color(0xFF0284C7))),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
