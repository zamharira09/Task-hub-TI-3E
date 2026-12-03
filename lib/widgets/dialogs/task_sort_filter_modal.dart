import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import '../../utils/app_tokens.dart';

class TaskSortFilterModal extends StatefulWidget {
  final String currentSort;
  final String currentFilter;
  final ValueChanged<String> onApplySort;
  final ValueChanged<String> onApplyFilter;
  final VoidCallback? onOpenCalendar;

  const TaskSortFilterModal({
    super.key,
    required this.currentSort,
    required this.currentFilter,
    required this.onApplySort,
    required this.onApplyFilter,
    this.onOpenCalendar,
  });

  static Future<void> show(
    BuildContext context, {
    required String currentSort,
    required String currentFilter,
    required ValueChanged<String> onApplySort,
    required ValueChanged<String> onApplyFilter,
    VoidCallback? onOpenCalendar,
  }) {
    AppHaptics.selection();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TaskSortFilterModal(
        currentSort: currentSort,
        currentFilter: currentFilter,
        onApplySort: onApplySort,
        onApplyFilter: onApplyFilter,
        onOpenCalendar: onOpenCalendar,
      ),
    );
  }

  @override
  State<TaskSortFilterModal> createState() => _TaskSortFilterModalState();
}

class _TaskSortFilterModalState extends State<TaskSortFilterModal> {
  late String _tempSort;
  late String _tempFilter;

  final List<Map<String, dynamic>> _sortOptions = [
    {
      'id': 'deadline_asc',
      'label': 'Deadline Terdekat',
      'icon': Icons.hourglass_top_rounded,
      'desc': 'Tugas yang harus diselesaikan lebih dulu',
    },
    {
      'id': 'deadline_desc',
      'label': 'Deadline Terjauh',
      'icon': Icons.hourglass_bottom_rounded,
      'desc': 'Tugas dengan batas waktu paling lama',
    },
    {
      'id': 'priority',
      'label': 'Prioritas Tertinggi (Mendesak)',
      'icon': Icons.flag_rounded,
      'desc': 'Urutkan dari tugas yang paling mendesak',
    },
    {
      'id': 'title_asc',
      'label': 'Nama Tugas (A - Z)',
      'icon': Icons.sort_by_alpha_rounded,
      'desc': 'Urutkan alfabetis dari A sampai Z',
    },
    {
      'id': 'title_desc',
      'label': 'Nama Tugas (Z - A)',
      'icon': Icons.sort_by_alpha_rounded,
      'desc': 'Urutkan alfabetis dari Z ke A',
    },
  ];

  final List<String> _filterOptions = [
    'Semua',
    'Tertunda',
    'Segera',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _tempSort = widget.currentSort;
    _tempFilter = widget.currentFilter;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top drag pill
              Center(
                child: Container(
                  width: 40,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF475569)
                        : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0284C7)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 20,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Filter & Urutkan Tugas',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: ThemeService.textPrimary(context),
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'Sesuaikan tampilan daftar tugas Anda',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: ThemeService.textSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: ThemeService.textSecondary(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Section 1: Urutkan Berdasarkan
              Text(
                'URUTKAN BERDASARKAN',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  children: _sortOptions.map((opt) {
                    final isSelected = _tempSort == opt['id'];
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          AppHaptics.selection();
                          setState(() => _tempSort = opt['id']);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                opt['icon'] as IconData,
                                size: 18,
                                color: isSelected
                                    ? const Color(0xFF0284C7)
                                    : (isDark
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFF64748B)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      opt['label'] as String,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: isSelected
                                            ? const Color(0xFF0284C7)
                                            : ThemeService.textPrimary(context),
                                      ),
                                    ),
                                    Text(
                                      opt['desc'] as String,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w500,
                                        color: ThemeService.textSecondary(
                                          context,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? const Color(0xFF0284C7)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? const Color(0xFF0284C7)
                                        : (isDark
                                              ? const Color(0xFF475569)
                                              : const Color(0xFFCBD5E1)),
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Center(
                                        child: Icon(
                                          Icons.check_rounded,
                                          size: 13,
                                          color: Colors.white,
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              // Section 2: Filter Status
              Text(
                'FILTER STATUS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _filterOptions.map((f) {
                    final isSel = _tempFilter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          AppHaptics.light();
                          setState(() => _tempFilter = f);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSel
                                ? const Color(0xFF0284C7)
                                : (isDark
                                      ? const Color(0xFF0F172A)
                                      : const Color(0xFFF1F5F9)),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSel
                                  ? const Color(0xFF0284C7)
                                  : (isDark
                                        ? const Color(0xFF334155)
                                        : const Color(0xFFE2E8F0)),
                            ),
                          ),
                          child: Text(
                            f,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSel
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSel
                                  ? Colors.white
                                  : ThemeService.textPrimary(context),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (widget.onOpenCalendar != null) ...[
                const SizedBox(height: 16),
                // Section 3: Mode Tampilan Kalender / Jadwal
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Navigator.pop(context);
                    widget.onOpenCalendar!();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF14532D)
                            : const Color(0xFFBBF7D0),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.calendar_month_rounded,
                            size: 18,
                            color: Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Buka Mode Kalender & Jadwal Kuliah',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: ThemeService.textPrimary(context),
                                ),
                              ),
                              Text(
                                'Lihat timeline pertemuan & jadwal mingguan TI-3E',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: ThemeService.textSecondary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 13,
                          color: Color(0xFF10B981),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              // Action Buttons Row: Reset & Terapkan
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: () {
                        AppHaptics.light();
                        setState(() {
                          _tempSort = 'deadline_asc';
                          _tempFilter = 'Semua';
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF475569)
                              : const Color(0xFFCBD5E1),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: ThemeService.textPrimary(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          AppHaptics.medium();
                          widget.onApplySort(_tempSort);
                          widget.onApplyFilter(_tempFilter);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0284C7),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Terapkan Filter & Urutan',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
