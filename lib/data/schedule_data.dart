import '../models/class_schedule_model.dart';

class ScheduleData {
  ScheduleData._();

  static const List<ClassSchedule> ti3eSchedules = [
    // Senin
    ClassSchedule(
      day: 1,
      startTime: '07:30',
      endTime: '09:10',
      course: 'Keamanan Jaringan Komputer',
      room: 'TIK.214',
      lecturer: 'M. Khadafi, ST., M.T',
      isPractical: false,
    ),
    ClassSchedule(
      day: 1,
      startTime: '10:20',
      endTime: '12:00',
      course: 'Sistem Pengambilan Keputusan & SIM-SIG',
      room: 'TIK.308',
      lecturer: 'Mahdi, ST., M.Cs',
      isPractical: false,
    ),
    ClassSchedule(
      day: 1,
      startTime: '13:30',
      endTime: '15:10',
      course: 'Pemrograman Mobile',
      room: 'TIK.305',
      lecturer: 'Arwin Putra, M.Kom',
      isPractical: false,
    ),

    // Selasa
    ClassSchedule(
      day: 2,
      startTime: '10:20',
      endTime: '12:00',
      course: 'Pengolahan Citra Digital',
      room: 'TIK.301',
      lecturer: 'Mustainul Abdi, SST., M.Kom.',
      isPractical: false,
    ),
    ClassSchedule(
      day: 2,
      startTime: '13:30',
      endTime: '16:00',
      course: 'Praktikum Pemrograman Mobile',
      room: 'TIK.108',
      lecturer: 'Arwin Putra, M.Kom',
      isPractical: true,
    ),
    ClassSchedule(
      day: 2,
      startTime: '16:20',
      endTime: '18:00',
      course: 'Praktikum Pemrograman Mobile',
      room: 'TIK.106',
      lecturer: 'Arwin Putra, M.Kom',
      isPractical: true,
    ),

    // Rabu
    ClassSchedule(
      day: 3,
      startTime: '07:30',
      endTime: '10:00',
      course: 'Praktikum Pengolahan Citra Digital',
      room: 'TIK.101',
      lecturer: 'Mustainul Abdi, SST., M.Kom.',
      isPractical: true,
    ),
    ClassSchedule(
      day: 3,
      startTime: '10:20',
      endTime: '12:50',
      course: 'Praktikum Keamanan Jaringan Komputer',
      room: 'TIK.307',
      lecturer: 'Radhiyatammardhiyah, SST., M.Sc.',
      isPractical: true,
    ),
    ClassSchedule(
      day: 3,
      startTime: '13:30',
      endTime: '15:10',
      course: 'Praktikum Keamanan Jaringan Komputer',
      room: 'TIK.307',
      lecturer: 'Radhiyatammardhiyah, SST., M.Sc.',
      isPractical: true,
    ),

    // Kamis
    ClassSchedule(
      day: 4,
      startTime: '07:30',
      endTime: '10:00',
      course: 'Workshop Pengembangan Perangkat Lunak',
      room: 'TIK.102',
      lecturer: 'Ghiyalti Novilia, SST, MT',
      isPractical: true,
    ),
    ClassSchedule(
      day: 4,
      startTime: '10:20',
      endTime: '12:00',
      course: 'Rancangan Analisa Algoritma',
      room: 'TIK.303',
      lecturer: 'Ghiyalti Novilia, SST, MT',
      isPractical: false,
    ),
    ClassSchedule(
      day: 4,
      startTime: '12:00',
      endTime: '12:50',
      course: 'Statistik dan Probabilitas',
      room: 'TIK.213',
      lecturer: 'Muhammad A Rifai, SE AK, Msc',
      isPractical: false,
    ),
    ClassSchedule(
      day: 4,
      startTime: '13:30',
      endTime: '14:20',
      course: 'Statistik dan Probabilitas',
      room: 'TIK.213',
      lecturer: 'Muhammad A Rifai, SE AK, Msc',
      isPractical: false,
    ),

    // Jumat
    ClassSchedule(
      day: 5,
      startTime: '09:10',
      endTime: '10:00',
      course: 'Bahasa Indonesia',
      room: 'TIK.211',
      lecturer: 'Dra. Jamilah, M.Pd',
      isPractical: false,
    ),
    ClassSchedule(
      day: 5,
      startTime: '10:20',
      endTime: '11:10',
      course: 'Bahasa Indonesia',
      room: 'TIK.211',
      lecturer: 'Dra. Jamilah, M.Pd',
      isPractical: false,
    ),
  ];

  static List<ClassSchedule> getSchedulesByDay(int day) {
    final list = ti3eSchedules.where((s) => s.day == day).toList();
    list.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    return list;
  }

  static String getDayName(int day) {
    switch (day) {
      case 1:
        return 'Senin';
      case 2:
        return 'Selasa';
      case 3:
        return 'Rabu';
      case 4:
        return 'Kamis';
      case 5:
        return 'Jumat';
      case 6:
        return 'Sabtu';
      case 7:
        return 'Minggu';
      default:
        return '';
    }
  }

  static String getDayShortName(int day) {
    switch (day) {
      case 1:
        return 'Sen';
      case 2:
        return 'Sel';
      case 3:
        return 'Rab';
      case 4:
        return 'Kam';
      case 5:
        return 'Jum';
      case 6:
        return 'Sab';
      case 7:
        return 'Min';
      default:
        return '';
    }
  }

  static String formatIndonesianDate(DateTime date) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final dayName = getDayName(date.weekday);
    final monthName = date.month >= 1 && date.month <= 12
        ? months[date.month]
        : '';
    return '$dayName, ${date.day} $monthName';
  }
}
