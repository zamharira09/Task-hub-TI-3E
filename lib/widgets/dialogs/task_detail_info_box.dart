import 'package:flutter/material.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';
import '../../utils/subject_helper.dart';

class TaskDetailInfoBox extends StatelessWidget {
  final Task task;
  final bool isDone;

  const TaskDetailInfoBox({super.key, required this.task, this.isDone = false});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ThemeService.inputBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 0.8,
        ),
      ),
      child: Column(
        children: [
          // Row 1: Batas Pengumpulan (Deadline)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.event_rounded,
                  size: 18,
                  color: Color(0xFF0284C7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Batas Pengumpulan',
                      style: TextStyle(
                        fontSize: 11,
                        color: ThemeService.textSecondary(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            SubjectHelper.formatDate(task.deadline),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: ThemeService.textPrimary(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${SubjectHelper.getTimeRemaining(task.deadline)})',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: task.deadline.isBefore(DateTime.now())
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF0284C7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(
            height: 18,
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            thickness: 0.8,
          ),
          // Row 2: Jenis & Prioritas Tugas
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (!isDone && task.priority == 'Tinggi')
                      ? const Color(0xFFEF4444).withValues(alpha: 0.1)
                      : const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  task.taskType == 'Kelompok'
                      ? Icons.groups_rounded
                      : Icons.person_rounded,
                  size: 18,
                  color: (!isDone && task.priority == 'Tinggi')
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kategori & Prioritas',
                    style: TextStyle(
                      fontSize: 11,
                      color: ThemeService.textSecondary(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isDone
                        ? 'Tugas ${task.taskType} • Selesai'
                        : 'Tugas ${task.taskType} • Prioritas ${task.priority}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: ThemeService.textPrimary(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Divider(
            height: 18,
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            thickness: 0.8,
          ),
          // Row 3: Notifikasi Pengingat
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  size: 18,
                  color: Color(0xFF8B5CF6),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifikasi Pengingat',
                    style: TextStyle(
                      fontSize: 11,
                      color: ThemeService.textSecondary(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    task.reminderTiming == 'saat_deadline'
                        ? 'Tepat saat batas deadline'
                        : '${task.reminderTiming.replaceAll('_', ' ')} sebelum deadline',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: ThemeService.textPrimary(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
