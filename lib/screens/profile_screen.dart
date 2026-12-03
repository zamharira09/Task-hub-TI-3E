import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_model.dart';
import '../widgets/dialogs/avatar_picker_modal.dart';
import '../widgets/dialogs/edit_profile_modal.dart';
import '../widgets/dialogs/confirm_logout_dialog.dart';
import '../widgets/profile/profile_hero_card.dart';
import '../widgets/profile/profile_stats_row.dart';
import '../widgets/profile/profile_completion_card.dart';
import '../widgets/profile/profile_settings_options.dart';
import '../widgets/common/app_shimmer.dart';
import '../utils/app_tokens.dart';

class ProfileScreen extends StatefulWidget {
  final int completedTasksCount;
  final int pendingTasksCount;
  final int totalTasksCount;
  final void Function(String name, String nim)? onProfileUpdated;

  const ProfileScreen({
    super.key,
    required this.completedTasksCount,
    required this.pendingTasksCount,
    required this.totalTasksCount,
    this.onProfileUpdated,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = '';
  String _userEmail = '';
  String _userNim = '';
  String _userRole = 'Mahasiswa';
  int _selectedAvatarIndex = 0;
  bool _notificationsEnabled = true;
  bool _isLoading = true;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';
  String get _avatarPrefKey =>
      _uid.isNotEmpty ? 'user_avatar_idx_$_uid' : 'user_avatar_idx';
  String get _notifPrefKey =>
      _uid.isNotEmpty ? 'user_notif_enabled_$_uid' : 'user_notif_enabled';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final user = FirebaseAuth.instance.currentUser;
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedAvatar =
          prefs.getInt(_avatarPrefKey) ?? prefs.getInt('user_avatar_idx') ?? 0;
      _selectedAvatarIndex = storedAvatar.clamp(
        0,
        AvatarPickerModal.presetAvatars.length - 1,
      );
      _notificationsEnabled =
          prefs.getBool(_notifPrefKey) ??
          prefs.getBool('user_notif_enabled') ??
          true;

      if (user != null) {
        _userEmail = user.email ?? 'mahasiswa@pnl.ac.id';
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists && mounted) {
          final data = doc.data() ?? const <String, dynamic>{};
          final rawRole = (data['role'] ?? 'Mahasiswa').toString().trim();
          final normalizedRole = rawRole.toLowerCase() == 'admin'
              ? 'Admin'
              : 'Mahasiswa';
          final extractedName = ClassData.extractName(data);
          setState(() {
            _userName = extractedName.isNotEmpty
                ? extractedName
                : (user.displayName ?? 'Mahasiswa TI-3E');
            _userNim = ClassData.extractNim(data);
            _userRole = normalizedRole;
            _isLoading = false;
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Gagal memuat data profil: $e');
    }

    if (mounted) {
      setState(() {
        if (_userName.isEmpty) {
          _userName = user?.displayName ?? 'Mahasiswa TI-3E';
        }
        if (_userEmail.isEmpty) {
          _userEmail = user?.email ?? 'mahasiswa@pnl.ac.id';
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _saveAvatar(int index) async {
    final safeIndex = index.clamp(
      0,
      AvatarPickerModal.presetAvatars.length - 1,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_avatarPrefKey, safeIndex);
    if (mounted) setState(() => _selectedAvatarIndex = safeIndex);
  }

  Future<void> _toggleNotification(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifPrefKey, val);
    if (mounted) setState(() => _notificationsEnabled = val);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const ProfileLoadingSkeleton();
    }

    final safeIdx = _selectedAvatarIndex.clamp(
      0,
      AvatarPickerModal.presetAvatars.length - 1,
    );
    final avatar = AvatarPickerModal.presetAvatars[safeIdx];

    return SafeArea(
      top: false,
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileHeroCard(
            userName: _userName,
            userNim: _userNim,
            userRole: _userRole,
            userEmail: _userEmail,
            avatar: avatar,
            onEditAvatar: () {
              AppHaptics.light();
              AvatarPickerModal.show(
                context,
                selectedIndex: safeIdx,
                onSelect: _saveAvatar,
              );
            },
          ),
          const SizedBox(height: 16),
          ProfileStatsRow(
            completedTasksCount: widget.completedTasksCount,
            pendingTasksCount: widget.pendingTasksCount,
            totalTasksCount: widget.totalTasksCount,
          ),
          const SizedBox(height: 16),
          ProfileCompletionCard(
            completedTasksCount: widget.completedTasksCount,
            totalTasksCount: widget.totalTasksCount,
          ),
          const SizedBox(height: 18),
          ProfileSettingsOptions(
            userRole: _userRole,
            notificationsEnabled: _notificationsEnabled,
            onToggleNotifications: (val) {
              AppHaptics.selection();
              _toggleNotification(val);
            },
            onEditProfile: () {
              AppHaptics.light();
              EditProfileModal.show(
                context,
                userRole: _userRole,
                currentName: _userName,
                currentNim: _userNim,
                onSave: (name, nim) {
                  setState(() {
                    _userName = name;
                    _userNim = nim;
                  });
                  widget.onProfileUpdated?.call(name, nim);
                },
              );
            },
            onLogout: () {
              AppHaptics.heavy();
              ConfirmLogoutDialog.show(context);
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
