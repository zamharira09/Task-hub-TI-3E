import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/task_model.dart';
import '../../screens/add_task_screen.dart';
import '../../services/theme_service.dart';
import '../../services/task_service.dart';
import '../../screens/task_report_screen.dart';
import '../../utils/app_tokens.dart';
import '../../utils/task_filter_helper.dart';
import 'confirm_delete_dialog.dart';
import 'task_detail_header.dart';
import 'task_detail_info_box.dart';

class TaskDetailModal extends StatelessWidget {
  final Task task;
  final String userRole;
  final String? userNim;
  final VoidCallback? onDeleteTask;
  final BuildContext? parentContext;

  const TaskDetailModal({
    super.key,
    required this.task,
    this.userRole = 'Mahasiswa',
    this.userNim,
    this.onDeleteTask,
    this.parentContext,
  });

  static Future<void> show(
    BuildContext context, {
    required Task task,
    String userRole = 'Mahasiswa',
    String? userNim,
    VoidCallback? onDeleteTask,
  }) {
    final callerContext = context;
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TaskDetailModal(
        task: task,
        userRole: userRole,
        userNim: userNim,
        onDeleteTask: onDeleteTask,
        parentContext: callerContext,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final isDone = task.isCompletedForUser(currentUserId, userNim);
    final overdue = TaskFilterHelper.isOverdue(task.deadline, isDone);
    final urgent = TaskFilterHelper.isUrgent(task.deadline, isDone);
    final isDark = ThemeService.isDarkMode(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        decoration: BoxDecoration(
          color: ThemeService.cardBg(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ThemeService.borderColor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                TaskDetailHeader(
                  task: task,
                  isDone: isDone,
                  overdue: overdue,
                  urgent: urgent,
                ),
                const SizedBox(height: 16),

                TaskDetailInfoBox(task: task, isDone: isDone),
                const SizedBox(height: 16),

                if (task.description.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Deskripsi / Catatan Tugas:',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: ThemeService.textPrimary(context),
                        ),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          AppHaptics.light();
                          Clipboard.setData(
                            ClipboardData(text: task.description),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Catatan / tautan tugas berhasil disalin!',
                                  ),
                                ],
                              ),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: const Color(0xFF10B981),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.copy_rounded,
                              size: 13,
                              color: Color(0xFF0284C7),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Salin Teks',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0284C7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ThemeService.inputBg(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: ThemeService.borderColor(context),
                      ),
                    ),
                    child: SelectableText(
                      task.description,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: ThemeService.textSecondary(context),
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // Primary Action: Tandai Selesai / Batal Tandai (Full Width)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDone
                          ? const Color(0xFF64748B)
                          : const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      AppHaptics.medium();
                      final nav = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      final snackBg = isDark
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
                        nav.pop();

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
                            backgroundColor: snackBg,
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
                    icon: Icon(
                      isDone ? Icons.undo_rounded : Icons.check_circle_rounded,
                      size: 18,
                    ),
                    label: Text(
                      isDone ? 'Batal Tandai Selesai' : 'Tandai Selesai Tugas',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),

                // Secondary Admin Action Toolbar (Edit, Rekap, Hapus)
                if (userRole == 'Admin') ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Edit Tugas
                      Expanded(
                        child: _buildAdminActionButton(
                          icon: Icons.edit_note_rounded,
                          label: 'Edit',
                          color: const Color(0xFF0284C7),
                          bgColor: isDark
                              ? const Color(0xFF0C4A6E).withValues(alpha: 0.35)
                              : const Color(0xFFE0F2FE),
                          onTap: () {
                            AppHaptics.light();
                            final nav = Navigator.of(context);
                            nav.pop();
                            nav.push(
                              AppPageTransitions.slideFade(
                                AddTaskScreen(taskToEdit: task),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Rekap Pengumpulan
                      Expanded(
                        child: _buildAdminActionButton(
                          icon: Icons.analytics_rounded,
                          label: 'Rekap',
                          color: const Color(0xFF8B5CF6),
                          bgColor: isDark
                              ? const Color(0xFF3B1F6E).withValues(alpha: 0.35)
                              : const Color(0xFFEDE9FE),
                          onTap: () {
                            AppHaptics.light();
                            final nav = Navigator.of(context);
                            nav.pop();
                            nav.push(
                              AppPageTransitions.slideFade(
                                TaskReportScreen(task: task),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Hapus Tugas
                      Expanded(
                        child: _buildAdminActionButton(
                          icon: Icons.delete_outline_rounded,
                          label: 'Hapus',
                          color: const Color(0xFFEF4444),
                          bgColor: isDark
                              ? const Color(0xFF7F1D1D).withValues(alpha: 0.25)
                              : const Color(0xFFFEF2F2),
                          onTap: () {
                            AppHaptics.heavy();
                            final nav = Navigator.of(context);
                            final targetCtx =
                                (parentContext != null &&
                                    parentContext!.mounted)
                                ? parentContext
                                : null;
                            nav.pop();
                            if (onDeleteTask != null) {
                              onDeleteTask!();
                            } else if (targetCtx != null) {
                              ConfirmDeleteDialog.show(targetCtx, task);
                            } else {
                              nav.push(
                                DialogRoute(
                                  context: nav.context,
                                  builder: (_) =>
                                      ConfirmDeleteDialog(task: task),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAdminActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
