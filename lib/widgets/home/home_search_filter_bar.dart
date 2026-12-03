import 'package:flutter/material.dart';

import '../../services/theme_service.dart';
import 'home_subject_chips_row.dart';

class HomeSearchFilterBar extends StatelessWidget {
  final TextEditingController? searchController;
  final String selectedFilter;
  final String selectedSubject;
  final List<String> subjects;
  final int totalCount;
  final int pendingCount;
  final int urgentCount;
  final int doneCount;
  final ValueChanged<String> onFilterChanged;
  final ValueChanged<String> onSubjectChanged;
  final VoidCallback? onChanged;
  final bool showSearchBar;

  const HomeSearchFilterBar({
    super.key,
    this.searchController,
    required this.selectedFilter,
    required this.selectedSubject,
    required this.subjects,
    required this.totalCount,
    required this.pendingCount,
    required this.urgentCount,
    required this.doneCount,
    required this.onFilterChanged,
    required this.onSubjectChanged,
    this.onChanged,
    this.showSearchBar = false,
  });

  Widget _buildSegmentItem(
    BuildContext context,
    String label,
    int count,
    Color accentColor,
  ) {
    final active = selectedFilter == label;
    final isDark = ThemeService.isDarkMode(context);

    return Expanded(
      child: GestureDetector(
        onTap: () => onFilterChanged(label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active
                ? (isDark ? accentColor.withValues(alpha: 0.15) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.15 : 0.06,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active
                      ? (isDark ? accentColor : accentColor)
                      : ThemeService.textSecondary(context),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: active
                      ? accentColor.withValues(alpha: 0.15)
                      : ThemeService.borderColor(context)
                            .withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: active
                        ? accentColor
                        : ThemeService.textSecondary(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showSearchBar && searchController != null) ...[
          // Search Input
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFE2E8F0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.1 : 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              key: const ValueKey('home_search_input_field'),
              controller: searchController,
              onChanged: (_) {
                if (onChanged != null) onChanged!();
              },
              style: TextStyle(
                fontSize: 13.5,
                color: ThemeService.textPrimary(context),
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Cari tugas atau mata kuliah...',
                hintStyle: TextStyle(
                  color: ThemeService.textSecondary(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: ThemeService.textSecondary(context),
                  size: 20,
                ),
                suffixIcon: searchController!.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: ThemeService.textSecondary(context),
                        ),
                        onPressed: () {
                          searchController!.clear();
                          if (onChanged != null) onChanged!();
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        // Filter Segment Tabs
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF1E293B)
                : const Color(0xFFE2E8F0).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              _buildSegmentItem(
                context,
                'Semua',
                totalCount,
                const Color(0xFF0EA5E9),
              ),
              _buildSegmentItem(
                context,
                'Tertunda',
                pendingCount,
                const Color(0xFF8B5CF6),
              ),
              _buildSegmentItem(
                context,
                'Segera',
                urgentCount,
                const Color(0xFFF59E0B),
              ),
              _buildSegmentItem(
                context,
                'Selesai',
                doneCount,
                const Color(0xFF10B981),
              ),
            ],
          ),
        ),
        if (subjects.length > 1) ...[
          const SizedBox(height: 10),
          HomeSubjectChipsRow(
            subjects: subjects,
            selectedSubject: selectedSubject,
            onSubjectChanged: onSubjectChanged,
          ),
        ],
      ],
    );
  }
}
