import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import 'student_card_item.dart';

class StudentReportList extends StatelessWidget {
  final List<Map<String, String>> students;
  final int totalRegisteredCount;
  final bool isCompleted;
  final bool isSearching;
  final String searchQuery;
  final void Function(Map<String, String> mhs)? onToggleStudent;
  final void Function(Map<String, String> mhs)? onDeleteStudent;

  const StudentReportList({
    super.key,
    required this.students,
    this.totalRegisteredCount = 0,
    required this.isCompleted,
    this.isSearching = false,
    this.searchQuery = '',
    this.onToggleStudent,
    this.onDeleteStudent,
  });

  @override
  Widget build(BuildContext context) {
    if (students.isEmpty) {
      final IconData emptyIcon;
      final Color emptyColor;
      final String emptyTitle;
      final String emptyDesc;

      if (isSearching) {
        emptyIcon = Icons.search_off_rounded;
        emptyColor = const Color(0xFF64748B);
        emptyTitle = 'Mahasiswa Tidak Ditemukan';
        emptyDesc = searchQuery.isNotEmpty
            ? 'Tidak ada data yang cocok dengan "$searchQuery" di tab ini.'
            : 'Coba ubah kata kunci pencarian Anda.';
      } else if (totalRegisteredCount == 0) {
        emptyIcon = Icons.group_outlined;
        emptyColor = const Color(0xFF0284C7);
        emptyTitle = 'Belum Ada Mahasiswa Terdaftar';
        emptyDesc =
            'Mahasiswa yang mendaftar di aplikasi akan otomatis tampil di daftar kelas TI-3E.';
      } else if (isCompleted) {
        emptyIcon = Icons.check_circle_outline_rounded;
        emptyColor = const Color(0xFF10B981);
        emptyTitle = 'Belum Ada Mahasiswa';
        emptyDesc =
            'Belum ada mahasiswa TI-3E yang tercatat mengumpulkan tugas ini.';
      } else {
        emptyIcon = Icons.verified_user_rounded;
        emptyColor = const Color(0xFF0284C7);
        emptyTitle = 'Semua Mahasiswa Tuntas';
        emptyDesc =
            'Seluruh $totalRegisteredCount Mahasiswa TI-3E telah mengumpulkan tugas ini!';
      }

      return Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: ThemeService.cardBg(context),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: ThemeService.borderColor(context)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: emptyColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(emptyIcon, size: 44, color: emptyColor),
              ),
              const SizedBox(height: 16),
              Text(
                emptyTitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: ThemeService.textPrimary(context),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                emptyDesc,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: ThemeService.textSecondary(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: students.length,
      itemBuilder: (context, index) {
        final mhs = students[index];
        return StudentCardItem(
          key: ValueKey(mhs['uid'] ?? '${mhs['nim']}_${mhs['nama']}'),
          mhs: mhs,
          isCompleted: isCompleted,
          onToggle: onToggleStudent != null
              ? () => onToggleStudent!(mhs)
              : null,
          onDelete: onDeleteStudent != null
              ? () => onDeleteStudent!(mhs)
              : null,
        );
      },
    );
  }
}
