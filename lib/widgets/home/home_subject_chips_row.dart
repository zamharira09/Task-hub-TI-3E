import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import '../../utils/subject_helper.dart';

class HomeSubjectChipsRow extends StatelessWidget {
  final List<String> subjects;
  final String selectedSubject;
  final ValueChanged<String> onSubjectChanged;

  const HomeSubjectChipsRow({
    super.key,
    required this.subjects,
    required this.selectedSubject,
    required this.onSubjectChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (subjects.length <= 1) return const SizedBox.shrink();

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: subjects.length,
        separatorBuilder: (context, index) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final subj = subjects[index];
          final isSelected = selectedSubject == subj;
          final color = subj == 'Semua'
              ? const Color(0xFF0284C7)
              : SubjectHelper.getSubjectColor(subj);
          final label = subj == 'Semua' ? 'Semua Matkul' : subj;

          return GestureDetector(
            onTap: () => onSubjectChanged(subj),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? color : ThemeService.inputBg(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? color : ThemeService.borderColor(context),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    subj == 'Semua'
                        ? Icons.menu_book_rounded
                        : SubjectHelper.getSubjectIcon(subj),
                    size: 13,
                    color: isSelected ? Colors.white : color,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : ThemeService.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
