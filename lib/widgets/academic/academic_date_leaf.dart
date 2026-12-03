import 'package:flutter/material.dart';

import '../../data/academic_calendar_data.dart';

class AcademicCalendarUiHelper {
  AcademicCalendarUiHelper._();

  static Color statusColor(AcademicEvent event, DateTime reference) {
    if (event.isPastOn(reference)) {
      return const Color(0xFF94A3B8);
    }
    if (event.isOngoingOn(reference)) {
      return event.kind == AcademicEventKind.exam
          ? const Color(0xFFDC2626)
          : const Color(0xFF0284C7);
    }
    switch (event.kind) {
      case AcademicEventKind.exam:
        return const Color(0xFFDC2626);
      case AcademicEventKind.quietWeek:
      case AcademicEventKind.remedial:
        return const Color(0xFFB45309);
      case AcademicEventKind.lecture:
      case AcademicEventKind.holiday:
      case AcademicEventKind.admin:
      case AcademicEventKind.ceremony:
        return const Color(0xFF0284C7);
    }
  }

  static String? statusLabel(
    AcademicEvent event,
    DateTime reference, {
    int maxUpcomingDays = 365,
    bool showPastLabel = false,
  }) {
    if (event.isOngoingOn(reference)) return 'Berlangsung';
    if (event.isPastOn(reference)) {
      return showPastLabel ? 'Selesai' : null;
    }
    final days = event.daysUntilStart(reference);
    if (days == 0) return 'Hari ini';
    if (days == 1) return 'Besok';
    if (days > 1 && days <= maxUpcomingDays) return '$days hari lagi';
    return null;
  }

  static Color leafHeaderColor(AcademicEvent event, DateTime reference) {
    if (event.isPastOn(reference)) return const Color(0xFFCBD5E1);
    if (event.isOngoingOn(reference)) {
      return event.kind == AcademicEventKind.exam
          ? const Color(0xFFDC2626)
          : const Color(0xFF0284C7);
    }
    if (event.kind == AcademicEventKind.exam) {
      return const Color(0xFFDC2626);
    }
    return const Color(0xFF082032);
  }
}

class AcademicDateLeaf extends StatelessWidget {
  final AcademicEvent event;
  final DateTime referenceDate;
  final double width;
  final double height;

  const AcademicDateLeaf({
    super.key,
    required this.event,
    required this.referenceDate,
    this.width = 44,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    final isPast = event.isPastOn(referenceDate);
    final headerBg = AcademicCalendarUiHelper.leafHeaderColor(
      event,
      referenceDate,
    );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isPast ? const Color(0xFFF8FAFC) : Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: isPast ? const Color(0xFFE2E8F0) : const Color(0xFFDDE5EE),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 15,
            color: headerBg,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                event.monthBadgeAbbr,
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                  height: 1.0,
                  color: isPast ? const Color(0xFF475569) : Colors.white,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    event.dayBadgeNumber,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      letterSpacing: -0.5,
                      color: isPast
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
