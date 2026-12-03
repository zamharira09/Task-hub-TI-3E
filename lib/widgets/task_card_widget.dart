import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';
import '../screens/add_task_screen.dart';
import '../services/theme_service.dart';
import '../services/task_service.dart';
import '../utils/subject_helper.dart';
import '../utils/task_filter_helper.dart';
import '../utils/app_tokens.dart';
import 'task_card_status_badge.dart';

class TaskCardWidget extends StatelessWidget {
  final Task task;
  final String userRole;
  final String? userNim;
  final VoidCallback onTapDetail;
  final VoidCallback onDelete;
  final VoidCallback onOpenReport;

  const TaskCardWidget({
    super.key,
    required this.task,
    required this.userRole,
    this.userNim,
    required this.onTapDetail,
    required this.onDelete,
    required this.onOpenReport,
  });

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final isDone = task.isCompletedForUser(currentUserId, userNim);
    final isDark = ThemeService.isDarkMode(context);
    final subjectColor = SubjectHelper.getSubjectColor(task.subject);
    final now = DateTime.now();
    final overdue = TaskFilterHelper.isOverdue(task.deadline, isDone, now);
    final urgent = TaskFilterHelper.isUrgent(task.deadline, isDone, now);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark
            ? (isDone ? const Color(0xFF141E2E) : const Color(0xFF1E293B))
            : (isDone ? const Color(0xFFF8FAFC) : Colors.white),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone
              ? (isDark ? const Color(0xFF243044) : const Color(0xFFE2E8F0))
              : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          width: 1,
        ),
        boxShadow: isDone
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.035),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            // Colored side accent bar (smoothly integrated with card's rounded corners)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                color: isDone ? const Color(0xFF10B981) : subjectColor,
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTapDetail,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Subject Badge + Status Badge + 3-Dots Menu
                      Row(
                        children: [
                          Expanded(
                            child: TaskCardStatusBadge(
                              task: task,
                              isDone: isDone,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _buildMoreMenu(context, isDark),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Checkbox on left, Title + Date + Meta on right
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Circular Checkbox
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () async {
                              AppHaptics.medium();
                              final messenger = ScaffoldMessenger.of(context);
                              final snackBgColor = isDark
                                  ? const Color(0xFF334155)
                                  : const Color(0xFF0F172A);
                              try {
                                await TaskService.toggleTaskCompletion(
                                  taskId: task.id,
                                  userId: currentUserId,
                                  userNim: userNim,
                                  isCurrentlyCompleted: isDone,
                                  isAdmin: userRole == 'Admin',
                                );
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isDone
                                          ? 'Tugas "${task.title}" ditandai belum selesai.'
                                          : 'Tugas "${task.title}" ditandai selesai.',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    backgroundColor: snackBgColor,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              } catch (e) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Gagal memperbarui status tugas: $e',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    backgroundColor: const Color(0xFFEF4444),
                                  ),
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(top: 1, right: 10),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDone
                                      ? const Color(0xFF10B981)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isDone
                                        ? const Color(0xFF10B981)
                                        : (isDark
                                              ? const Color(0xFF64748B)
                                              : const Color(0xFFCBD5E1)),
                                    width: 1.8,
                                  ),
                                  boxShadow: isDone
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF10B981)
                                                .withValues(alpha: 0.35),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: isDone
                                    ? const Center(
                                        child: Icon(
                                          Icons.check_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          // Content Column (Title, Date & Urgency, Badges)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title Text
                                Text(
                                  TaskFilterHelper.formatTitleCase(task.title),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: isDone
                                        ? FontWeight.w600
                                        : FontWeight.w700,
                                    color: isDone
                                        ? (isDark
                                              ? const Color(0xFF64748B)
                                              : const Color(0xFF94A3B8))
                                        : ThemeService.textPrimary(context),
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: isDark
                                        ? const Color(0xFF64748B)
                                        : const Color(0xFF94A3B8),
                                    letterSpacing: -0.2,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                // Date & Deadline Info (Clean inline typography)
                                Row(
                                  children: [
                                    Icon(
                                      isDone
                                          ? Icons.event_available_rounded
                                          : Icons.calendar_today_rounded,
                                      size: 12.5,
                                      color: isDone
                                          ? (isDark
                                                ? const Color(0xFF64748B)
                                                : const Color(0xFF94A3B8))
                                          : (isDark
                                                ? const Color(0xFF94A3B8)
                                                : const Color(0xFF64748B)),
                                    ),
                                    const SizedBox(width: 4.5),
                                    Text(
                                      isDone
                                          ? 'Tenggat: ${SubjectHelper.formatDate(task.deadline)}'
                                          : SubjectHelper.formatDate(
                                              task.deadline,
                                            ),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: isDone
                                            ? (isDark
                                                  ? const Color(0xFF64748B)
                                                  : const Color(0xFF94A3B8))
                                            : (isDark
                                                  ? const Color(0xFFCBD5E1)
                                                  : const Color(0xFF475569)),
                                      ),
                                    ),
                                    if (!isDone) ...[
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        child: Text(
                                          '•',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? const Color(0xFF475569)
                                                : const Color(0xFFCBD5E1),
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        overdue
                                            ? Icons.error_outline_rounded
                                            : (urgent
                                                  ? Icons.schedule_rounded
                                                  : Icons.access_time_rounded),
                                        size: 12,
                                        color: overdue
                                            ? const Color(0xFFEF4444)
                                            : (urgent
                                                  ? const Color(0xFFF59E0B)
                                                  : const Color(0xFF0EA5E9)),
                                      ),
                                      const SizedBox(width: 3.5),
                                      Flexible(
                                        child: Text(
                                          SubjectHelper.getTimeRemaining(
                                            task.deadline,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: urgent || overdue
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: overdue
                                                ? const Color(0xFFEF4444)
                                                : (urgent
                                                      ? (isDark
                                                            ? const Color(
                                                                0xFFFDE68A,
                                                              )
                                                            : const Color(
                                                                0xFFD97706,
                                                              ))
                                                      : const Color(
                                                          0xFF0EA5E9,
                                                        )),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Meta Badges: Jenis Tugas, Prioritas Tinggi, & Lampiran
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 5,
                                  children: [
                                    // Tipe Tugas: Individu / Kelompok
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF0F172A)
                                                  .withValues(alpha: 0.6)
                                            : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: isDark
                                              ? const Color(0xFF334155)
                                              : const Color(0xFFE2E8F0),
                                          width: 0.8,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            task.taskType == 'Kelompok'
                                                ? Icons.groups_rounded
                                                : Icons.person_rounded,
                                            size: 11,
                                            color: isDark
                                                ? const Color(0xFF94A3B8)
                                                : const Color(0xFF64748B),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            task.taskType,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: isDark
                                                  ? const Color(0xFFCBD5E1)
                                                  : const Color(0xFF475569),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Prioritas Tinggi
                                    if (!isDone && task.priority == 'Tinggi')
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF7F1D1D)
                                                    .withValues(alpha: 0.25)
                                              : const Color(0xFFFEF2F2),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFEF4444)
                                                .withValues(alpha: 0.35),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.flag_rounded,
                                              size: 11,
                                              color: Color(0xFFEF4444),
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Prioritas Tinggi',
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFEF4444),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    // Lampiran jika ada
                                    if (task.hasAttachments)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF0C2D48)
                                                    .withValues(alpha: 0.35)
                                              : const Color(0xFFF0F9FF),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFF0284C7)
                                                .withValues(alpha: 0.25),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.attach_file_rounded,
                                              size: 11,
                                              color: Color(0xFF0284C7),
                                            ),
                                            SizedBox(width: 3),
                                            Text(
                                              'Lampiran',
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF0284C7),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreMenu(BuildContext context, bool isDark) {
    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
            ),
          ),
          elevation: 8,
        ),
      ),
      child: PopupMenuButton<String>(
        icon: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3.5),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.04)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 0.8,
            ),
          ),
          child: Icon(
            Icons.more_horiz_rounded,
            size: 15,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        tooltip: 'Opsi Tugas',
        onSelected: (value) {
          AppHaptics.light();
          if (value == 'detail') {
            onTapDetail();
          } else if (value == 'edit') {
            AppPageTransitions.push(context, AddTaskScreen(taskToEdit: task));
          } else if (value == 'report') {
            onOpenReport();
          } else if (value == 'delete') {
            onDelete();
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem<String>(
            value: 'detail',
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: Color(0xFF0EA5E9),
                ),
                SizedBox(width: 10),
                Text(
                  'Detail Tugas',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (userRole == 'Admin') ...[
            const PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    size: 18,
                    color: Color(0xFF0284C7),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Edit Tugas',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0284C7),
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'report',
              child: Row(
                children: [
                  Icon(
                    Icons.analytics_rounded,
                    size: 18,
                    color: Color(0xFF8B5CF6),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Rekap Pengumpulan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: Color(0xFFEF4444),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Hapus Tugas',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
