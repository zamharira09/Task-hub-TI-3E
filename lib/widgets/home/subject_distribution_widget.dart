import 'package:flutter/material.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';
import '../../utils/subject_helper.dart';
import '../../utils/app_tokens.dart';

class SubjectDistributionWidget extends StatelessWidget {
  final List<Task> tasks;
  final ValueChanged<String>? onSelectSubject;

  const SubjectDistributionWidget({
    super.key,
    required this.tasks,
    this.onSelectSubject,
  });

  @override
  Widget build(BuildContext context) {
    Map<String, int> counts = {};
    for (var t in tasks) {
      counts[t.subject] = (counts[t.subject] ?? 0) + 1;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ThemeService.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ThemeService.borderColor(context)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.pie_chart_rounded,
                    color: Color(0xFF0284C7),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ringkasan Mata Kuliah',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: ThemeService.textPrimary(context),
                    ),
                  ),
                ],
              ),
              if (counts.isNotEmpty)
                Text(
                  'Ketuk untuk filter',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.textSecondary(context),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (counts.isEmpty)
            Text(
              'Belum ada data mata kuliah.',
              style: TextStyle(
                fontSize: 12,
                color: ThemeService.textSecondary(context),
              ),
            )
          else
            Column(
              children: counts.entries.map((entry) {
                final subjColor = SubjectHelper.getSubjectColor(entry.key);
                final ratio = tasks.isEmpty ? 0.0 : entry.value / tasks.length;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onSelectSubject != null
                          ? () {
                              AppHaptics.light();
                              onSelectSubject!(entry.key);
                            }
                          : null,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 4,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        SubjectHelper.getSubjectIcon(entry.key),
                                        size: 13,
                                        color: subjColor,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          entry.key,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: ThemeService.textPrimary(
                                              context,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${entry.value} Tugas',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        color: subjColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 15,
                                      color: ThemeService.textSecondary(
                                        context,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 5,
                                backgroundColor: ThemeService.inputBg(context),
                                valueColor: AlwaysStoppedAnimation(subjColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
