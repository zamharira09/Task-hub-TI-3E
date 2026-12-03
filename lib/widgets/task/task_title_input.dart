import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import '../common/section_header_widget.dart';

class TaskTitleInput extends StatelessWidget {
  final TextEditingController controller;

  const TaskTitleInput({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeaderWidget(
          title: 'Judul Tugas',
          subtitle:
              'Tuliskan nama modul atau tugas praktikum yang diberikan dosen',
          isRequired: true,
        ),
        const SizedBox(height: 8),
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
            controller: controller,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14.5,
              color: ThemeService.textPrimary(context),
            ),
            decoration: InputDecoration(
              hintText: 'Contoh: Laporan Modul 4 Pemrograman Mobile',
              hintStyle: TextStyle(
                color: ThemeService.textSecondary(context),
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.title_rounded,
                color: Color(0xFF0284C7),
                size: 20,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 16,
              ),
            ),
            validator: (val) => val == null || val.trim().isEmpty
                ? 'Judul tugas wajib diisi'
                : null,
          ),
        ),
      ],
    );
  }
}
