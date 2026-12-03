import 'package:flutter/material.dart';

import '../../utils/app_tokens.dart';

class AuthFormSection extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final bool isLogin;
  final bool isLoading;
  final bool obscurePassword;
  final TextEditingController nameController;
  final TextEditingController nimController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onToggleObscurePassword;
  final VoidCallback onForgotPassword;
  final VoidCallback onToggleMode;
  final VoidCallback onSubmit;

  final bool rememberMe;
  final ValueChanged<bool>? onToggleRememberMe;

  const AuthFormSection({
    super.key,
    required this.formKey,
    required this.isLogin,
    required this.isLoading,
    required this.obscurePassword,
    required this.nameController,
    required this.nimController,
    required this.emailController,
    required this.passwordController,
    required this.onToggleObscurePassword,
    required this.onForgotPassword,
    required this.onToggleMode,
    required this.onSubmit,
    this.rememberMe = false,
    this.onToggleRememberMe,
  });

  @override
  State<AuthFormSection> createState() => _AuthFormSectionState();
}

class _AuthFormSectionState extends State<AuthFormSection>
    with TickerProviderStateMixin {
  // Animation controllers for staggered field entrance
  late final AnimationController _staggerController;
  late final List<Animation<double>> _fieldSlideAnimations;
  late final List<Animation<double>> _fieldFadeAnimations;

  // Button press animation
  late final AnimationController _buttonController;
  late final Animation<double> _buttonScale;

  @override
  void initState() {
    super.initState();

    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );

    // Create staggered animations for up to 8 elements (silky smooth, subtle rise)
    _fieldSlideAnimations = List.generate(8, (i) {
      final start = (i * 0.05).clamp(0.0, 0.40);
      final end = (start + 0.60).clamp(0.0, 1.0);
      return Tween<double>(begin: 12.0, end: 0.0).animate(
        CurvedAnimation(
          parent: _staggerController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _fieldFadeAnimations = List.generate(8, (i) {
      final start = (i * 0.05).clamp(0.0, 0.40);
      final end = (start + 0.55).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _staggerController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _buttonScale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.easeInOut),
    );

    _staggerController.forward();
  }

  @override
  void didUpdateWidget(covariant AuthFormSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLogin != widget.isLogin) {
      _staggerController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _staggerController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedChild(int index, Widget child) {
    return AnimatedBuilder(
      animation: _staggerController,
      builder: (context, _) {
        return Transform.translate(
          offset: Offset(0, _fieldSlideAnimations[index].value),
          child: Opacity(
            opacity: _fieldFadeAnimations[index].value,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int fieldIndex = 0;

    return Form(
      key: widget.formKey,
      child: Column(
        key: const ValueKey('form_section'),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ──
          _buildAnimatedChild(
            fieldIndex++,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isLogin ? 'Masuk ke Akun' : 'Daftar Akun Baru',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.isLogin
                      ? 'Silakan masuk dengan akun mahasiswa TI-3E'
                      : 'Lengkapi data untuk membuat akun mahasiswa',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Name & NIM fields (register only) ──
          if (!widget.isLogin) ...[
            _buildAnimatedChild(
              fieldIndex++,
              _buildModernField(
                controller: widget.nameController,
                hintText: 'Nama Lengkap Mahasiswa',
                icon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Nama lengkap wajib diisi'
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            _buildAnimatedChild(
              fieldIndex++,
              _buildModernField(
                controller: widget.nimController,
                hintText: 'Nomor Induk Mahasiswa (NIM)',
                icon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: (v) {
                  final trimmed = (v ?? '').trim();
                  if (trimmed.isEmpty) return 'NIM wajib diisi';
                  if (!RegExp(r'^[0-9]{8,15}$').hasMatch(trimmed)) {
                    return 'NIM harus berupa 8–15 digit angka';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 16),
          ],

          // ── Email field ──
          _buildAnimatedChild(
            fieldIndex++,
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.emailController,
              builder: (context, value, _) {
                return _buildModernField(
                  controller: widget.emailController,
                  hintText: 'Alamat Email (@mahasiswa.pnl.ac.id)',
                  icon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  suffixIcon: value.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.cancel_rounded,
                            color: Color(0xFF94A3B8),
                            size: 18,
                          ),
                          onPressed: () => widget.emailController.clear(),
                        )
                      : null,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Email wajib diisi';
                    }
                    if (!v.contains('@') || !v.contains('.')) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // ── Password field ──
          _buildAnimatedChild(
            fieldIndex++,
            _buildModernField(
              controller: widget.passwordController,
              hintText: 'Kata Sandi (min. 6 karakter)',
              icon: Icons.lock_outline_rounded,
              obscureText: widget.obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) {
                if (!widget.isLoading) widget.onSubmit();
              },
              suffixIcon: _buildVisibilityToggle(),
              validator: (v) => (v == null || v.length < 6)
                  ? 'Kata sandi minimal 6 karakter'
                  : null,
            ),
          ),

          // ── Remember me & Forgot password ──
          if (widget.isLogin) ...[
            const SizedBox(height: 14),
            _buildAnimatedChild(
              fieldIndex++,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Remember me with animated checkbox
                  GestureDetector(
                    onTap: () {
                      if (widget.onToggleRememberMe != null) {
                        widget.onToggleRememberMe!(!widget.rememberMe);
                      }
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOutBack,
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            gradient: widget.rememberMe
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF0284C7),
                                      Color(0xFF38BDF8),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: widget.rememberMe
                                ? null
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(7),
                            border: widget.rememberMe
                                ? null
                                : Border.all(
                                    color: const Color(0xFFCBD5E1),
                                    width: 1.8,
                                  ),
                            boxShadow: widget.rememberMe
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF0284C7)
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: widget.rememberMe
                                ? const Icon(
                                    Icons.check_rounded,
                                    key: ValueKey('checked'),
                                    size: 15,
                                    color: Colors.white,
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey('unchecked'),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Ingat Saya',
                          style: TextStyle(
                            fontSize: 13,
                            color: widget.rememberMe
                                ? const Color(0xFF334155)
                                : const Color(0xFF94A3B8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Forgot password with hover effect
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.onForgotPassword,
                      borderRadius: BorderRadius.circular(8),
                      splashColor: const Color(0xFF0284C7)
                          .withValues(alpha: 0.08),
                      highlightColor: const Color(0xFF0284C7)
                          .withValues(alpha: 0.04),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 8,
                        ),
                        child: Text(
                          'Lupa Kata Sandi?',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0284C7),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 28),

          // ── Gradient Submit Button with press animation ──
          _buildAnimatedChild(
            fieldIndex > 5 ? 5 : fieldIndex++,
            _buildSubmitButton(),
          ),
          const SizedBox(height: 20),

          // ── Footer toggle ──
          _buildAnimatedChild(
            fieldIndex > 5 ? 5 : fieldIndex,
            Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onToggleMode,
                  borderRadius: BorderRadius.circular(12),
                  splashColor: const Color(0xFF0284C7).withValues(alpha: 0.06),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                    child: RichText(
                      text: TextSpan(
                        text: widget.isLogin
                            ? 'Belum punya akun? '
                            : 'Sudah punya akun? ',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: widget.isLogin
                                ? 'Daftar Akun'
                                : 'Masuk Sekarang',
                            style: const TextStyle(
                              color: Color(0xFF0284C7),
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.underline,
                              decorationColor: Color(0xFF0284C7),
                              decorationThickness: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTapDown: (_) => _buttonController.forward(),
      onTapUp: (_) {
        _buttonController.reverse();
        if (!widget.isLoading) {
          AppHaptics.medium();
          widget.onSubmit();
        }
      },
      onTapCancel: () => _buttonController.reverse(),
      child: AnimatedBuilder(
        animation: _buttonScale,
        builder: (context, child) {
          return Transform.scale(scale: _buttonScale.value, child: child);
        },
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.primaryGradient,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: AppRadius.rLg,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0284C7).withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.isLogin ? 'Masuk Sekarang' : 'Daftar Sekarang',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 19,
                          color: Colors.white,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVisibilityToggle() {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onToggleObscurePassword,
          borderRadius: BorderRadius.circular(50),
          splashColor: const Color(0xFF0284C7).withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                widget.obscurePassword
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                key: ValueKey(widget.obscurePassword),
                color: const Color(0xFF0284C7),
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    ValueChanged<String>? onFieldSubmitted,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return _FocusAwareField(
      controller: controller,
      hintText: hintText,
      icon: icon,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      obscureText: obscureText,
      suffixIcon: suffixIcon,
      validator: validator,
    );
  }
}

/// A text field wrapper that animates its container on focus
class _FocusAwareField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const _FocusAwareField({
    required this.controller,
    required this.hintText,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.onFieldSubmitted,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
  });

  @override
  State<_FocusAwareField> createState() => _FocusAwareFieldState();
}

class _FocusAwareFieldState extends State<_FocusAwareField>
    with SingleTickerProviderStateMixin {
  bool _isFocused = false;
  late final AnimationController _focusAnimController;

  @override
  void initState() {
    super.initState();
    _focusAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _focusAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) {
        setState(() => _isFocused = focused);
        if (focused) {
          _focusAnimController.forward();
        } else {
          _focusAnimController.reverse();
        }
      },
      child: AnimatedBuilder(
        animation: _focusAnimController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0284C7)
                      .withValues(alpha: 0.08 * _focusAnimController.value),
                  blurRadius: 8 * _focusAnimController.value,
                  offset: Offset(0, 2 * _focusAnimController.value),
                ),
              ],
            ),
            child: child,
          );
        },
        child: TextFormField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          obscureText: widget.obscureText,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
            letterSpacing: 0.1,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: _isFocused ? Colors.white : const Color(0xFFF1F5F9),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 17,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 18, right: 14),
              child: Icon(
                widget.icon,
                color: _isFocused
                    ? const Color(0xFF0284C7)
                    : const Color(0xFF94A3B8),
                size: 21,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 54),
            suffixIcon: widget.suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFE2E8F0),
                width: 1.2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFF0284C7),
                width: 1.8,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFEF4444),
                width: 1.2,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFFEF4444),
                width: 1.8,
              ),
            ),
          ),
          validator: widget.validator,
        ),
      ),
    );
  }
}
