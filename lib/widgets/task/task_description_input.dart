import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import '../common/section_header_widget.dart';

class TaskDescriptionInput extends StatelessWidget {
  final TextEditingController controller;

  const TaskDescriptionInput({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeaderWidget(
          title: 'Instruksi / Catatan Tugas (Opsional)',
          subtitle: 'Berikan petunjuk pengerjaan, format PDF/ZIP, atau link penyerahan',
          isRequired: false,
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
            maxLines: 4,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: ThemeService.textPrimary(context),
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'Tuliskan detail petunjuk tugas, contoh:\n• Format File: PDF - NIM_Nama_Modul4.pdf\n• Link Classroom: https://classroom.google.com/...\n• Kriteria Penilaian: Ketepatan koding & laporan praktikum',
              hintStyle: TextStyle(
                color: ThemeService.textSecondary(context),
                fontSize: 12.5,
                height: 1.4,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }
}
