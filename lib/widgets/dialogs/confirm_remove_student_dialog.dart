import 'package:flutter/material.dart';

import '../../models/student_model.dart';
import '../../services/theme_service.dart';
import '../../utils/app_tokens.dart';

/// Dialog konfirmasi khusus Admin untuk menghapus akun mahasiswa dari daftar kelas (Firestore `users`).
class ConfirmRemoveStudentDialog extends StatefulWidget {
  final Map<String, String> student;
  final Future<void> Function() onConfirm;

  const ConfirmRemoveStudentDialog({
    super.key,
    required this.student,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required Map<String, String> student,
    required Future<void> Function() onConfirm,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) =>
          ConfirmRemoveStudentDialog(student: student, onConfirm: onConfirm),
    );
  }

  @override
  State<ConfirmRemoveStudentDialog> createState() =>
      _ConfirmRemoveStudentDialogState();
}

class _ConfirmRemoveStudentDialogState
    extends State<ConfirmRemoveStudentDialog> {
  bool _isDeleting = false;

  Future<void> _handleConfirm() async {
    if (_isDeleting) return;
    AppHaptics.heavy();
    setState(() => _isDeleting = true);
    try {
      await widget.onConfirm();
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = (widget.student['nama'] ?? 'Mahasiswa TI-3E').trim();
    final subtitle = ClassData.formatStudentSubtitle(widget.student);

    return AlertDialog(
      backgroundColor: ThemeService.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_remove_rounded,
              color: Color(0xFFEF4444),
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Hapus Mahasiswa',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
                color: ThemeService.textPrimary(context),
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hapus "$name" ($subtitle) dari daftar mahasiswa TI-3E?',
            style: TextStyle(
              color: ThemeService.textPrimary(context),
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Data profilnya di Firestore users dan riwayat centang pada seluruh tugas akan ikut dibersihkan.',
            style: TextStyle(
              color: ThemeService.textSecondary(context),
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
      actions: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: ThemeService.borderColor(context)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _isDeleting ? null : () => Navigator.of(context).pop(),
          child: Text(
            'Batal',
            style: TextStyle(
              color: ThemeService.textSecondary(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _isDeleting ? null : _handleConfirm,
          icon: _isDeleting
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.delete_outline_rounded, size: 17),
          label: Text(
            _isDeleting ? 'Menghapus...' : 'Hapus',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
