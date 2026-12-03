import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import '../../utils/subject_helper.dart';
import '../common/section_header_widget.dart';

class TaskDeadlinePicker extends StatelessWidget {
  final DateTime? selectedDeadline;
  final VoidCallback onPickDeadline;

  const TaskDeadlinePicker({
    super.key,
    required this.selectedDeadline,
    required this.onPickDeadline,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeaderWidget(
          title: 'Batas Pengumpulan (Deadline)',
          subtitle: 'Tentukan batas akhir penyerahan tugas mahasiswa',
          isRequired: true,
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onPickDeadline,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ThemeService.inputBg(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selectedDeadline == null
                    ? ThemeService.borderColor(context)
                    : const Color(0xFF0284C7),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0284C7).withValues(alpha: 0.2)
                        : const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.event_available_rounded,
                    color: Color(0xFF0284C7),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedDeadline == null
                            ? 'Pilih Tanggal & Jam Batas Pengumpulan'
                            : '${selectedDeadline!.day.toString().padLeft(2, '0')}/${selectedDeadline!.month.toString().padLeft(2, '0')}/${selectedDeadline!.year} • Jam ${selectedDeadline!.hour.toString().padLeft(2, '0')}:${selectedDeadline!.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: selectedDeadline == null
                              ? FontWeight.w600
                              : FontWeight.w800,
                          color: selectedDeadline == null
                              ? ThemeService.textSecondary(context)
                              : ThemeService.textPrimary(context),
                        ),
                      ),
                      if (selectedDeadline != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Sisa waktu hingga deadline: ${SubjectHelper.getTimeRemaining(selectedDeadline!)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF0284C7),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Pilih',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ThemeService.textPrimary(context),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.edit_calendar_rounded,
                        size: 14,
                        color: ThemeService.textSecondary(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
