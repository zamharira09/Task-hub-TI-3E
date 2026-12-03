import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class HomeEmptyState extends StatelessWidget {
  final bool hasActiveFilters;
  final VoidCallback onResetFilters;

  const HomeEmptyState({
    super.key,
    required this.hasActiveFilters,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
      decoration: BoxDecoration(
        color: ThemeService.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
            ),
            child: Icon(
              Icons.assignment_outlined,
              size: 34,
              color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hasActiveFilters
                ? 'Tidak ada tugas yang ditemukan'
                : 'Tidak ada tugas aktif saat ini',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: ThemeService.textPrimary(context),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasActiveFilters
                ? 'Coba sesuaikan kata kunci pencarian atau reset filter.'
                : 'Semua tugas telah diselesaikan atau periksa tab Selesai.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: ThemeService.textSecondary(context),
              height: 1.4,
            ),
          ),
          if (hasActiveFilters) ...[
            const SizedBox(height: 18),
            Material(
              color: const Color(0xFF0284C7),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onResetFilters,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Reset Filter',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
