import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task_model.dart';

class TaskFilterHelper {
  static bool isOverdue(DateTime dt, bool isCompleted, [DateTime? now]) {
    if (isCompleted) return false;
    return dt.isBefore(now ?? DateTime.now());
  }

  static bool isUrgent(DateTime dt, bool isCompleted, [DateTime? now]) {
    if (isCompleted) return false;
    final ref = now ?? DateTime.now();
    return !dt.isBefore(ref) && dt.difference(ref) <= const Duration(hours: 24);
  }

  static List<Task> parseTasks(List<QueryDocumentSnapshot> docs) {
    return docs.map((doc) => Task.fromFirestore(doc)).toList();
  }

  static String formatTitleCase(String text) {
    if (text.trim().isEmpty) return text;
    const acronyms = {
      'uas',
      'uts',
      'rpl',
      'pnl',
      'ti',
      'ui',
      'ux',
      'api',
      'sql',
      'pdf',
      'html',
      'css',
      'js',
      'ipk',
    };
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          final lower = word.toLowerCase();
          if (acronyms.contains(lower)) {
            return lower.toUpperCase();
          }
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  static List<Task> filterTasks({
    required List<Task> tasks,
    required String currentUserId,
    String? currentUserNim,
    required String searchQuery,
    required String selectedSubject,
    required String selectedFilter,
    String sortBy = 'deadline_asc',
  }) {
    final now = DateTime.now();
    final query = searchQuery.trim().toLowerCase();
    final result = tasks.where((t) {
      final isDone = t.isCompletedForUser(currentUserId, currentUserNim);
      final matchesSearch =
          query.isEmpty ||
          t.title.toLowerCase().contains(query) ||
          t.subject.toLowerCase().contains(query) ||
          t.description.toLowerCase().contains(query);
      final matchesSubject =
          selectedSubject == 'Semua' || t.subject == selectedSubject;

      if (selectedFilter == 'Tertunda' || selectedFilter == 'Belum Selesai') {
        return matchesSearch &&
            matchesSubject &&
            !isDone &&
            !isUrgent(t.deadline, isDone, now) &&
            !isOverdue(t.deadline, isDone, now);
      }
      if (selectedFilter == 'Segera' || selectedFilter == 'Mendesak') {
        return matchesSearch &&
            matchesSubject &&
            (isUrgent(t.deadline, isDone, now) ||
                isOverdue(t.deadline, isDone, now));
      }
      if (selectedFilter == 'Selesai') {
        return matchesSearch && matchesSubject && isDone;
      }
      // Filter "Semua" menampilkan seluruh tugas kelas (aktif maupun sudah selesai)
      return matchesSearch && matchesSubject;
    }).toList();

    result.sort((a, b) {
      if (selectedFilter == 'Semua') {
        final aDone = a.isCompletedForUser(currentUserId, currentUserNim);
        final bDone = b.isCompletedForUser(currentUserId, currentUserNim);
        if (aDone != bDone) return aDone ? 1 : -1;
      }
      switch (sortBy) {
        case 'deadline_desc':
          return b.deadline.compareTo(a.deadline);
        case 'priority':
          final aPri = a.priority == 'Tinggi' ? 2 : 1;
          final bPri = b.priority == 'Tinggi' ? 2 : 1;
          if (aPri != bPri) return bPri.compareTo(aPri);
          return a.deadline.compareTo(b.deadline);
        case 'title_asc':
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case 'title_desc':
          return b.title.toLowerCase().compareTo(a.title.toLowerCase());
        case 'deadline_asc':
        default:
          return a.deadline.compareTo(b.deadline);
      }
    });

    return result;
  }
}
