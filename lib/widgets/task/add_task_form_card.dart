import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import 'task_title_input.dart';
import 'task_subject_selector.dart';
import 'task_deadline_picker.dart';
import 'task_reminder_dropdown.dart';
import 'task_description_input.dart';
import 'task_form_buttons.dart';

class AddTaskFormCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController descController;
  final TextEditingController customSubjectController;
  final String selectedSubject;
  final List<String> subjects;
  final DateTime? selectedDeadline;
  final String selectedReminder;
  final bool isSaving;
  final VoidCallback onPickDeadline;
  final ValueChanged<String> onSelectSubject;
  final ValueChanged<String> onSelectReminder;
  final VoidCallback onSubmit;
  final bool isEditing;
  final bool sendEmailNotification;
  final ValueChanged<bool>? onToggleEmailNotification;

  const AddTaskFormCard({
    super.key,
    required this.formKey,
    required this.titleController,
    required this.descController,
    required this.customSubjectController,
    required this.selectedSubject,
    required this.subjects,
    required this.selectedDeadline,
    required this.selectedReminder,
    required this.isSaving,
    required this.onPickDeadline,
    required this.onSelectSubject,
    required this.onSelectReminder,
    required this.onSubmit,
    this.isEditing = false,
    this.sendEmailNotification = true,
    this.onToggleEmailNotification,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    final isWide = MediaQuery.of(context).size.width >= 600;

    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 20),
      decoration: BoxDecoration(
        color: ThemeService.cardBg(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ThemeService.borderColor(context),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : const Color(0x0A000000),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  color: Color(0xFF0284C7),
                  size: 26,
                ),
                const SizedBox(width: 10),
                Text(
                  isEditing
                      ? 'Edit Tugas Praktikum'
                      : 'Formulir Tugas Praktikum',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: ThemeService.textPrimary(context),
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              isEditing
                  ? 'Perubahan tugas akan langsung diperbarui di dashboard seluruh mahasiswa kelas TI-3E.'
                  : 'Tugas yang Anda buat akan langsung tampil di dashboard seluruh mahasiswa kelas TI-3E.',
              style: TextStyle(
                fontSize: 12,
                color: ThemeService.textSecondary(context),
              ),
            ),
            Divider(height: 32, color: ThemeService.borderColor(context)),

            TaskTitleInput(controller: titleController),
            const SizedBox(height: 24),

            TaskSubjectSelector(
              selectedSubject: selectedSubject,
              subjects: subjects,
              customSubjectController: customSubjectController,
              onSelectSubject: onSelectSubject,
            ),
            const SizedBox(height: 24),

            TaskDeadlinePicker(
              selectedDeadline: selectedDeadline,
              onPickDeadline: onPickDeadline,
            ),
            const SizedBox(height: 24),

            TaskReminderDropdown(
              selectedReminder: selectedReminder,
              onSelectReminder: onSelectReminder,
            ),
            const SizedBox(height: 24),

            TaskDescriptionInput(controller: descController),
            const SizedBox(height: 24),

            // Email broadcast toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF334155)
                      : const Color(0xFFBAE6FD),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.forward_to_inbox_rounded,
                      color: Color(0xFF0284C7),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing
                              ? 'Kirim Email Pembaruan ke Mahasiswa'
                              : 'Kirim Notifikasi Email ke Mahasiswa',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isEditing
                              ? 'Beri tahu mahasiswa bahwa detail atau deadline tugas diperbarui'
                              : 'Kirim pengumuman tugas ke Gmail seluruh mahasiswa TI-3E',
                          style: TextStyle(
                            fontSize: 11,
                            color: ThemeService.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: sendEmailNotification,
                    activeThumbColor: const Color(0xFF0284C7),
                    onChanged: onToggleEmailNotification,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            TaskFormButtons(
              isSaving: isSaving,
              onSubmit: onSubmit,
              submitLabel: isEditing
                  ? 'Simpan Perubahan'
                  : 'Simpan & Publikasikan',
            ),
          ],
        ),
      ),
    );
  }
}
