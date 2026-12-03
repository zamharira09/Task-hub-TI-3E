import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import '../common/section_header_widget.dart';

class TaskReminderDropdown extends StatelessWidget {
  final String selectedReminder;
  final ValueChanged<String> onSelectReminder;

  const TaskReminderDropdown({
    super.key,
    required this.selectedReminder,
    required this.onSelectReminder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeaderWidget(
          title: 'Waktu Pengingat Notifikasi',
          subtitle: 'Aktifkan peringatan in-app menjelang batas pengumpulan',
          isRequired: false,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: ThemeService.inputBg(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: ThemeService.borderColor(context),
              width: 1.5,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedReminder,
              isExpanded: true,
              dropdownColor: ThemeService.cardBg(context),
              borderRadius: BorderRadius.circular(18),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF0284C7),
              ),
              items: [
                DropdownMenuItem(
                  value: '1_hari',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        size: 16,
                        color: Color(0xFF0284C7),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '1 Hari Sebelum Deadline',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ThemeService.textPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: '3_jam',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.timer_rounded,
                        size: 16,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '3 Jam Sebelum Deadline',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ThemeService.textPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: '1_jam',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.alarm_rounded,
                        size: 16,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '1 Jam Sebelum Deadline',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ThemeService.textPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'saat_deadline',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.event_note_rounded,
                        size: 16,
                        color: Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tepat Waktu Batas Pengumpulan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ThemeService.textPrimary(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              onChanged: (val) {
                if (val != null) onSelectReminder(val);
              },
            ),
          ),
        ),
      ],
    );
  }
}
