import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/schedule_data.dart';
import '../../models/class_schedule_model.dart';
import '../../services/theme_service.dart';
import 'day_chip_selector.dart';
import 'empty_schedule_state.dart';
import 'schedule_card.dart';

class ScheduleSection extends StatefulWidget {
  const ScheduleSection({super.key});

  @override
  State<ScheduleSection> createState() => _ScheduleSectionState();
}

class _ScheduleSectionState extends State<ScheduleSection> {
  late int _selectedDay;
  late int _todayWeekday;
  late bool _isWeekend;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _todayWeekday = now.weekday; // 1 = Senin ... 7 = Minggu
    _isWeekend = _todayWeekday > 5;

    // Default: hari ini jika Senin-Jumat, atau Senin jika akhir pekan
    _selectedDay = !_isWeekend ? _todayWeekday : 1;

    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      final current = DateTime.now();
      setState(() {
        _todayWeekday = current.weekday;
        _isWeekend = _todayWeekday > 5;
      });
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);
    final now = DateTime.now();
    final schedules = ScheduleData.getSchedulesByDay(_selectedDay);
    final isViewingToday = !_isWeekend && (_selectedDay == _todayWeekday);

    // Hitung status real-time jika hari yang dipilih adalah hari ini
    final currentMinutes = now.hour * 60 + now.minute;
    ClassSchedule? nextSchedule;

    if (isViewingToday) {
      for (final s in schedules) {
        if (currentMinutes < s.startMinutes) {
          nextSchedule = s;
          break;
        }
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ThemeService.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ThemeService.borderColor(context)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section: Ikon + Judul "Jadwal Kuliah"
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: Color(0xFF0284C7),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Jadwal Kuliah',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: ThemeService.textPrimary(context),
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Selector 5 Hari (Sen, Sel, Rab, Kam, Jum)
          DayChipSelector(
            selectedDay: _selectedDay,
            todayWeekday: _todayWeekday,
            onSelectDay: (day) {
              setState(() => _selectedDay = day);
            },
          ),

          // Pesan informatif jika hari ini akhir pekan
          if (_isWeekend && _selectedDay == 1) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: Color(0xFF0284C7),
                ),
                const SizedBox(width: 6),
                Text(
                  'Libur. Menampilkan jadwal Senin.',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.textSecondary(context),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 14),

          // List Jadwal Kuliah dengan AnimatedSwitcher (Fade Ringan)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeIn,
            switchOutCurve: Curves.easeOut,
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: KeyedSubtree(
              key: ValueKey<int>(_selectedDay),
              child: schedules.isEmpty
                  ? EmptyScheduleState(
                      dayName: ScheduleData.getDayName(_selectedDay),
                    )
                  : Column(
                      children: schedules.map((schedule) {
                        ScheduleTimeStatus status = ScheduleTimeStatus.none;

                        if (isViewingToday) {
                          if (currentMinutes >= schedule.startMinutes &&
                              currentMinutes <= schedule.endMinutes) {
                            status = ScheduleTimeStatus.ongoing;
                          } else if (schedule == nextSchedule) {
                            status = ScheduleTimeStatus.next;
                          } else if (currentMinutes > schedule.endMinutes) {
                            status = ScheduleTimeStatus.past;
                          }
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ScheduleCard(
                            schedule: schedule,
                            timeStatus: status,
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),

          // Ringkasan Jadwal di Bawah List
          if (schedules.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A).withValues(alpha: 0.6)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 13,
                    color: Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${schedules.map((s) => s.course).toSet().length} mata kuliah • ${schedules.first.startTime} - ${schedules.last.endTime}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: ThemeService.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
