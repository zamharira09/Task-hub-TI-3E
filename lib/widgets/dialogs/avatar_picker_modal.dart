import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class AvatarPickerModal extends StatelessWidget {
  final int selectedAvatarIndex;
  final ValueChanged<int> onSelectAvatar;

  static const List<Map<String, dynamic>> presetAvatars = [
    {
      'icon': Icons.face_rounded,
      'color1': Color(0xFF0284C7),
      'color2': Color(0xFF0D9488),
      'label': 'Mahasiswa Coder',
    },
    {
      'icon': Icons.school_rounded,
      'color1': Color(0xFF8B5CF6),
      'color2': Color(0xFFEC4899),
      'label': 'Akademik',
    },
    {
      'icon': Icons.laptop_chromebook_rounded,
      'color1': Color(0xFF10B981),
      'color2': Color(0xFF059669),
      'label': 'Praktikan PNL',
    },
    {
      'icon': Icons.terminal_rounded,
      'color1': Color(0xFFF59E0B),
      'color2': Color(0xFFD97706),
      'label': 'Developer Mobile',
    },
    {
      'icon': Icons.psychology_rounded,
      'color1': Color(0xFF6366F1),
      'color2': Color(0xFF4F46E5),
      'label': 'Riset SPK',
    },
    {
      'icon': Icons.security_rounded,
      'color1': Color(0xFFEF4444),
      'color2': Color(0xFFDC2626),
      'label': 'Keamanan Jaringan',
    },
  ];

  const AvatarPickerModal({
    super.key,
    required this.selectedAvatarIndex,
    required this.onSelectAvatar,
  });

  static Future<void> show(
    BuildContext context, {
    required int selectedIndex,
    required ValueChanged<int> onSelect,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => AvatarPickerModal(
        selectedAvatarIndex: selectedIndex,
        onSelectAvatar: onSelect,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: ThemeService.cardBg(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x20000000),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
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
            'Pilih Avatar Mahasiswa',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: ThemeService.textPrimary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih gaya avatar yang merepresentasikan profil praktikum kamu.',
            style: TextStyle(
              fontSize: 12,
              color: ThemeService.textSecondary(context),
            ),
          ),
          const SizedBox(height: 20),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.9,
            ),
            itemCount: presetAvatars.length,
            itemBuilder: (ctx, idx) {
              final av = presetAvatars[idx];
              final isSelected = selectedAvatarIndex == idx;

              return GestureDetector(
                onTap: () {
                  onSelectAvatar(idx);
                  Navigator.pop(ctx);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF0284C7).withValues(alpha: 0.12)
                        : ThemeService.inputBg(ctx),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0284C7)
                          : ThemeService.borderColor(ctx),
                      width: isSelected ? 2.2 : 1.0,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              av['color1'] as Color,
                              (av['color2'] as Color?) ??
                                  (av['color1'] as Color),
                            ],
                          ),
                        ),
                        child: Icon(av['icon'], color: Colors.white, size: 24),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        av['label'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: isSelected
                              ? FontWeight.w900
                              : FontWeight.w600,
                          color: isSelected
                              ? const Color(0xFF0284C7)
                              : ThemeService.textPrimary(ctx),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
