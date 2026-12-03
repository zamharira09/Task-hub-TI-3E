import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static final ValueNotifier<ThemeMode> themeModeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.light);
  static const String _themePrefKey = 'user_selected_theme_mode';

  static Future<void> initTheme() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themePrefKey, 'light');
    themeModeNotifier.value = ThemeMode.light;
  }

  // Selalu mode terang di seluruh aplikasi
  static bool isDarkMode(BuildContext context) => false;

  static Color scaffoldBg(BuildContext context) => const Color(0xFFF8FAFC);

  static Color cardBg(BuildContext context) => Colors.white;

  static Color textPrimary(BuildContext context) => const Color(0xFF0F172A);

  static Color textSecondary(BuildContext context) => const Color(0xFF64748B);

  static Color borderColor(BuildContext context) => const Color(0xFFE2E8F0);

  static Color inputBg(BuildContext context) => const Color(0xFFF8FAFC);
}
