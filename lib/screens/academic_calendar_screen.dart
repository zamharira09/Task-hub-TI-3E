import 'package:flutter/material.dart';

import '../data/academic_calendar_data.dart';
import '../services/theme_service.dart';
import '../utils/app_tokens.dart';
import '../widgets/academic/academic_date_leaf.dart';
import '../widgets/common/custom_app_bar_header.dart';

class AcademicCalendarScreen extends StatefulWidget {
  final int? initialSemesterIndex;
  final DateTime? referenceDate;

  const AcademicCalendarScreen({
    super.key,
    this.initialSemesterIndex,
    this.referenceDate,
  });

  @override
  State<AcademicCalendarScreen> createState() => _AcademicCalendarScreenState();
}

class _AcademicCalendarScreenState extends State<AcademicCalendarScreen> {
  late int _selectedSemesterIndex;

  @override
  void initState() {
    super.initState();
    _selectedSemesterIndex =
        widget.initialSemesterIndex ??
        AcademicCalendarData.resolveActiveSemesterIndex(widget.referenceDate);
  }

  List<_MonthEventGroup> _groupByMonth(List<AcademicEvent> events) {
    final groups = <_MonthEventGroup>[];
    for (final event in events) {
      final label = event.monthYearLabel;
      if (groups.isEmpty || groups.last.monthYear != label) {
        groups.add(_MonthEventGroup(monthYear: label, events: [event]));
      } else {
        groups.last.events.add(event);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final semesters = AcademicCalendarData.semesters;
    final activeSem = semesters[_selectedSemesterIndex];
    final today = widget.referenceDate ?? DateTime.now();

    final upcomingEvents = activeSem.events
        .where((e) => e.isOngoingOn(today) || !e.isPastOn(today))
        .where((e) => e.showOnHomeSummary || e.isOngoingOn(today))
        .take(2)
        .toList();

    final monthGroups = _groupByMonth(activeSem.events);
    final scaffoldBg = ThemeService.scaffoldBg(context);
    final cardBg = ThemeService.cardBg(context);
    final textPrimary = ThemeService.textPrimary(context);
    final textSecondary = ThemeService.textSecondary(context);
    final borderColor = ThemeService.borderColor(context);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: CustomAppBarHeader(
          title: 'Kalender Akademik PNL',
          subtitle: 'Tahun Akademik 2025/2026 – 2026/2027',
          icon: Icons.calendar_month_rounded,
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: BoxDecoration(
              color: cardBg,
              border: Border(bottom: BorderSide(color: borderColor, width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: List.generate(semesters.length, (idx) {
                      final selected = _selectedSemesterIndex == idx;
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            AppHaptics.selection();
                            setState(() => _selectedSemesterIndex = idx);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? cardBg : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: selected
                                  ? const [
                                      BoxShadow(
                                        color: Color(0x10082032),
                                        blurRadius: 6,
                                        offset: Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              semesters[idx].shortLabel,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: selected
                                    ? const Color(0xFF082032)
                                    : textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        activeSem.fullTitle,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    Text(
                      '${activeSem.events.length} agenda',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(context).padding.bottom + 28,
              ),
              children: [
                if (upcomingEvents.isNotEmpty) ...[
                  Text(
                    'AGENDA BERIKUTNYA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFBFDBFE),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x080284C7),
                          blurRadius: 12,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < upcomingEvents.length; i++) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              indent: 72,
                              endIndent: 16,
                              color: Color(0xFFF1F5F9),
                            ),
                          _CalendarEventRow(
                            event: upcomingEvents[i],
                            today: today,
                            useCompactTitle: false,
                            maxUpcomingDays: 90,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
                for (var g = 0; g < monthGroups.length; g++) ...[
                  if (g > 0) const SizedBox(height: 18),
                  Text(
                    monthGroups[g].monthYear,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.1,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor, width: 1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (
                          var i = 0;
                          i < monthGroups[g].events.length;
                          i++
                        ) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              indent: 72,
                              endIndent: 16,
                              color: Color(0xFFF1F5F9),
                            ),
                          _CalendarEventRow(
                            event: monthGroups[g].events[i],
                            today: today,
                            useCompactTitle: false,
                            maxUpcomingDays: 60,
                            showPastLabel: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthEventGroup {
  final String monthYear;
  final List<AcademicEvent> events;

  _MonthEventGroup({required this.monthYear, required this.events});
}

class _CalendarEventRow extends StatelessWidget {
  final AcademicEvent event;
  final DateTime today;
  final bool useCompactTitle;
  final int maxUpcomingDays;
  final bool showPastLabel;

  const _CalendarEventRow({
    required this.event,
    required this.today,
    this.useCompactTitle = false,
    this.maxUpcomingDays = 60,
    this.showPastLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPast = event.isPastOn(today);
    final isOngoing = event.isOngoingOn(today);
    final statusText = AcademicCalendarUiHelper.statusLabel(
      event,
      today,
      maxUpcomingDays: maxUpcomingDays,
      showPastLabel: showPastLabel,
    );
    final statusColor = AcademicCalendarUiHelper.statusColor(event, today);

    return Container(
      color: isOngoing ? const Color(0xFFF0F9FF) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AcademicDateLeaf(
            event: event,
            referenceDate: today,
            width: 42,
            height: 44,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  useCompactTitle ? event.compactTitle : event.title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isPast ? FontWeight.w500 : FontWeight.w700,
                    color: isPast
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF0F172A),
                    height: 1.32,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      event.dateLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isPast
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                      ),
                    ),
                    if (statusText != null) ...[
                      Text(
                        '·',
                        style: TextStyle(
                          fontSize: 12,
                          color: isPast
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isPast
                              ? FontWeight.w500
                              : FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
