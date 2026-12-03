import 'package:flutter/material.dart';

import '../../data/academic_calendar_data.dart';
import '../../screens/academic_calendar_screen.dart';
import '../../services/theme_service.dart';
import '../../utils/app_tokens.dart';
import '../academic/academic_date_leaf.dart';

class UrgentDeadlineTimeline extends StatelessWidget {
  final DateTime? referenceDate;

  const UrgentDeadlineTimeline({super.key, this.referenceDate});

  void _openFullCalendar(BuildContext context, int semesterIndex) {
    AppHaptics.light();
    AppPageTransitions.push(
      context,
      AcademicCalendarScreen(
        initialSemesterIndex: semesterIndex,
        referenceDate: referenceDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = referenceDate ?? DateTime.now();
    final activeSemesterIndex = AcademicCalendarData.resolveActiveSemesterIndex(
      now,
    );
    final activeSemester = AcademicCalendarData.semesters[activeSemesterIndex];
    final highlights = AcademicCalendarData.getHomeHighlights(
      reference: now,
      limit: 3,
    );

    final textPrimary = ThemeService.textPrimary(context);
    final textSecondary = ThemeService.textSecondary(context);
    final cardBg = ThemeService.cardBg(context);
    final borderColor = ThemeService.borderColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(
            'Kalender Akademik',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Container(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x09082032),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Material(
                  color: const Color(0xFFF8FAFC),
                  child: InkWell(
                    hoverColor: const Color(0xFFF1F5F9),
                    highlightColor: const Color(0xFFE2E8F0),
                    splashColor: const Color(0x0D0284C7),
                    onTap: () =>
                        _openFullCalendar(context, activeSemesterIndex),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFEEF2F6),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.event_note_rounded,
                            size: 14,
                            color: Color(0xFF082032),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              activeSemester.fullTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          Text(
                            'Resmi PNL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < highlights.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 74,
                      endIndent: 16,
                      color: Color(0xFFF1F5F9),
                    ),
                  _AgendaSummaryRow(
                    event: highlights[i],
                    referenceDate: now,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    onTap: () =>
                        _openFullCalendar(context, activeSemesterIndex),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AgendaSummaryRow extends StatelessWidget {
  final AcademicEvent event;
  final DateTime referenceDate;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  const _AgendaSummaryRow({
    required this.event,
    required this.referenceDate,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusText = AcademicCalendarUiHelper.statusLabel(
      event,
      referenceDate,
    );
    final statusColor = AcademicCalendarUiHelper.statusColor(
      event,
      referenceDate,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        hoverColor: const Color(0xFFF8FAFC),
        highlightColor: const Color(0xFFF1F5F9),
        splashColor: const Color(0x0D0284C7),
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              AcademicDateLeaf(event: event, referenceDate: referenceDate),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.compactTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.28,
                        letterSpacing: -0.15,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: event.dateLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: textSecondary,
                            ),
                          ),
                          if (statusText != null) ...[
                            TextSpan(
                              text: '  ·  ',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary.withValues(alpha: 0.7),
                              ),
                            ),
                            TextSpan(
                              text: statusText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
