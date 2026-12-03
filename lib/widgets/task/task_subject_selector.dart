import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import '../../utils/subject_helper.dart';
import '../common/section_header_widget.dart';

class TaskSubjectSelector extends StatelessWidget {
  final String selectedSubject;
  final List<String> subjects;
  final TextEditingController customSubjectController;
  final ValueChanged<String> onSelectSubject;

  const TaskSubjectSelector({
    super.key,
    required this.selectedSubject,
    required this.subjects,
    required this.customSubjectController,
    required this.onSelectSubject,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeaderWidget(
          title: 'Mata Kuliah TI-3E',
          subtitle: 'Pilih mata kuliah sesuai jadwal PBM semester ini',
          isRequired: true,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: subjects.map((sub) {
            final isSelected = selectedSubject == sub;
            final col = SubjectHelper.getSubjectColor(sub);
            final icon = SubjectHelper.getSubjectIcon(sub);

            return ChoiceChip(
              avatar: Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : col,
              ),
              label: Text(sub),
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : ThemeService.textPrimary(context),
              ),
              selected: isSelected,
              selectedColor: col,
              backgroundColor: ThemeService.inputBg(context),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isSelected ? col : ThemeService.borderColor(context),
                  width: 1.5,
                ),
              ),
              onSelected: (val) {
                if (val) onSelectSubject(sub);
              },
            );
          }).toList(),
        ),
        if (selectedSubject == 'Lainnya') ...[
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: ThemeService.inputBg(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: ThemeService.borderColor(context),
                width: 1.5,
              ),
            ),
            child: TextFormField(
              controller: customSubjectController,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: ThemeService.textPrimary(context),
              ),
              decoration: InputDecoration(
                hintText: 'Ketikkan nama mata kuliah khusus...',
                hintStyle: TextStyle(
                  color: ThemeService.textSecondary(context),
                  fontSize: 13,
                ),
                prefixIcon: const Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xFF38BDF8),
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Tuliskan nama mata kuliah'
                  : null,
            ),
          ),
        ],
      ],
    );
  }
}
