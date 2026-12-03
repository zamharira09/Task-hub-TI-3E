import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/theme_service.dart';

class ForgotPasswordModal extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordModal({super.key, required this.initialEmail});

  static Future<void> show(BuildContext context, {String initialEmail = ''}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ForgotPasswordModal(initialEmail: initialEmail),
    );
  }

  @override
  State<ForgotPasswordModal> createState() => _ForgotPasswordModalState();
}

class _ForgotPasswordModalState extends State<ForgotPasswordModal> {
  late final TextEditingController _resetEmailCtrl;
  bool _isSending = false;
  String? _errorText;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    _resetEmailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _resetEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (_isSending) return;
    final email = _resetEmailCtrl.text.trim();
    if (!_emailRegex.hasMatch(email)) {
      setState(
        () => _errorText =
            'Masukkan alamat email yang valid (contoh: nama@domain.com).',
      );
      return;
    }

    setState(() {
      _errorText = null;
      _isSending = true;
    });

    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        nav.pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text('Tautan reset kata sandi telah dikirim ke $email'),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      String msg = 'Gagal mengirim email reset (${e.code}).';
      if (e.code == 'user-not-found') {
        msg = 'Email belum terdaftar di sistem.';
      } else if (e.code == 'invalid-email') {
        msg = 'Format alamat email tidak valid.';
      } else if (e.code == 'too-many-requests') {
        msg = 'Terlalu banyak percobaan. Tunggu beberapa menit lagi.';
      }
      if (mounted) {
        setState(() {
          _isSending = false;
          _errorText = msg;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSending = false;
          _errorText = 'Gagal mengirim email reset: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        decoration: BoxDecoration(
          color: ThemeService.cardBg(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ThemeService.borderColor(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Lupa Kata Sandi?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: ThemeService.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Masukkan alamat email terdaftar kamu. Kami akan mengirimkan tautan reset kata sandi.',
                  style: TextStyle(
                    fontSize: 13,
                    color: ThemeService.textSecondary(context),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                if (_errorText != null) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, left: 4),
                  child: Text(
                    'Alamat Email Mahasiswa',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: ThemeService.textPrimary(context),
                    ),
                  ),
                ),
                TextFormField(
                  controller: _resetEmailCtrl,
                  enabled: !_isSending,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(
                    color: ThemeService.textPrimary(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'nama@mahasiswa.pnl.ac.id',
                    hintStyle: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.alternate_email_rounded,
                      color: Color(0xFF64748B),
                      size: 20,
                    ),
                    filled: true,
                    fillColor: ThemeService.inputBg(context),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: ThemeService.borderColor(context),
                        width: 1.2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: ThemeService.borderColor(context),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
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
                    onPressed: _isSending ? null : _sendResetLink,
                    child: _isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Kirim Tautan Reset',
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
