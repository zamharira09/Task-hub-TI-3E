import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/theme_service.dart';

class EditProfileModal extends StatefulWidget {
  final String currentName;
  final String currentNim;
  final String userRole;
  final Function(String name, String nim) onSave;

  const EditProfileModal({
    super.key,
    required this.currentName,
    required this.currentNim,
    this.userRole = 'Mahasiswa',
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    required String currentName,
    required String currentNim,
    String userRole = 'Mahasiswa',
    required Function(String name, String nim) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EditProfileModal(
        currentName: currentName,
        currentNim: currentNim,
        userRole: userRole,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<EditProfileModal> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _nimCtrl;
  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.currentName);
    _nimCtrl = TextEditingController(text: widget.currentNim);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nimCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final isAdmin = widget.userRole == 'Admin';
    final newName = _nameCtrl.text.trim();
    final newNim = _nimCtrl.text.trim();

    if (newName.isEmpty) {
      setState(() => _errorText = 'Nama tidak boleh kosong.');
      return;
    }
    if (!isAdmin && !RegExp(r'^[0-9]{8,15}$').hasMatch(newNim)) {
      setState(() => _errorText = 'NIM harus berupa 8–15 digit angka.');
      return;
    }

    setState(() {
      _errorText = null;
      _isSaving = true;
    });

    final nav = Navigator.of(context);
    final scaf = ScaffoldMessenger.of(context);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final updateData = <String, dynamic>{'name': newName};
        if (!isAdmin) {
          updateData['nim'] = newNim;
        }
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set(updateData, SetOptions(merge: true));
        try {
          await user.updateDisplayName(newName);
        } catch (_) {}
      }
      widget.onSave(newName, isAdmin ? widget.currentNim : newNim);
      if (mounted) nav.pop();
      scaf.showSnackBar(
        SnackBar(
          content: Text(
            isAdmin
                ? 'Profil admin berhasil diperbarui!'
                : 'Profil berhasil diperbarui!',
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorText = 'Gagal memperbarui profil: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.userRole == 'Admin';

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        decoration: BoxDecoration(
          color: ThemeService.cardBg(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ThemeService.borderColor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  isAdmin ? 'Edit Profil Admin' : 'Edit Informasi Mahasiswa',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: ThemeService.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 16),
                if (_errorText != null) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: Text(
                      _errorText!,
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                Text(
                  isAdmin ? 'Nama Admin' : 'Nama Lengkap',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textSecondary(context),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  enabled: !_isSaving,
                  style: TextStyle(
                    color: ThemeService.textPrimary(context),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      isAdmin
                          ? Icons.admin_panel_settings_rounded
                          : Icons.person_rounded,
                      size: 18,
                      color: const Color(0xFF0284C7),
                    ),
                    filled: true,
                    fillColor: ThemeService.inputBg(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: ThemeService.borderColor(context),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: ThemeService.borderColor(context),
                      ),
                    ),
                  ),
                ),
                if (!isAdmin) ...[
                  const SizedBox(height: 12),
                  Text(
                    'NIM (Nomor Induk Mahasiswa)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ThemeService.textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nimCtrl,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      color: ThemeService.textPrimary(context),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.badge_rounded,
                        size: 18,
                        color: Color(0xFF0284C7),
                      ),
                      filled: true,
                      fillColor: ThemeService.inputBg(context),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: ThemeService.borderColor(context),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: ThemeService.borderColor(context),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isSaving ? null : _handleSave,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Simpan Perubahan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
