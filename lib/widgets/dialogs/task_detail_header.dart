import 'package:flutter/material.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';
import '../../utils/subject_helper.dart';

class TaskDetailHeader extends StatelessWidget {
  final Task task;
  final bool isDone;
  final bool overdue;
  final bool urgent;

  const TaskDetailHeader({
    super.key,
    required this.task,
    required this.isDone,
    required this.overdue,
    required this.urgent,
  });

  @override
  Widget build(BuildContext context) {
    final subjectColor = SubjectHelper.getSubjectColor(task.subject);
    final isDark = ThemeService.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? subjectColor.withValues(alpha: 0.16)
                      : subjectColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: subjectColor.withValues(alpha: isDark ? 0.3 : 0.2),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      SubjectHelper.getSubjectIcon(task.subject),
                      size: 13.5,
                      color: subjectColor,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        task.subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.95)
                              : subjectColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.5,
                vertical: 4.5,
              ),
              decoration: BoxDecoration(
                color: isDone
                    ? (isDark
                          ? const Color(0xFF064E3B).withValues(alpha: 0.4)
                          : const Color(0xFFECFDF5))
                    : (overdue
                          ? (isDark
                                ? const Color(0xFF7F1D1D).withValues(alpha: 0.4)
                                : const Color(0xFFFEF2F2))
                          : (urgent
                                ? (isDark
                                      ? const Color(0xFF78350F)
                                            .withValues(alpha: 0.4)
                                      : const Color(0xFFFFFBEB))
                                : (isDark
                                      ? const Color(0xFF075985)
                                            .withValues(alpha: 0.25)
                                      : const Color(0xFFF0F9FF)))),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDone
                      ? const Color(0xFF10B981).withValues(alpha: 0.6)
                      : (overdue
                            ? const Color(0xFFEF4444).withValues(alpha: 0.6)
                            : (urgent
                                  ? const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.7)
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
                    size: 12,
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
                  const SizedBox(width: 4),
                  Text(
                    isDone
                        ? 'Selesai'
                        : (overdue
                              ? 'Terlewat'
                              : (urgent ? 'Mendesak' : 'Tertunda')),
                    style: TextStyle(
                      fontSize: 11,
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
        ),
        const SizedBox(height: 14),
        Text(
          task.title,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: ThemeService.textPrimary(context),
            height: 1.3,
            letterSpacing: -0.3,
            decoration: isDone ? TextDecoration.lineThrough : null,
            decorationColor: isDark
                ? const Color(0xFF64748B)
                : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}
