class ClassSchedule {
  final int day; // 1 = Senin, 2 = Selasa, 3 = Rabu, 4 = Kamis, 5 = Jumat
  final String startTime; // "HH:mm"
  final String endTime; // "HH:mm"
  final String course;
  final String room;
  final String lecturer;
  final bool isPractical;

  const ClassSchedule({
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.course,
    required this.room,
    required this.lecturer,
    required this.isPractical,
  });

  String get timeRange => '$startTime - $endTime';

  int get startMinutes {
    final parts = startTime.split(':');
    if (parts.length < 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  int get endMinutes {
    final parts = endTime.split(':');
    if (parts.length < 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }
}
