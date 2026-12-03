import 'package:flutter/material.dart';

import '../../models/class_schedule_model.dart';
import '../../services/theme_service.dart';

enum ScheduleTimeStatus { none, ongoing, next, past }

class ScheduleCard extends StatelessWidget {
  final ClassSchedule schedule;
  final ScheduleTimeStatus timeStatus;

  const ScheduleCard({
    super.key,
    required this.schedule,
    this.timeStatus = ScheduleTimeStatus.none,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);
    final isOngoing = timeStatus == ScheduleTimeStatus.ongoing;
    final isNext = timeStatus == ScheduleTimeStatus.next;
    final isPast = timeStatus == ScheduleTimeStatus.past;

    final accentColor = schedule.isPractical
        ? const Color(0xFF8B5CF6) // Purple for practical
        : const Color(0xFF0284C7); // Blue for theory

    Widget card = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOngoing
              ? const Color(0xFF0284C7)
              : (isNext
                    ? const Color(0xFF38BDF8).withValues(alpha: 0.6)
                    : (isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0))),
          width: isOngoing ? 1.8 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isOngoing
                ? const Color(0xFF0284C7).withValues(alpha: isDark ? 0.3 : 0.15)
                : Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: isOngoing ? 12 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Kolom Kiri: Jam Mulai & Jam Selesai
          SizedBox(
            width: 52,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  schedule.startTime,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: isOngoing
                        ? const Color(0xFF0284C7)
                        : ThemeService.textPrimary(context),
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  '-',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isOngoing
                        ? const Color(0xFF0284C7).withValues(alpha: 0.7)
                        : (isDark
                              ? const Color(0xFF64748B)
                              : const Color(0xFF94A3B8)),
                    height: 0.9,
                  ),
                ),
                Text(
                  schedule.endTime,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: isOngoing
                        ? const Color(0xFF0284C7)
                        : (isDark
                              ? const Color(0xFFE2E8F0)
                              : const Color(0xFF334155)),
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Garis Vertikal Aksen (Biru = Teori, Ungu = Praktikum)
          Container(
            width: 3.5,
            height: 48,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          const SizedBox(width: 12),

          // Kolom Kanan: Nama Matkul, Dosen, Ruangan, Badge
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Status Badge (Sedang Berlangsung / Berikutnya) & Label Praktikum
                if (isOngoing || isNext || schedule.isPractical) ...[
                  Row(
                    children: [
                      if (isOngoing)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0284C7)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_circle_fill_rounded,
                                size: 10,
                                color: Color(0xFF0284C7),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Sedang Berlangsung',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0284C7),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (isNext)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 10,
                                color: Color(0xFFD97706),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Berikutnya',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFD97706),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (schedule.isPractical)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8B5CF6)
                                .withValues(alpha: isDark ? 0.25 : 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Praktikum',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF8B5CF6),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],

                // Nama Mata Kuliah
                Text(
                  schedule.course,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: ThemeService.textPrimary(context),
                    letterSpacing: -0.2,
                  ),
                ),

                const SizedBox(height: 3),

                // Nama Dosen
                Text(
                  schedule.lecturer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: ThemeService.textSecondary(context),
                  ),
                ),

                const SizedBox(height: 6),

                // Chip Ruangan
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.meeting_room_rounded,
                        size: 11,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        schedule.room,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isPast) {
      return Opacity(opacity: 0.55, child: card);
    }

    return card;
  }
}
