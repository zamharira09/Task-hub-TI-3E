import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/theme_service.dart';
import '../../screens/auth_screen.dart';
import '../../utils/app_tokens.dart';

class ConfirmLogoutDialog extends StatelessWidget {
  const ConfirmLogoutDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (ctx) => const ConfirmLogoutDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ThemeService.cardBg(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          const Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 26),
          const SizedBox(width: 10),
          Text(
            'Keluar Akun',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 17,
              color: ThemeService.textPrimary(context),
            ),
          ),
        ],
      ),
      content: Text(
        'Apakah Anda yakin ingin keluar dari aplikasi TaskHub TI-3E?',
        style: TextStyle(
          color: ThemeService.textSecondary(context),
          fontSize: 13,
          height: 1.4,
        ),
      ),
      actions: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: ThemeService.borderColor(context)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Batal',
            style: TextStyle(color: ThemeService.textSecondary(context)),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () async {
            AppHaptics.heavy();
            final rootNavigator = Navigator.of(context, rootNavigator: true);
            final messenger = ScaffoldMessenger.of(context);

            // Hapus email tersimpan saat logout hanya jika opsi Ingat Saya tidak aktif
            try {
              final prefs = await SharedPreferences.getInstance();
              final rememberEnabled =
                  prefs.getBool('remember_me_enabled') ?? false;
              if (!rememberEnabled) {
                await prefs.remove('remembered_email');
              }
            } catch (_) {}

            try {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.of(context).pop();
              }
              rootNavigator.pushAndRemoveUntil(
                AppPageTransitions.slideFade(const AuthScreen()),
                (route) => false,
              );
            } catch (e) {
              if (context.mounted) {
                Navigator.of(context).pop();
              }
              messenger.showSnackBar(
                SnackBar(
                  content: Text('Gagal keluar dari akun: $e'),
                  backgroundColor: const Color(0xFFEF4444),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }
          },
          child: const Text(
            'Ya, Keluar',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
