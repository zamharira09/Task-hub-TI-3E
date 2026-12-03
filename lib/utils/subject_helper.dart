import 'package:flutter/material.dart';

class SubjectHelper {
  /// Mendapatkan warna khas untuk mata kuliah TI-3E
  static Color getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'pemrograman mobile':
        return const Color(0xFF0284C7); // Electric Blue
      case 'praktikum pemrograman mobile':
        return const Color(0xFF0369A1); // Deep Ocean Blue
      case 'workshop pengembangan perangkat lunak':
      case 'workshop perangkat lunak':
      case 'workshop pengembangan pl':
        return const Color(0xFF0D9488); // Modern Teal
      case 'keamanan jaringan komputer':
        return const Color(0xFFE11D48); // Rose Red
      case 'praktikum keamanan jaringan komputer':
        return const Color(0xFFF43F5E); // Vivid Crimson
      case 'pengolahan citra digital':
        return const Color(0xFF7C3AED); // Violet Purple
      case 'praktikum pengolahan citra digital':
        return const Color(0xFF8B5CF6); // Bright Indigo
      case 'rancangan analisa algoritma':
        return const Color(0xFFD97706); // Amber
      case 'sistem pengambilan keputusan & sim-sig':
      case 'sistem pengambilan keputusan dan sim-sig':
      case 'sistem pengambilan keputusan':
      case 'spk & sim-sig':
        return const Color(0xFF2563EB); // Royal Blue
      case 'statistik dan probabilitas':
      case 'statistik & probabilitas':
        return const Color(0xFF059669); // Emerald Green
      case 'bahasa indonesia':
        return const Color(0xFFDB2777); // Pink Rose
      default:
        return const Color(0xFF64748B); // Slate Grey
    }
  }

  /// Mendapatkan ikon khas untuk mata kuliah TI-3E
  static IconData getSubjectIcon(String subject) {
    switch (subject.toLowerCase()) {
      case 'pemrograman mobile':
        return Icons.smartphone_rounded;
      case 'praktikum pemrograman mobile':
        return Icons.mobile_friendly_rounded;
      case 'workshop pengembangan perangkat lunak':
      case 'workshop perangkat lunak':
      case 'workshop pengembangan pl':
        return Icons.code_rounded;
      case 'keamanan jaringan komputer':
        return Icons.security_rounded;
      case 'praktikum keamanan jaringan komputer':
        return Icons.verified_user_rounded;
      case 'pengolahan citra digital':
        return Icons.image_rounded;
      case 'praktikum pengolahan citra digital':
        return Icons.collections_rounded;
      case 'rancangan analisa algoritma':
        return Icons.alt_route_rounded;
      case 'sistem pengambilan keputusan & sim-sig':
      case 'sistem pengambilan keputusan dan sim-sig':
      case 'sistem pengambilan keputusan':
      case 'spk & sim-sig':
        return Icons.bar_chart_rounded;
      case 'statistik dan probabilitas':
      case 'statistik & probabilitas':
        return Icons.calculate_rounded;
      case 'bahasa indonesia':
        return Icons.translate_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  /// Formatting Tanggal & Jam (Akurat mengatasi pergantian akhir bulan & tahun)
  static String formatDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(dt.year, dt.month, dt.day);
    final diffDays = targetDate.difference(today).inDays;

    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');

    if (diffDays == 0) {
      return 'Hari ini, $hour:$minute';
    } else if (diffDays == 1) {
      return 'Besok, $hour:$minute';
    } else if (diffDays == -1) {
      return 'Kemarin, $hour:$minute';
    } else {
      const months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      final monthName = (dt.month >= 1 && dt.month <= 12)
          ? months[dt.month]
          : '${dt.month}';
      return '${dt.day} $monthName ${dt.year} • $hour:$minute';
    }
  }

  /// Perhitungan Sisa Waktu Deadline
  static String getTimeRemaining(DateTime dt) {
    final now = DateTime.now();
    if (dt.isBefore(now)) return 'Terlewat';
    final diff = dt.difference(now);
    if (diff.inMinutes < 1) return '< 1 mnt lagi';
    if (diff.inHours < 1) return '${diff.inMinutes} mnt lagi';
    if (diff.inHours < 24) return '${diff.inHours} jam lagi';
    return '${diff.inDays} hari lagi';
  }
}
