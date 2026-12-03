import 'package:flutter/material.dart';

import '../services/theme_service.dart';
import '../utils/app_tokens.dart';

class MetricsGridWidget extends StatelessWidget {
  final int total;
  final int pending;
  final int urgentCount;
  final int done;
  final String userRole;
  final Function(String filter)? onSelectFilter;
  final VoidCallback? onOpenReports;
  final VoidCallback? onOpenSchedule;

  const MetricsGridWidget({
    super.key,
    required this.total,
    required this.pending,
    required this.urgentCount,
    required this.done,
    this.userRole = 'Mahasiswa',
    this.onSelectFilter,
    this.onOpenReports,
    this.onOpenSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);
    final isAdmin = userRole == 'Admin';
    final regularPending = (pending - urgentCount).clamp(0, total);

    final items = [
      _GridItemData(
        key: 'Semua',
        label: 'Semua',
        icon: Icons.grid_view_rounded,
        count: total,
        color: const Color(0xFF0284C7),
        lightBg: const Color(0xFFE0F2FE),
        darkBg: const Color(0xFF0C4A6E),
        onTap: () => onSelectFilter?.call('Semua'),
      ),
      _GridItemData(
        key: 'Tertunda',
        label: 'Tertunda',
        icon: Icons.access_time_filled_rounded,
        count: regularPending,
        color: const Color(0xFF6366F1),
        lightBg: const Color(0xFFE0E7FF),
        darkBg: const Color(0xFF312E81),
        onTap: () => onSelectFilter?.call('Tertunda'),
      ),
      _GridItemData(
        key: 'Segera',
        label: 'Mendesak',
        icon: Icons.warning_rounded,
        count: urgentCount,
        color: const Color(0xFFF59E0B),
        lightBg: const Color(0xFFFEF3C7),
        darkBg: const Color(0xFF78350F),
        onTap: () => onSelectFilter?.call('Segera'),
      ),
      _GridItemData(
        key: 'Selesai',
        label: 'Selesai',
        icon: Icons.check_circle_rounded,
        count: done,
        color: const Color(0xFF10B981),
        lightBg: const Color(0xFFD1FAE5),
        darkBg: const Color(0xFF064E3B),
        onTap: () => onSelectFilter?.call('Selesai'),
      ),
      _GridItemData(
        key: isAdmin ? 'Rekap' : 'Jadwal',
        label: isAdmin ? 'Rekap' : 'Jadwal',
        icon: isAdmin ? Icons.analytics_rounded : Icons.calendar_month_rounded,
        count: 0,
        color: const Color(0xFF0EA5E9),
        lightBg: const Color(0xFFF1F5F9),
        darkBg: const Color(0xFF1E293B),
        onTap: () {
          if (isAdmin && onOpenReports != null) {
            onOpenReports!();
          } else {
            onOpenSchedule?.call();
          }
        },
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Expanded(child: _buildShortcutItem(item, context, isDark));
      }).toList(),
    );
  }

  Widget _buildShortcutItem(
    _GridItemData item,
    BuildContext context,
    bool isDark,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        AppHaptics.light();
        item.onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isDark
                      ? item.darkBg.withValues(alpha: 0.45)
                      : item.lightBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Icon(item.icon, size: 24, color: item.color),
                ),
              ),
              if (item.count > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    decoration: BoxDecoration(
                      color: item.color,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: ThemeService.cardBg(context),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${item.count}',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF334155),
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _GridItemData {
  final String key;
  final String label;
  final IconData icon;
  final int count;
  final Color color;
  final Color lightBg;
  final Color darkBg;
  final VoidCallback onTap;

  const _GridItemData({
    required this.key,
    required this.label,
    required this.icon,
    required this.count,
    required this.color,
    required this.lightBg,
    required this.darkBg,
    required this.onTap,
  });
}
