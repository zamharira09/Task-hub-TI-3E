import 'package:flutter/material.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';
import 'notification_task_item.dart';
import 'task_detail_modal.dart';

class NotificationCenterModal extends StatelessWidget {
  final List<Task> urgentTasks;
  final String userRole;
  final String? userNim;
  final void Function(Task task)? onSelectTask;
  final BuildContext? parentContext;

  const NotificationCenterModal({
    super.key,
    required this.urgentTasks,
    this.userRole = 'Mahasiswa',
    this.userNim,
    this.onSelectTask,
    this.parentContext,
  });

  static Future<void> show(
    BuildContext context,
    List<Task> urgentTasks, {
    String userRole = 'Mahasiswa',
    String? userNim,
    void Function(Task task)? onSelectTask,
  }) {
    final callerContext = context;
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NotificationCenterModal(
        urgentTasks: urgentTasks,
        userRole: userRole,
        userNim: userNim,
        onSelectTask: onSelectTask,
        parentContext: callerContext,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      decoration: BoxDecoration(
        color: ThemeService.cardBg(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF78350F)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    color: isDark
                        ? const Color(0xFFFDE68A)
                        : const Color(0xFFD97706),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pusat Pengingat Deadline TI-3E',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: ThemeService.textPrimary(context),
                        ),
                      ),
                      Text(
                        '${urgentTasks.length} tugas mendesak (≤ 24 jam atau terlewat)',
                        style: TextStyle(
                          fontSize: 12,
                          color: ThemeService.textSecondary(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (urgentTasks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Tidak ada tugas yang mendekati deadline.',
                    style: TextStyle(
                      fontSize: 13,
                      color: ThemeService.textSecondary(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.45,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: urgentTasks.length,
                  itemBuilder: (ctx, index) {
                    final task = urgentTasks[index];
                    return NotificationTaskItem(
                      task: task,
                      userNim: userNim,
                      onTap: () {
                        final targetCtx =
                            (parentContext != null && parentContext!.mounted)
                            ? parentContext
                            : null;
                        Navigator.pop(ctx);
                        if (onSelectTask != null) {
                          onSelectTask!(task);
                        } else if (targetCtx != null) {
                          TaskDetailModal.show(
                            targetCtx,
                            task: task,
                            userRole: userRole,
                            userNim: userNim,
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ThemeService.inputBg(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ThemeService.borderColor(context)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFF0284C7),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pastikan Anda mengaktifkan pengingat di tab Profil untuk menerima peringatan dini.',
                      style: TextStyle(
                        fontSize: 11,
                        color: ThemeService.textSecondary(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
