import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';
import '../../services/task_service.dart';
import '../../utils/subject_helper.dart';

class NotificationTaskItem extends StatelessWidget {
  final Task task;
  final String? userNim;
  final VoidCallback? onTap;

  const NotificationTaskItem({
    super.key,
    required this.task,
    this.userNim,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subjColor = SubjectHelper.getSubjectColor(task.subject);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: ThemeService.inputBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ThemeService.borderColor(context)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: ThemeService.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            SubjectHelper.getSubjectIcon(task.subject),
                            size: 13,
                            color: subjColor,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              task.subject,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: subjColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '• ${SubjectHelper.getTimeRemaining(task.deadline)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFFEF4444),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  tooltip: 'Tandai Selesai',
                  onPressed: () async {
                    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
                    final messenger = ScaffoldMessenger.of(context);
                    final nav = Navigator.of(context);
                    try {
                      await TaskService.toggleTaskCompletion(
                        taskId: task.id,
                        userId: uid,
                        userNim: userNim,
                        isCurrentlyCompleted: false,
                      );
                      nav.pop();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            'Tugas "${task.title}" ditandai selesai.',
                          ),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: const Color(0xFF10B981),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Gagal memperbarui status tugas: $e'),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: const Color(0xFFEF4444),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: ThemeService.textSecondary(context)
                      .withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
