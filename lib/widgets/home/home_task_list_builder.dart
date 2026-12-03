import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';
import '../../services/task_service.dart';
import '../../screens/task_report_screen.dart';
import '../../utils/app_tokens.dart';
import '../task_card_widget.dart';
import '../dialogs/confirm_delete_dialog.dart';
import '../dialogs/task_detail_modal.dart';
import 'home_empty_state.dart';

class HomeTaskListBuilder extends StatelessWidget {
  final List<Task> filteredTasks;
  final String userRole;
  final String? userNim;
  final bool hasActiveFilters;
  final VoidCallback onResetFilters;

  const HomeTaskListBuilder({
    super.key,
    required this.filteredTasks,
    required this.userRole,
    this.userNim,
    required this.hasActiveFilters,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    if (filteredTasks.isEmpty) {
      return HomeEmptyState(
        hasActiveFilters: hasActiveFilters,
        onResetFilters: onResetFilters,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: filteredTasks.map((task) {
        final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
        final isDone = task.isCompletedForUser(currentUserId, userNim);

        return Dismissible(
          key: Key('task_dismiss_${task.id}'),
          direction: userRole == 'Admin'
              ? DismissDirection.horizontal
              : DismissDirection.startToEnd,
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              if (currentUserId.isNotEmpty) {
                final messenger = ScaffoldMessenger.of(context);
                final snackBgColor = ThemeService.isDarkMode(context)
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
                      content: Text('Gagal memperbarui status tugas: $e'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: const Color(0xFFEF4444),
                    ),
                  );
                }
              }
              return false;
            } else if (direction == DismissDirection.endToStart &&
                userRole == 'Admin') {
              ConfirmDeleteDialog.show(context, task);
              return false;
            }
            return false;
          },
          background: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: isDone ? const Color(0xFF64748B) : const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(
                  isDone ? Icons.undo_rounded : Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 6),
                Text(
                  isDone ? 'Batal Selesai' : 'Tandai Selesai',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          secondaryBackground: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Hapus Tugas',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.delete_forever_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ],
            ),
          ),
          child: TaskCardWidget(
            task: task,
            userRole: userRole,
            userNim: userNim,
            onTapDetail: () {
              AppHaptics.light();
              TaskDetailModal.show(
                context,
                task: task,
                userRole: userRole,
                userNim: userNim,
                onDeleteTask: () {
                  AppHaptics.heavy();
                  ConfirmDeleteDialog.show(context, task);
                },
              );
            },
            onDelete: () {
              AppHaptics.heavy();
              ConfirmDeleteDialog.show(context, task);
            },
            onOpenReport: () =>
                AppPageTransitions.push(context, TaskReportScreen(task: task)),
          ),
        );
      }).toList(),
    );
  }
}
