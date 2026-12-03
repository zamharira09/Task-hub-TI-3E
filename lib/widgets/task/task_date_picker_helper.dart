import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class TaskDatePickerHelper {
  static Future<DateTime?> pickDateTime(
    BuildContext context,
    DateTime? initialDeadline,
  ) async {
    final now = DateTime.now();
    final isDark = ThemeService.isDarkMode(context);
    final todayStart = DateTime(now.year, now.month, now.day);
    final firstDate =
        initialDeadline != null && initialDeadline.isBefore(todayStart)
        ? DateTime(
            initialDeadline.year,
            initialDeadline.month,
            initialDeadline.day,
          )
        : todayStart;
    final lastDate = DateTime(now.year + 5);
    final initialDate = initialDeadline != null
        ? (initialDeadline.isBefore(firstDate)
              ? firstDate
              : (initialDeadline.isAfter(lastDate)
                    ? lastDate
                    : initialDeadline))
        : now;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: Color(0xFF38BDF8),
                    onPrimary: Colors.white,
                    surface: Color(0xFF1E293B),
                    onSurface: Color(0xFFF8FAFC),
                  )
                : const ColorScheme.light(
                    primary: Color(0xFF0284C7),
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Color(0xFF0F172A),
                  ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null || !context.mounted) return null;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialDeadline != null
          ? TimeOfDay.fromDateTime(initialDeadline)
          : const TimeOfDay(hour: 23, minute: 59),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: Color(0xFF38BDF8),
                    onPrimary: Colors.white,
                    surface: Color(0xFF1E293B),
                    onSurface: Color(0xFFF8FAFC),
                  )
                : const ColorScheme.light(
                    primary: Color(0xFF0284C7),
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Color(0xFF0F172A),
                  ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime == null) return null;

    return DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  }
}
