import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../models/class_schedule_model.dart';
import '../data/schedule_data.dart';
import '../services/theme_service.dart';
import 'user_avatar_badge.dart';
import 'info/header_info_chip.dart';

class TopAppBarWidget extends StatelessWidget {
  final String? userName;
  final String? userRole;
  final List<Task> urgentTasks;
  final VoidCallback onOpenNotifications;
  final TextEditingController? searchController;
  final VoidCallback? onChanged;
  final VoidCallback? onTapFilter;
  final String? title;
  final String? subtitle;
  final IconData? titleIcon;
  final bool showDateChip;
  final bool showScheduleChips;

  const TopAppBarWidget({
    super.key,
    this.userName,
    this.userRole,
    required this.urgentTasks,
    required this.onOpenNotifications,
    this.searchController,
    this.onChanged,
    this.onTapFilter,
    this.title,
    this.subtitle,
    this.titleIcon,
    this.showDateChip = false,
    this.showScheduleChips = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    final now = DateTime.now();
    final todayWeekday = now.weekday;
    final isWeekend = todayWeekday > 5;
    final todaySchedules = !isWeekend
        ? ScheduleData.getSchedulesByDay(todayWeekday)
        : <ClassSchedule>[];

    const indonesianMonths = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final dayName = ScheduleData.getDayName(now.weekday);
    final monthName = (now.month >= 1 && now.month <= 12)
        ? indonesianMonths[now.month]
        : '';
    final todayFormatted = '$dayName, ${now.day} $monthName';

    final classCountText = todaySchedules.isNotEmpty
        ? '${todaySchedules.length} kelas hari ini'
        : 'Tidak ada kelas hari ini';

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
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: SafeArea(
          top: true,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: User Role Badge (Mahasiswa/Admin) / Page Title & Action icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (title != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              titleIcon ?? Icons.manage_accounts_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (subtitle != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(0xFF38BDF8),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      subtitle!,
                                      style: const TextStyle(
                                        color: Color(0xFFBAE6FD),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          else
                            Text(
                              title!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18.5,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                              ),
                            ),
                        ],
                      )
                    else
                      UserAvatarBadge(
                        userName: userName ?? '',
                        userRole: userRole ?? 'Mahasiswa',
                      ),
                    Row(
                      children: [
                        Stack(
                          children: [
                            _buildGlassIconButton(
                              icon: Icons.notifications_active_rounded,
                              onPressed: onOpenNotifications,
                              isDark: isDark,
                            ),
                            if (urgentTasks.isNotEmpty)
                              Positioned(
                                right: 3,
                                top: 3,
                                child: Container(
                                  width: 12,
                                  height: 12,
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
                if (showDateChip || showScheduleChips) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      HeaderInfoChip(
                        icon: Icons.calendar_today_rounded,
                        label: todayFormatted,
                      ),
                      if (showScheduleChips)
                        HeaderInfoChip(
                          icon: Icons.class_rounded,
                          label: classCountText,
                        ),
                    ],
                  ),
                ],
                if (searchController != null) ...[
                  const SizedBox(height: 18),
                  // Premium Search Bar
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E293B).withValues(alpha: 0.9)
                                : Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                              BoxShadow(
                                color: Colors.white.withValues(
                                  alpha: isDark ? 0.03 : 0.5,
                                ),
                                blurRadius: 0,
                                spreadRadius: 0.5,
                                offset: const Offset(0, -0.5),
                              ),
                            ],
                          ),
                          child: TextField(
                            key: const ValueKey('top_header_search_input'),
                            controller: searchController,
                            onChanged: (_) {
                              if (onChanged != null) onChanged!();
                            },
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                            decoration: InputDecoration(
                              hintText: 'Cari tugas atau mata kuliah...',
                              hintStyle: TextStyle(
                                color: isDark
                                    ? const Color(0xFF64748B)
                                    : const Color(0xFF94A3B8),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                              prefixIcon: Container(
                                padding: const EdgeInsets.all(10),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0284C7)
                                        .withValues(alpha: isDark ? 0.2 : 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.search_rounded,
                                    color: Color(0xFF0284C7),
                                    size: 18,
                                  ),
                                ),
                              ),
                              suffixIcon: searchController!.text.isNotEmpty
                                  ? IconButton(
                                      icon: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF4444)
                                              .withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.clear_rounded,
                                          size: 14,
                                          color: Color(0xFFEF4444),
                                        ),
                                      ),
                                      onPressed: () {
                                        searchController!.clear();
                                        if (onChanged != null) onChanged!();
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B).withValues(alpha: 0.9)
                              : Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0284C7)
                                  .withValues(alpha: isDark ? 0.2 : 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: Color(0xFF0284C7),
                              size: 18,
                            ),
                          ),
                          onPressed: () {
                            if (onTapFilter != null) {
                              onTapFilter!();
                            } else if (onChanged != null) {
                              onChanged!();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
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
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: Center(child: Icon(icon, size: 20, color: Colors.white)),
        ),
      ),
    );
  }
}
