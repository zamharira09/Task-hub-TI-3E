import 'package:flutter/material.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';

class UrgentDeadlineDialog extends StatelessWidget {
  final List<Task> urgentTasks;
  final VoidCallback onOpenNotifications;

  const UrgentDeadlineDialog({
    super.key,
    required this.urgentTasks,
    required this.onOpenNotifications,
  });

  static Future<void> show(
    BuildContext context, {
    required List<Task> urgentTasks,
    required VoidCallback onOpenNotifications,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => UrgentDeadlineDialog(
        urgentTasks: urgentTasks,
        onOpenNotifications: onOpenNotifications,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return AlertDialog(
      backgroundColor: ThemeService.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          const Icon(
            Icons.notifications_active_rounded,
            color: Color(0xFFEF4444),
            size: 28,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Peringatan Deadline!',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: ThemeService.textPrimary(context),
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ada ${urgentTasks.length} tugas TI-3E yang mendekati atau melewati deadline (≤ 24 jam) dan belum kamu kerjakan:',
            style: TextStyle(
              fontSize: 13,
              color: ThemeService.textSecondary(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF7F1D1D).withValues(alpha: 0.4)
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...urgentTasks
                    .take(2)
                    .map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              size: 16,
                              color: Color(0xFFDC2626),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${t.title} (${t.subject})',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                  color: isDark
                                      ? const Color(0xFFFCA5A5)
                                      : const Color(0xFF991B1B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                if (urgentTasks.length > 2)
                  Text(
                    '+ ${urgentTasks.length - 2} tugas mendesak lainnya',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFFB91C1C),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Nanti Saja',
            style: TextStyle(color: ThemeService.textSecondary(context)),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0284C7),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            Navigator.pop(context);
            onOpenNotifications();
          },
          child: const Text(
            'Buka Pusat Notifikasi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
