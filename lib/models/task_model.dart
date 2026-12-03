import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  final String id;
  final String title;
  final String subject;
  final String description;
  final DateTime deadline;
  final String
  reminderTiming; // '1_hari', '3_jam', '1_jam', atau 'saat_deadline'
  final bool isCompleted;
  final List<String> completedBy;

  Task({
    required this.id,
    required this.title,
    required this.subject,
    this.description = '',
    required this.deadline,
    this.reminderTiming = '1_hari',
    this.isCompleted = false,
    this.completedBy = const [],
  });

  bool isCompletedForUser(String? userId, [String? userNim]) {
    // Jika tidak ada user spesifik (misalnya konteks anonim), gunakan status global
    if (userId == null || userId.isEmpty) return isCompleted;
    if (completedBy.isNotEmpty) {
      if (completedBy.contains(userId)) return true;
      if (userNim != null && userNim.trim().isNotEmpty) {
        final lowerNim = userNim.trim().toLowerCase();
        for (final entry in completedBy) {
          if (entry.trim().toLowerCase() == lowerNim) return true;
        }
      }
    }
    return false;
  }

  /// Durasi batas pengingat sebelum deadline sesuai pengaturan reminderTiming
  Duration get reminderThresholdDuration {
    switch (reminderTiming) {
      case '3_jam':
        return const Duration(hours: 3);
      case '1_jam':
        return const Duration(hours: 1);
      case 'saat_deadline':
        return const Duration(minutes: 15);
      case '1_hari':
      default:
        return const Duration(hours: 24);
    }
  }

  /// Benar jika waktu sekarang sudah memasuki jendela pengingat sebelum deadline
  bool isWithinReminderWindow([DateTime? now]) {
    final current = now ?? DateTime.now();
    if (deadline.isBefore(current)) return false;
    return deadline.difference(current) <= reminderThresholdDuration;
  }

  String get reminderTimingLabel {
    switch (reminderTiming) {
      case '3_jam':
        return '3 jam sebelum deadline';
      case '1_jam':
        return '1 jam sebelum deadline';
      case 'saat_deadline':
        return 'Menjelang batas pengumpulan';
      case '1_hari':
      default:
        return '1 hari sebelum deadline';
    }
  }

  String get taskType {
    final lower = ('$title $description').toLowerCase();
    if (lower.contains('kelompok') ||
        lower.contains('team') ||
        lower.contains('group')) {
      return 'Kelompok';
    }
    return 'Individu';
  }

  String get priority {
    final now = DateTime.now();
    final diff = deadline.difference(now);
    if (diff.isNegative ||
        diff.inHours <= 48 ||
        title.toLowerCase().contains('uas') ||
        title.toLowerCase().contains('uts')) {
      return 'Tinggi';
    }
    return 'Sedang';
  }

  bool get hasAttachments {
    final lower = description.toLowerCase();
    return lower.contains('http://') ||
        lower.contains('https://') ||
        lower.contains('drive.google') ||
        lower.contains('classroom') ||
        lower.contains('github') ||
        lower.contains('.pdf') ||
        lower.contains('link:');
  }

  Task copyWith({
    String? id,
    String? title,
    String? subject,
    String? description,
    DateTime? deadline,
    String? reminderTiming,
    bool? isCompleted,
    List<String>? completedBy,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      reminderTiming: reminderTiming ?? this.reminderTiming,
      isCompleted: isCompleted ?? this.isCompleted,
      completedBy: completedBy ?? this.completedBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'reminderTiming': reminderTiming,
      'isCompleted': isCompleted,
      'completedBy': completedBy,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map, {String? docId}) {
    DateTime parsedDeadline = DateTime.now();
    final rawDeadline = map['deadline'];
    if (rawDeadline is Timestamp) {
      parsedDeadline = rawDeadline.toDate();
    } else if (rawDeadline is String) {
      parsedDeadline = DateTime.tryParse(rawDeadline) ?? DateTime.now();
    } else if (rawDeadline is int) {
      parsedDeadline = DateTime.fromMillisecondsSinceEpoch(rawDeadline);
    }

    return Task(
      id: docId ?? map['id'] ?? '',
      title: map['title'] ?? '',
      subject: map['subject'] ?? 'Umum',
      description: map['description'] ?? '',
      deadline: parsedDeadline,
      reminderTiming: map['reminderTiming'] ?? '1_hari',
      isCompleted: map['isCompleted'] ?? false,
      completedBy: map['completedBy'] != null
          ? List<String>.from(map['completedBy'])
          : const [],
    );
  }

  factory Task.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return Task.fromMap(data, docId: doc.id);
  }
}
