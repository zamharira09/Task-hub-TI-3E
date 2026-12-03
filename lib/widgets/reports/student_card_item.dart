import 'package:flutter/material.dart';

import '../../models/student_model.dart';
import '../../services/theme_service.dart';
import '../../utils/app_tokens.dart';

class StudentCardItem extends StatelessWidget {
  final Map<String, String> mhs;
  final bool isCompleted;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;

  const StudentCardItem({
    super.key,
    required this.mhs,
    required this.isCompleted,
    this.onToggle,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: ThemeService.cardBg(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCompleted
              ? (isDark ? const Color(0xFF047857) : const Color(0xFFA7F3D0))
              : ThemeService.borderColor(context),
          width: 1.2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onToggle != null
              ? () {
                  AppHaptics.medium();
                  onToggle!();
                }
              : null,
          onLongPress: onDelete != null
              ? () {
                  AppHaptics.light();
                  onDelete!();
                }
              : null,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? const Color(0xFF10B981)
                        : (isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFE2E8F0)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    mhs['no']!,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                      color: isCompleted
                          ? Colors.white
                          : (isDark
                                ? const Color(0xFFF8FAFC)
                                : const Color(0xFF334155)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mhs['nama']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                          color: ThemeService.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            ClassData.hasValidNim(mhs['nim'])
                                ? Icons.badge_rounded
                                : Icons.alternate_email_rounded,
                            size: 12,
                            color: ThemeService.textSecondary(context),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              ClassData.formatStudentSubtitle(mhs),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: ThemeService.textSecondary(context),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? (isDark
                              ? const Color(0xFF064E3B)
                              : const Color(0xFFECFDF5))
                        : (isDark
                              ? const Color(0xFF450A0A)
                              : const Color(0xFFFEF2F2)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCompleted
                          ? (isDark
                                ? const Color(0xFF059669)
                                : const Color(0xFFA7F3D0))
                          : (isDark
                                ? const Color(0xFF991B1B)
                                : const Color(0xFFFECACA)),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.schedule_rounded,
                        size: 13,
                        color: isCompleted
                            ? (isDark
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF059669))
                            : (isDark
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFFDC2626)),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isCompleted ? 'Selesai' : 'Belum',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isCompleted
                              ? (isDark
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFF059669))
                              : (isDark
                                    ? const Color(0xFFFCA5A5)
                                    : const Color(0xFFDC2626)),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: 'Hapus dari daftar kelas',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          AppHaptics.light();
                          onDelete!();
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withValues(
                              alpha: isDark ? 0.16 : 0.08,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFEF4444).withValues(
                                alpha: isDark ? 0.35 : 0.22,
                              ),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 16,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
