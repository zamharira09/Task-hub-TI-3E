import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class TaskFormButtons extends StatelessWidget {
  final bool isSaving;
  final VoidCallback onSubmit;
  final String submitLabel;
  final IconData? submitIcon;

  const TaskFormButtons({
    super.key,
    required this.isSaving,
    required this.onSubmit,
    this.submitLabel = 'Simpan & Publikasikan',
    this.submitIcon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Row(
      children: [
        // Tombol Batal (Secondary Action - Flat Neutral)
        Expanded(
          flex: 4,
          child: SizedBox(
            height: 48,
            child: TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF1F5F9),
                foregroundColor: isDark
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFF334155),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text(
                'Batal',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Tombol Simpan (Primary Action - Solid Blue, Zero Glow)
        Expanded(
          flex: 7,
          child: SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: isSaving ? null : onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF0284C7)
                    .withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                elevation: 0,
              ),
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.2,
                      ),
                    )
                  : (submitIcon != null
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(submitIcon, size: 18, color: Colors.white),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  submitLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Text(
                            submitLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.1,
                            ),
                          )),
            ),
          ),
        ),
      ],
    );
  }
}
