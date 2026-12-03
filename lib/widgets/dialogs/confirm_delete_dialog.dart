import 'package:flutter/material.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';
import '../../services/task_service.dart';

class ConfirmDeleteDialog extends StatelessWidget {
  final Task task;

  const ConfirmDeleteDialog({super.key, required this.task});

  static Future<void> show(BuildContext context, Task task) {
    return showDialog(
      context: context,
      builder: (ctx) => ConfirmDeleteDialog(task: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDeleting = false;

    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          backgroundColor: ThemeService.cardBg(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFEF4444),
                size: 28,
              ),
              const SizedBox(width: 10),
              Text(
                'Hapus Tugas',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: ThemeService.textPrimary(context),
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus tugas "${task.title}"?\nTindakan ini tidak dapat dibatalkan.',
            style: TextStyle(
              color: ThemeService.textSecondary(context),
              height: 1.4,
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          actions: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: ThemeService.borderColor(context)),
              ),
              onPressed: isDeleting ? null : () => Navigator.pop(context),
              child: Text(
                'Batal',
                style: TextStyle(
                  color: ThemeService.textSecondary(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: isDeleting
                  ? null
                  : () async {
                      setDialogState(() => isDeleting = true);
                      final nav = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      final snackBg = ThemeService.isDarkMode(context)
                          ? const Color(0xFF334155)
                          : const Color(0xFF0F172A);
                      try {
                        await TaskService.deleteTask(task.id);
                        nav.pop();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Tugas "${task.title}" berhasil dihapus.',
                            ),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: snackBg,
                          ),
                        );
                      } catch (e) {
                        if (context.mounted) {
                          setDialogState(() => isDeleting = false);
                        }
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('Gagal menghapus tugas: $e'),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: const Color(0xFFEF4444),
                          ),
                        );
                      }
                    },
              icon: isDeleting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.delete_forever_rounded, size: 18),
              label: Text(
                isDeleting ? 'Menghapus...' : 'Hapus Permanen',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}
