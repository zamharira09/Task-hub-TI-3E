import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class ProfileSettingsOptions extends StatelessWidget {
  final String userRole;
  final bool notificationsEnabled;
  final ValueChanged<bool> onToggleNotifications;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;

  const ProfileSettingsOptions({
    super.key,
    this.userRole = 'Mahasiswa',
    required this.notificationsEnabled,
    required this.onToggleNotifications,
    required this.onEditProfile,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = userRole == 'Admin';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pengaturan & Akun',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
            color: ThemeService.textPrimary(context),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: ThemeService.cardBg(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ThemeService.borderColor(context)),
          ),
          child: Column(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isAdmin
                        ? Icons.manage_accounts_rounded
                        : Icons.edit_note_rounded,
                    color: const Color(0xFF0284C7),
                    size: 18,
                  ),
                ),
                title: Text(
                  isAdmin ? 'Edit Profil Admin' : 'Edit Data Mahasiswa',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ThemeService.textPrimary(context),
                  ),
                ),
                subtitle: Text(
                  isAdmin ? 'Ubah nama admin' : 'Ubah nama dan NIM mahasiswa',
                  style: TextStyle(
                    fontSize: 11,
                    color: ThemeService.textSecondary(context),
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: ThemeService.textSecondary(context),
                ),
                onTap: onEditProfile,
              ),
              if (!isAdmin) ...[
                Divider(height: 1, color: ThemeService.borderColor(context)),
                SwitchListTile(
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: Color(0xFF8B5CF6),
                      size: 18,
                    ),
                  ),
                  title: Text(
                    'Pengingat Deadline TI-3E',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ThemeService.textPrimary(context),
                    ),
                  ),
                  subtitle: Text(
                    'Peringatan tenggat saat aplikasi dibuka',
                    style: TextStyle(
                      fontSize: 11,
                      color: ThemeService.textSecondary(context),
                    ),
                  ),
                  value: notificationsEnabled,
                  activeThumbColor: const Color(0xFF0284C7),
                  onChanged: onToggleNotifications,
                ),
              ],
              Divider(height: 1, color: ThemeService.borderColor(context)),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFEF4444),
                    size: 18,
                  ),
                ),
                title: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFEF4444),
                  ),
                ),
                subtitle: Text(
                  'Sign out dari sesi aplikasi',
                  style: TextStyle(
                    fontSize: 11,
                    color: ThemeService.textSecondary(context),
                  ),
                ),
                onTap: onLogout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
