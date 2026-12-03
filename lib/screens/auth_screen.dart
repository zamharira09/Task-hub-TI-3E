import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/auth/auth_welcome_section.dart';
import '../widgets/auth/auth_form_section.dart';
import '../widgets/common/upward_arc_clipper.dart';
import '../widgets/dialogs/forgot_password_modal.dart';
import 'home_screen.dart';
import '../utils/app_tokens.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  bool _showForm = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Smooth hero transition controller
  late final AnimationController _heroTransitionController;
  late final Animation<double> _heroHeightAnimation;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
    _heroTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _heroHeightAnimation = Tween<double>(begin: 0.58, end: 0.32).animate(
      CurvedAnimation(
        parent: _heroTransitionController,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/class_photo.jpg'), context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _heroTransitionController.dispose();
    super.dispose();
  }

  Future<void> _loadRememberedEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rememberEnabled = prefs.getBool('remember_me_enabled') ?? false;
      final savedEmail = prefs.getString('remembered_email');
      if (rememberEnabled &&
          savedEmail != null &&
          savedEmail.isNotEmpty &&
          mounted) {
        setState(() {
          _emailController.text = savedEmail;
          _rememberMe = true;
        });
      } else if (mounted) {
        setState(() {
          _emailController.clear();
          _rememberMe = false;
        });
      }
    } catch (_) {}
  }

  void _toggleForm(bool show) {
    setState(() => _showForm = show);
    if (show) {
      _heroTransitionController.forward();
    } else {
      _heroTransitionController.reverse();
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        // Simpan / hapus email sesuai preferensi Ingat Saya
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('remember_me_enabled', _rememberMe);
          if (_rememberMe) {
            await prefs.setString(
              'remembered_email',
              _emailController.text.trim(),
            );
          } else {
            await prefs.remove('remembered_email');
          }
        } catch (_) {}
      } else {
        final name = _nameController.text.trim();
        final nim = _nimController.text.trim();
        final email = _emailController.text.trim();

        UserCredential creds = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: email,
              password: _passwordController.text.trim(),
            );

        try {
          await creds.user?.updateDisplayName(name);
          await FirebaseFirestore.instance
              .collection('users')
              .doc(creds.user!.uid)
              .set({
                'name': name,
                'nim': nim,
                'email': email,
                'role': 'Mahasiswa',
                'createdAt': FieldValue.serverTimestamp(),
              });
        } catch (e) {
          try {
            await creds.user?.delete();
          } catch (_) {}
          rethrow;
        }
      }

      if (mounted) {
        AppPageTransitions.pushReplacement(context, const HomeScreen());
      }
    } on FirebaseAuthException catch (e) {
      String msg = 'Terjadi kesalahan autentikasi (${e.code}).';
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          msg = 'Email atau kata sandi tidak valid.';
          break;
        case 'email-already-in-use':
          msg = 'Email sudah terdaftar. Silakan login.';
          break;
        case 'weak-password':
          msg = 'Kata sandi minimal 6 karakter.';
          break;
        case 'invalid-email':
          msg = 'Format alamat email tidak valid.';
          break;
        case 'user-disabled':
          msg = 'Akun ini telah dinonaktifkan oleh administrator.';
          break;
        case 'too-many-requests':
          msg = 'Terlalu banyak percobaan login. Tunggu beberapa menit lalu coba lagi.';
          break;
        case 'network-request-failed':
          msg = 'Koneksi internet bermasalah. Periksa jaringan Anda.';
          break;
        case 'operation-not-allowed':
          msg = 'Metode login email belum diaktifkan di Firebase Auth.';
          break;
      }
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  Widget _buildTopHero(BuildContext context) {
    return AnimatedBuilder(
      animation: _heroTransitionController,
      builder: (context, _) {
        final progress = _heroTransitionController.value;
        // Fade out foto dengan peluruhan lembut
        final photoOpacity = (1.0 - progress * 1.35).clamp(0.0, 1.0);
        // Fade in header navy secara halus dan bertahap
        final navyOpacity = ((progress - 0.20) / 0.80).clamp(0.0, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Dasar warna navy
            Container(color: const Color(0xFF082032)),

            // Layer 1: Foto Kelas Asli (Welcome Screen) - Cross-dissolve mulus
            if (photoOpacity > 0.0)
              Opacity(opacity: photoOpacity, child: _buildPhotoHero(context)),

            // Layer 2: Header Biru Navy Modern (Form Login / Register)
            if (navyOpacity > 0.0)
              Opacity(opacity: navyOpacity, child: _buildNavyHero(context)),
          ],
        );
      },
    );
  }

  Widget _buildNavyHero(BuildContext context) {
    final isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final topPad = MediaQuery.of(context).padding.top > 0
        ? (isKeyboardOpen ? 4.0 : 8.0)
        : (isKeyboardOpen ? 10.0 : 18.0);

    return Container(
      width: double.infinity,
      color: const Color(0xFF082032),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, topPad, 20, isKeyboardOpen ? 6 : 12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    // Modern back button
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _toggleForm(false),
                        borderRadius: BorderRadius.circular(14),
                        splashColor: Colors.white.withValues(alpha: 0.15),
                        child: Container(
                          width: isKeyboardOpen ? 36 : 42,
                          height: isKeyboardOpen ? 36 : 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: isKeyboardOpen ? 15 : 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Campus badge
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isKeyboardOpen ? 10 : 14,
                        vertical: isKeyboardOpen ? 5 : 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF38BDF8),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'TI-3E PNL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isKeyboardOpen ? 11 : 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isKeyboardOpen ? 8 : 14),
                Text(
                  'Selamat Datang',
                  style: TextStyle(
                    fontSize: isKeyboardOpen ? 23 : 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kelola dan pantau tugas kelas TI-3E',
                  style: TextStyle(
                    fontSize: isKeyboardOpen ? 12 : 13,
                    color: Colors.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoHero(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/class_photo.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.32),
            errorBuilder: (context, error, stackTrace) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF0284C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.school_rounded,
                  size: 64,
                  color: Colors.white24,
                ),
              ),
            ),
          ),
          // Subtle top gradient so device status bar icons are sharp and readable
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 90,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isKeyboardOpen = mq.viewInsets.bottom > 0;
    final topSafe = mq.padding.top > 0 ? mq.padding.top : 24.0;

    return PopScope(
      canPop: !_showForm,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _showForm) {
          _toggleForm(false);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFF082032),
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: _showForm ? Colors.white : const Color(0xFF082032),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight;

                return AnimatedBuilder(
                  animation: _heroHeightAnimation,
                  builder: (context, _) {
                    final double animatedHero =
                        availableHeight * _heroHeightAnimation.value;
                    final double keyboardHero = (topSafe + 120.0).clamp(
                      124.0,
                      availableHeight * 0.36,
                    );
                    final double heroHeight = (_showForm && isKeyboardOpen)
                        ? keyboardHero
                        : (_showForm
                              ? animatedHero.clamp(
                                  (topSafe + 158.0).clamp(
                                    160.0,
                                    availableHeight,
                                  ),
                                  availableHeight * 0.58,
                                )
                              : animatedHero);
                    final double sheetTop = (heroHeight - 26.0).clamp(
                      0.0,
                      availableHeight,
                    );

                    return Stack(
                      children: [
                        // Top Section (Class Photo or Navy Header, extended slightly below arc corners)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: sheetTop + 44,
                          child: _buildTopHero(context),
                        ),

                        // Bottom Curved White Card
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          top: sheetTop,
                          child: ClipPath(
                            clipper: UpwardArcClipper(),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                              ),
                              child: SafeArea(
                                top: false,
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    24,
                                    isKeyboardOpen ? 36 : 46,
                                    24,
                                    24,
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 400),
                                    switchInCurve: Curves.easeInOutCubic,
                                    switchOutCurve: Curves.easeInOutCubic,
                                    transitionBuilder: (child, animation) {
                                      return FadeTransition(
                                        opacity: animation,
                                        child: SlideTransition(
                                          position:
                                              Tween<Offset>(
                                                begin: const Offset(0, 0.02),
                                                end: Offset.zero,
                                              ).animate(
                                                CurvedAnimation(
                                                  parent: animation,
                                                  curve: Curves.easeOutCubic,
                                                ),
                                              ),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: !_showForm
                                        ? AuthWelcomeSection(
                                            onGetStarted: () {
                                              _isLogin = true;
                                              _toggleForm(true);
                                            },
                                          )
                                        : AuthFormSection(
                                            formKey: _formKey,
                                            isLogin: _isLogin,
                                            isLoading: _isLoading,
                                            obscurePassword: _obscurePassword,
                                            nameController: _nameController,
                                            nimController: _nimController,
                                            emailController: _emailController,
                                            passwordController:
                                                _passwordController,
                                            onToggleObscurePassword: () =>
                                                setState(
                                                  () => _obscurePassword =
                                                      !_obscurePassword,
                                                ),
                                            onForgotPassword: () =>
                                                ForgotPasswordModal.show(
                                                  context,
                                                  initialEmail: _emailController
                                                      .text
                                                      .trim(),
                                                ),
                                            onToggleMode: () {
                                              _formKey.currentState?.reset();
                                              _passwordController.clear();
                                              setState(
                                                () => _isLogin = !_isLogin,
                                              );
                                            },
                                            rememberMe: _rememberMe,
                                            onToggleRememberMe: (val) =>
                                                setState(
                                                  () => _rememberMe = val,
                                                ),
                                            onSubmit: _submit,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
