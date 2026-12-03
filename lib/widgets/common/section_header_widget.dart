import 'package:flutter/material.dart';

import '../../services/theme_service.dart';

class SectionHeaderWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isRequired;

  const SectionHeaderWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: ThemeService.textPrimary(context),
              ),
            ),
            if (isRequired)
              const Text(
                ' *',
                style: TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.w900,
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 11.5,
            color: ThemeService.textSecondary(context),
          ),
        ),
      ],
    );
  }
}
