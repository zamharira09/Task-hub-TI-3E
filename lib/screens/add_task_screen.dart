import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/theme_service.dart';
import '../services/task_service.dart';
import '../utils/task_constants.dart';
import '../widgets/task/add_task_form_card.dart';
import '../widgets/task/task_date_picker_helper.dart';
import '../widgets/common/custom_app_bar_header.dart';
import '../services/email_notification_service.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? taskToEdit;
  const AddTaskScreen({super.key, this.taskToEdit});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _customSubjectController = TextEditingController();

  String _selectedSubject = 'Pemrograman Mobile';
  DateTime? _selectedDeadline;
  String _selectedReminder = '1_hari';
  bool _isSaving = false;
  bool _sendEmailNotification = true;

  @override
  void initState() {
    super.initState();
    if (widget.taskToEdit != null) {
      final t = widget.taskToEdit!;
      _sendEmailNotification = false;
      _titleController.text = t.title;
      _descController.text = t.description;
      _selectedDeadline = t.deadline;
      _selectedReminder = t.reminderTiming.isNotEmpty
          ? t.reminderTiming
          : '1_hari';
      final normalizedSubject =
          t.subject == 'Sistem Pengambilan Keputusan dan SIM-SIG'
          ? 'Sistem Pengambilan Keputusan & SIM-SIG'
          : t.subject;
      if (TaskConstants.defaultSubjects.contains(normalizedSubject)) {
        _selectedSubject = normalizedSubject;
      } else {
        _selectedSubject = 'Lainnya';
        _customSubjectController.text = t.subject;
      }
    }
  }

  Future<void> _pickDateTime() async {
    final result = await TaskDatePickerHelper.pickDateTime(
      context,
      _selectedDeadline,
    );
    if (result != null && mounted) {
      setState(() => _selectedDeadline = result);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: const Row(
            children: [
              Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Tentukan batas deadline tugas terlebih dahulu!'),
            ],
          ),
        ),
      );
      return;
    }

    if (_selectedDeadline!.isBefore(DateTime.now())) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B)),
              SizedBox(width: 8),
              Text(
                'Tenggat Waktu Lewat',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const Text(
            'Tenggat waktu yang Anda pilih sudah melewati waktu saat ini. Tugas akan langsung ditandai dengan status "Terlewat". Tetap simpan?',
            style: TextStyle(fontSize: 13.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Ubah Waktu'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Tetap Simpan'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    final subjectFinal = _selectedSubject == 'Lainnya'
        ? _customSubjectController.text.trim()
        : _selectedSubject;

    setState(() => _isSaving = true);

    try {
      if (widget.taskToEdit != null) {
        final finalSubject = subjectFinal.isEmpty ? 'Umum' : subjectFinal;
        await TaskService.updateTask(
          taskId: widget.taskToEdit!.id,
          title: _titleController.text.trim(),
          subject: finalSubject,
          description: _descController.text.trim(),
          deadline: _selectedDeadline!,
          reminderTiming: _selectedReminder,
        );

        EmailSendResult? emailResult;
        if (_sendEmailNotification) {
          final updatedTask = widget.taskToEdit!.copyWith(
            title: _titleController.text.trim(),
            subject: finalSubject,
            description: _descController.text.trim(),
            deadline: _selectedDeadline!,
            reminderTiming: _selectedReminder,
          );
          emailResult = await EmailNotificationService.sendNewTaskBroadcast(
            task: updatedTask,
            isUpdate: true,
          );
        }

        if (mounted) {
          final messenger = ScaffoldMessenger.of(context);
          final bool emailFailed =
              emailResult != null && !emailResult.isSuccess;
          final String statusText;
          if (emailResult == null) {
            statusText = 'Tugas berhasil diperbarui!';
          } else if (emailResult.isSuccess) {
            statusText =
                'Tugas diperbarui & email terkirim ke ${emailResult.sentCount} mahasiswa.';
          } else {
            statusText =
                'Tugas diperbarui, namun email gagal dikirim: ${emailResult.message}';
          }

          Navigator.pop(context, true);
          messenger.showSnackBar(
            SnackBar(
              backgroundColor: emailFailed
                  ? const Color(0xFFD97706)
                  : const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: emailFailed ? 5 : 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              content: Row(
                children: [
                  Icon(
                    emailFailed
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(statusText)),
                ],
              ),
            ),
          );
        }
      } else {
        final docRef = await TaskService.addTask(
          title: _titleController.text.trim(),
          subject: subjectFinal.isEmpty ? 'Umum' : subjectFinal,
          description: _descController.text.trim(),
          deadline: _selectedDeadline!,
          reminderTiming: _selectedReminder,
        );

        EmailSendResult? emailResult;
        if (_sendEmailNotification) {
          final newTask = Task(
            id: docRef.id,
            title: _titleController.text.trim(),
            subject: subjectFinal.isEmpty ? 'Umum' : subjectFinal,
            description: _descController.text.trim(),
            deadline: _selectedDeadline!,
            reminderTiming: _selectedReminder,
          );
          emailResult = await EmailNotificationService.sendNewTaskBroadcast(
            task: newTask,
          );
        }

        if (mounted) {
          final messenger = ScaffoldMessenger.of(context);
          final bool emailFailed =
              emailResult != null && !emailResult.isSuccess;
          final String statusText;
          if (emailResult == null) {
            statusText = 'Tugas baru TI-3E berhasil ditambahkan!';
          } else if (emailResult.isSuccess) {
            statusText =
                'Tugas dibuat & email terkirim ke ${emailResult.sentCount} mahasiswa.';
          } else {
            statusText =
                'Tugas tersimpan, namun email gagal dikirim: ${emailResult.message}';
          }

          Navigator.pop(context, true);
          messenger.showSnackBar(
            SnackBar(
              backgroundColor: emailFailed
                  ? const Color(0xFFD97706)
                  : const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: emailFailed ? 5 : 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              content: Row(
                children: [
                  Icon(
                    emailFailed
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(statusText)),
                ],
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFEF4444),
            content: Text('Gagal menyimpan tugas: $e'),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _customSubjectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeModeNotifier,
      builder: (context, themeMode, _) {
        final isWide = MediaQuery.of(context).size.width >= 900;
        final isEditing = widget.taskToEdit != null;

        final formCard = AddTaskFormCard(
          formKey: _formKey,
          titleController: _titleController,
          descController: _descController,
          customSubjectController: _customSubjectController,
          selectedSubject: _selectedSubject,
          subjects: TaskConstants.defaultSubjects,
          selectedDeadline: _selectedDeadline,
          selectedReminder: _selectedReminder,
          isSaving: _isSaving,
          isEditing: isEditing,
          sendEmailNotification: _sendEmailNotification,
          onToggleEmailNotification: (val) =>
              setState(() => _sendEmailNotification = val),
          onPickDeadline: _pickDateTime,
          onSelectSubject: (subj) => setState(() => _selectedSubject = subj),
          onSelectReminder: (rem) => setState(() => _selectedReminder = rem),
          onSubmit: _submit,
        );

        return Scaffold(
          backgroundColor: ThemeService.scaffoldBg(context),
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(80),
            child: CustomAppBarHeader(
              title: isEditing ? 'Edit Tugas Praktikum' : 'Tambah Tugas Baru',
              subtitle: isEditing
                  ? 'Perbarui Rincian Tugas'
                  : 'Semester Gasal • TI-3E',
              icon: isEditing
                  ? Icons.edit_note_rounded
                  : Icons.post_add_rounded,
            ),
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: isWide ? 24 : 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1150),
                  child: isWide
                      ? ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: formCard,
                        )
                      : Column(
                          children: [formCard, const SizedBox(height: 24)],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
