import 'package:flutter/foundation.dart';

enum AcademicEventKind {
  lecture,
  exam,
  quietWeek,
  remedial,
  holiday,
  admin,
  ceremony,
}

@immutable
class AcademicEvent {
  final DateTime startDate;
  final DateTime endDate;
  final String title;
  final String? shortTitle;
  final String dateLabel;
  final AcademicEventKind kind;
  final bool showOnHomeSummary;

  const AcademicEvent({
    required this.startDate,
    required this.endDate,
    required this.title,
    this.shortTitle,
    required this.dateLabel,
    required this.kind,
    this.showOnHomeSummary = true,
  });

  String get compactTitle => shortTitle ?? title;

  bool isOngoingOn(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  bool isPastOn(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return day.isAfter(end);
  }

  int daysUntilStart(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    return start.difference(day).inDays;
  }

  String get dayBadgeNumber => startDate.day.toString().padLeft(2, '0');

  String get monthBadgeAbbr {
    const months = [
      '',
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MEI',
      'JUN',
      'JUL',
      'AGU',
      'SEP',
      'OKT',
      'NOV',
      'DES',
    ];
    return (startDate.month >= 1 && startDate.month <= 12)
        ? months[startDate.month]
        : '';
  }

  String get monthYearLabel {
    const fullMonths = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final monthName = (startDate.month >= 1 && startDate.month <= 12)
        ? fullMonths[startDate.month]
        : '';
    return '$monthName ${startDate.year}';
  }
}

@immutable
class AcademicSemester {
  final String id;
  final String shortLabel;
  final String fullTitle;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final List<AcademicEvent> events;

  const AcademicSemester({
    required this.id,
    required this.shortLabel,
    required this.fullTitle,
    required this.rangeStart,
    required this.rangeEnd,
    required this.events,
  });
}

/// Kalender Akademik Resmi Politeknik Negeri Lhokseumawe (T.A. 2025/2026 – 2026/2027)
class AcademicCalendarData {
  AcademicCalendarData._();

  static final List<AcademicSemester> semesters = [
    AcademicSemester(
      id: 'ganjil_2627',
      shortLabel: 'Ganjil 26/27',
      fullTitle: 'Semester Ganjil T.A. 2026/2027',
      rangeStart: DateTime(2026, 8, 23),
      rangeEnd: DateTime(2027, 2, 20),
      events: [
        AcademicEvent(
          startDate: DateTime(2026, 8, 23),
          endDate: DateTime(2026, 8, 27),
          dateLabel: '23 – 27 Agu 2026',
          title: 'Pengenalan Kehidupan Kampus Mahasiswa Baru (PKKMB)',
          kind: AcademicEventKind.ceremony,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 8, 31),
          endDate: DateTime(2026, 8, 31),
          dateLabel: '31 Agu 2026',
          title: 'Awal Kuliah Semester Ganjil T.A. 2026/2027',
          shortTitle: 'Awal Kuliah Semester Ganjil',
          kind: AcademicEventKind.lecture,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 9, 9),
          endDate: DateTime(2026, 9, 9),
          dateLabel: '09 Sep 2026',
          title: 'Batas Akhir Daftar Ulang & Cetak KRS Semester Ganjil',
          shortTitle: 'Batas Daftar Ulang & Cetak KRS',
          kind: AcademicEventKind.admin,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 10, 5),
          endDate: DateTime(2026, 10, 5),
          dateLabel: '05 Okt 2026',
          title: 'Milad Politeknik Negeri Lhokseumawe',
          kind: AcademicEventKind.ceremony,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 10, 17),
          endDate: DateTime(2026, 10, 18),
          dateLabel: '17 – 18 Okt 2026',
          title: 'Wisuda T.A. 2025/2026',
          kind: AcademicEventKind.ceremony,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 10, 19),
          endDate: DateTime(2026, 10, 30),
          dateLabel: '19 – 30 Okt 2026',
          title: 'Ujian Tengah Semester (UTS) Semester Ganjil',
          shortTitle: 'Ujian Tengah Semester (UTS) Ganjil',
          kind: AcademicEventKind.exam,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 11, 9),
          endDate: DateTime(2026, 12, 19),
          dateLabel: '09 Nov – 19 Des 2026',
          title: 'Pelaksanaan Sidang Tugas Akhir Tahap II',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 12, 14),
          endDate: DateTime(2026, 12, 18),
          dateLabel: '14 – 18 Des 2026',
          title: 'Penggantian Jam Kuliah (Minggu ke-16) / Minggu Tenang',
          shortTitle: 'Minggu Tenang & Penggantian Kuliah',
          kind: AcademicEventKind.quietWeek,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 12, 21),
          endDate: DateTime(2026, 12, 31),
          dateLabel: '21 – 31 Des 2026',
          title: 'Ujian Akhir Semester Ganjil (UAS) T.A. 2026/2027',
          shortTitle: 'Ujian Akhir Semester (UAS) Ganjil',
          kind: AcademicEventKind.exam,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 12, 31),
          endDate: DateTime(2026, 12, 31),
          dateLabel: '31 Des 2026',
          title: 'Penetapan SK Yudisium Tahap II',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2027, 1, 4),
          endDate: DateTime(2027, 1, 7),
          dateLabel: '04 – 07 Jan 2027',
          title: 'Ujian Perbaikan (HER) / Remedial',
          kind: AcademicEventKind.remedial,
        ),
        AcademicEvent(
          startDate: DateTime(2027, 1, 10),
          endDate: DateTime(2027, 1, 10),
          dateLabel: '10 Jan 2027',
          title: 'Batas Akhir Pengusulan SK Yudisium Tahap II',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2027, 1, 12),
          endDate: DateTime(2027, 1, 12),
          dateLabel: '12 Jan 2027',
          title: 'Rapat Evaluasi Nilai Semester Ganjil T.A. 2026/2027',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2027, 1, 14),
          endDate: DateTime(2027, 1, 14),
          dateLabel: '14 Jan 2027',
          title: 'Batas Akhir Penginputan Nilai Perbaikan',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2027, 1, 15),
          endDate: DateTime(2027, 1, 15),
          dateLabel: '15 Jan 2027',
          title: 'Pengumuman Hasil Evaluasi Nilai Semester Ganjil',
          shortTitle: 'Pengumuman Evaluasi Nilai Ganjil',
          kind: AcademicEventKind.admin,
        ),
        AcademicEvent(
          startDate: DateTime(2027, 1, 18),
          endDate: DateTime(2027, 1, 18),
          dateLabel: '18 Jan 2027',
          title:
              'Laporan Status Mahasiswa (Lulus, Cuti, DO) Jurusan ke Wadir I',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2027, 1, 18),
          endDate: DateTime(2027, 2, 20),
          dateLabel: '18 Jan – 20 Feb 2027',
          title: 'Libur Kuliah Semester Ganjil & Daftar Ulang Genap',
          shortTitle: 'Libur Kuliah & Daftar Ulang Genap',
          kind: AcademicEventKind.holiday,
        ),
      ],
    ),
    AcademicSemester(
      id: 'genap_2526',
      shortLabel: 'Genap 25/26',
      fullTitle: 'Semester Genap T.A. 2025/2026',
      rangeStart: DateTime(2026, 2, 23),
      rangeEnd: DateTime(2026, 8, 31),
      events: [
        AcademicEvent(
          startDate: DateTime(2026, 2, 23),
          endDate: DateTime(2026, 2, 23),
          dateLabel: '23 Feb 2026',
          title: 'Awal Kuliah Semester Genap T.A. 2025/2026',
          shortTitle: 'Awal Kuliah Semester Genap',
          kind: AcademicEventKind.lecture,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 2, 23),
          endDate: DateTime(2026, 3, 13),
          dateLabel: '23 Feb – 13 Mar 2026',
          title: 'Perkuliahan Di Bulan Ramadhan 1447 H',
          shortTitle: 'Perkuliahan Bulan Ramadhan 1447 H',
          kind: AcademicEventKind.lecture,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 3, 4),
          endDate: DateTime(2026, 3, 4),
          dateLabel: '04 Mar 2026',
          title: 'Batas Akhir Daftar Ulang & Cetak KRS Semester Genap',
          shortTitle: 'Batas Daftar Ulang & Cetak KRS',
          kind: AcademicEventKind.admin,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 3, 16),
          endDate: DateTime(2026, 3, 27),
          dateLabel: '16 – 27 Mar 2026',
          title: 'Libur Perkuliahan Menyambut Hari Raya Idul Fitri 1447 H',
          shortTitle: 'Libur Hari Raya Idul Fitri 1447 H',
          kind: AcademicEventKind.holiday,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 3, 30),
          endDate: DateTime(2026, 3, 30),
          dateLabel: '30 Mar 2026',
          title: 'Perkuliahan Kembali Setelah Hari Raya Idul Fitri 1447 H',
          shortTitle: 'Kuliah Kembali Pasca Idul Fitri',
          kind: AcademicEventKind.lecture,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 4, 27),
          endDate: DateTime(2026, 5, 8),
          dateLabel: '27 Apr – 08 Mei 2026',
          title: 'Ujian Tengah Semester Genap (UTS) T.A. 2025/2026',
          shortTitle: 'Ujian Tengah Semester (UTS) Genap',
          kind: AcademicEventKind.exam,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 5, 11),
          endDate: DateTime(2026, 5, 11),
          dateLabel: '11 Mei 2026',
          title: 'Awal Pelaksanaan Sidang Tugas Akhir Semester Genap',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 5, 25),
          endDate: DateTime(2026, 5, 29),
          dateLabel: '25 – 29 Mei 2026',
          title: 'Libur Perkuliahan Menyambut Hari Raya Idul Adha 1447 H',
          shortTitle: 'Libur Hari Raya Idul Adha 1447 H',
          kind: AcademicEventKind.holiday,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 6, 29),
          endDate: DateTime(2026, 7, 3),
          dateLabel: '29 Jun – 03 Jul 2026',
          title: 'Penggantian Jam Kuliah / Minggu Tenang',
          shortTitle: 'Minggu Tenang & Penggantian Kuliah',
          kind: AcademicEventKind.quietWeek,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 7, 6),
          endDate: DateTime(2026, 7, 17),
          dateLabel: '06 – 17 Jul 2026',
          title: 'Ujian Akhir Semester Genap (UAS) T.A. 2025/2026',
          shortTitle: 'Ujian Akhir Semester (UAS) Genap',
          kind: AcademicEventKind.exam,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 7, 20),
          endDate: DateTime(2026, 7, 23),
          dateLabel: '20 – 23 Jul 2026',
          title: 'Ujian Perbaikan (HER) / Remedial',
          kind: AcademicEventKind.remedial,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 7, 28),
          endDate: DateTime(2026, 7, 28),
          dateLabel: '28 Jul 2026',
          title: 'Rapat Evaluasi Nilai Semester Genap T.A. 2025/2026',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 7, 30),
          endDate: DateTime(2026, 7, 30),
          dateLabel: '30 Jul 2026',
          title: 'Batas Akhir Penginputan Nilai Perbaikan Semester Genap',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 7, 31),
          endDate: DateTime(2026, 7, 31),
          dateLabel: '31 Jul 2026',
          title: 'Pengumuman Hasil Evaluasi Nilai Semester Genap',
          shortTitle: 'Pengumuman Evaluasi Nilai Genap',
          kind: AcademicEventKind.admin,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 8, 3),
          endDate: DateTime(2026, 8, 29),
          dateLabel: '03 – 29 Agu 2026',
          title: 'Libur Kuliah Semester Genap & Daftar Ulang Ganjil 2026/2027',
          shortTitle: 'Libur Kuliah & Daftar Ulang Ganjil',
          kind: AcademicEventKind.holiday,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 8, 14),
          endDate: DateTime(2026, 8, 14),
          dateLabel: '14 Agu 2026',
          title:
              'Laporan Status Mahasiswa (Lulus, Cuti, DO) Jurusan ke Wadir I',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 8, 28),
          endDate: DateTime(2026, 8, 28),
          dateLabel: '28 Agu 2026',
          title: 'Batas Akhir Pengusulan SK Yudisium Semester Genap',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 8, 31),
          endDate: DateTime(2026, 8, 31),
          dateLabel: '31 Agu 2026',
          title: 'Penetapan SK Yudisium Mahasiswa Tingkat Akhir Genap',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
      ],
    ),
    AcademicSemester(
      id: 'ganjil_2526',
      shortLabel: 'Ganjil 25/26',
      fullTitle: 'Semester Ganjil T.A. 2025/2026',
      rangeStart: DateTime(2025, 8, 24),
      rangeEnd: DateTime(2026, 2, 20),
      events: [
        AcademicEvent(
          startDate: DateTime(2025, 8, 24),
          endDate: DateTime(2025, 8, 28),
          dateLabel: '24 – 28 Agu 2025',
          title: 'Pengenalan Kehidupan Kampus Mahasiswa Baru (PKKMB)',
          kind: AcademicEventKind.ceremony,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 9, 1),
          endDate: DateTime(2025, 9, 1),
          dateLabel: '01 Sep 2025',
          title: 'Awal Kuliah Semester Ganjil T.A. 2025/2026',
          shortTitle: 'Awal Kuliah Semester Ganjil',
          kind: AcademicEventKind.lecture,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 9, 10),
          endDate: DateTime(2025, 9, 10),
          dateLabel: '10 Sep 2025',
          title: 'Batas Akhir Daftar Ulang & Cetak KRS Semester Ganjil',
          shortTitle: 'Batas Daftar Ulang & Cetak KRS',
          kind: AcademicEventKind.admin,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 10, 5),
          endDate: DateTime(2025, 10, 5),
          dateLabel: '05 Okt 2025',
          title: 'Milad Politeknik Negeri Lhokseumawe',
          kind: AcademicEventKind.ceremony,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 10, 18),
          endDate: DateTime(2025, 10, 19),
          dateLabel: '18 – 19 Okt 2025',
          title: 'Wisuda T.A. 2024/2025',
          kind: AcademicEventKind.ceremony,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 10, 20),
          endDate: DateTime(2025, 10, 31),
          dateLabel: '20 – 31 Okt 2025',
          title: 'Ujian Tengah Semester Ganjil (UTS) T.A. 2025/2026',
          shortTitle: 'Ujian Tengah Semester (UTS) Ganjil',
          kind: AcademicEventKind.exam,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 11, 3),
          endDate: DateTime(2025, 12, 20),
          dateLabel: '03 Nov – 20 Des 2025',
          title: 'Pelaksanaan Sidang Tugas Akhir Tahap II',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 12, 15),
          endDate: DateTime(2025, 12, 19),
          dateLabel: '15 – 19 Des 2025',
          title: 'Penggantian Jam Kuliah / Minggu Tenang',
          shortTitle: 'Minggu Tenang & Penggantian Kuliah',
          kind: AcademicEventKind.quietWeek,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 12, 22),
          endDate: DateTime(2026, 1, 2),
          dateLabel: '22 Des 2025 – 02 Jan 2026',
          title: 'Ujian Akhir Semester Ganjil (UAS) T.A. 2025/2026',
          shortTitle: 'Ujian Akhir Semester (UAS) Ganjil',
          kind: AcademicEventKind.exam,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 12, 30),
          endDate: DateTime(2025, 12, 30),
          dateLabel: '30 Des 2025',
          title: 'Batas Akhir Pengusulan SK Yudisium Tahap II',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2025, 12, 31),
          endDate: DateTime(2025, 12, 31),
          dateLabel: '31 Des 2025',
          title: 'Penetapan SK Yudisium Tahap II',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 1, 5),
          endDate: DateTime(2026, 1, 8),
          dateLabel: '05 – 08 Jan 2026',
          title: 'Ujian Perbaikan (HER) / Remedial',
          kind: AcademicEventKind.remedial,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 1, 13),
          endDate: DateTime(2026, 1, 13),
          dateLabel: '13 Jan 2026',
          title: 'Rapat Evaluasi Nilai Semester Ganjil T.A. 2025/2026',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 1, 14),
          endDate: DateTime(2026, 1, 14),
          dateLabel: '14 Jan 2026',
          title: 'Batas Akhir Penginputan Nilai Perbaikan',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 1, 15),
          endDate: DateTime(2026, 1, 15),
          dateLabel: '15 Jan 2026',
          title: 'Pengumuman Hasil Evaluasi Nilai Semester Ganjil',
          shortTitle: 'Pengumuman Evaluasi Nilai Ganjil',
          kind: AcademicEventKind.admin,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 1, 22),
          endDate: DateTime(2026, 1, 22),
          dateLabel: '22 Jan 2026',
          title:
              'Laporan Status Mahasiswa (Lulus, Cuti, DO) Jurusan ke Wadir I',
          kind: AcademicEventKind.admin,
          showOnHomeSummary: false,
        ),
        AcademicEvent(
          startDate: DateTime(2026, 1, 26),
          endDate: DateTime(2026, 2, 20),
          dateLabel: '26 Jan – 20 Feb 2026',
          title: 'Libur Kuliah Semester Ganjil & Daftar Ulang Genap',
          shortTitle: 'Libur Kuliah & Daftar Ulang Genap',
          kind: AcademicEventKind.holiday,
        ),
      ],
    ),
  ];

  /// Menentukan index semester aktif berdasarkan tanggal sekarang (default 0: Ganjil 26/27)
  static int resolveActiveSemesterIndex([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    for (int i = 0; i < semesters.length; i++) {
      final sem = semesters[i];
      if (!day.isBefore(sem.rangeStart) && !day.isAfter(sem.rangeEnd)) {
        return i;
      }
    }
    return 0;
  }

  /// Mengambil hingga [limit] agenda prioritas mahasiswa yang sedang berjalan atau terdekat berikutnya
  static List<AcademicEvent> getHomeHighlights({
    DateTime? reference,
    int limit = 3,
  }) {
    final now = reference ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);

    final allHighlights =
        semesters
            .expand((s) => s.events)
            .where((e) => e.showOnHomeSummary)
            .toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final activeOrUpcoming = allHighlights
        .where((e) => e.isOngoingOn(day) || !e.isPastOn(day))
        .toList();

    if (activeOrUpcoming.isNotEmpty) {
      return activeOrUpcoming.take(limit).toList();
    }

    // Fallback apabila tanggal perangkat melewati seluruh jadwal kalender ini
    final latestSem = semesters.first.events
        .where((e) => e.showOnHomeSummary)
        .toList();
    return latestSem.length > limit
        ? latestSem.sublist(latestSem.length - limit)
        : latestSem;
  }
}
