import 'package:flutter/material.dart';

import '../../data/schedule_data.dart';
import '../../models/task_model.dart';
import '../../models/class_schedule_model.dart';
import '../../services/theme_service.dart';
import '../../utils/app_tokens.dart';
import '../user_avatar_badge.dart';
import 'header_info_chip.dart';

class InfoHeader extends StatelessWidget {
  final String userName;
  final String userRole;
  final List<Task> urgentTasks;
  final VoidCallback onOpenNotifications;

  const InfoHeader({
    super.key,
    required this.userName,
    required this.userRole,
    required this.urgentTasks,
    required this.onOpenNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    final now = DateTime.now();
    final todayWeekday = now.weekday; // 1 = Senin ... 7 = Minggu
    final isWeekend = todayWeekday > 5;
    final todaySchedules = !isWeekend
        ? ScheduleData.getSchedulesByDay(todayWeekday)
        : <ClassSchedule>[];
    final todayFormatted = ScheduleData.formatIndonesianDate(now);

    final classCountText = todaySchedules.isNotEmpty
        ? '${todaySchedules.length} kelas hari ini'
        : 'Tidak ada kelas hari ini';

    String? nextClassText;
    if (!isWeekend && todaySchedules.isNotEmpty) {
      final currentMinutes = now.hour * 60 + now.minute;
      for (final s in todaySchedules) {
        if (currentMinutes < s.startMinutes) {
          nextClassText = 'Berikutnya ${s.startTime}';
          break;
        }
      }
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0A192F) : const Color(0xFF082032),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: SafeArea(
          top: true,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Baris Atas: Badge Admin/User & Tombol Notifikasi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    UserAvatarBadge(userName: userName, userRole: userRole),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            _buildGlassIconButton(
                              icon: Icons.notifications_active_rounded,
                              onPressed: onOpenNotifications,
                              isDark: isDark,
                            ),
                            if (urgentTasks.isNotEmpty)
                              Positioned(
                                right: 2,
                                top: 2,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEF4444),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Judul: "Informasi"
                const Text(
                  'Informasi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),

                const SizedBox(height: 2),

                // Subjudul: "Kelas TI-3E • Semester 5"
                Text(
                  'Kelas TI-3E • Semester 5',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),

                const SizedBox(height: 10),

                // Baris Chip Info Responsif (Wrap dengan spacing 8, runSpacing 8)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // Chip a: Tanggal hari ini
                    HeaderInfoChip(
                      icon: Icons.calendar_today_rounded,
                      label: todayFormatted,
                    ),
                    // Chip b: Jumlah kelas hari ini
                    HeaderInfoChip(
                      icon: Icons.class_rounded,
                      label: classCountText,
                    ),
                    // Chip c: Kelas berikutnya (jika ada yang belum mulai)
                    if (nextClassText != null)
                      HeaderInfoChip(
                        icon: Icons.schedule_rounded,
                        label: nextClassText,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onPressed();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }
}
