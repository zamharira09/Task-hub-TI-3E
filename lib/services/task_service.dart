import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/student_model.dart';

/// Service terpusat untuk seluruh operasi database Firestore terkait Tugas (Task).
/// Menjaga kode UI tetap bersih, modular, dan rapi sesuai prinsip Clean Architecture.
class TaskService {
  static final CollectionReference<Map<String, dynamic>> _tasksCollection =
      FirebaseFirestore.instance.collection('tasks');

  /// Mendapatkan Stream data seluruh tugas secara realtime (mencakup seluruh dokumen).
  static Stream<QuerySnapshot<Map<String, dynamic>>> getTasksStream() {
    return _tasksCollection.snapshots();
  }

  /// Mendapatkan Stream single dokumen tugas (misalnya untuk layar laporan/detail).
  static Stream<DocumentSnapshot<Map<String, dynamic>>> getTaskDocStream(
    String taskId,
  ) {
    return _tasksCollection.doc(taskId).snapshots();
  }

  /// Menambahkan tugas baru ke koleksi 'tasks' di Firestore.
  static Future<DocumentReference<Map<String, dynamic>>> addTask({
    required String title,
    required String subject,
    required String description,
    required DateTime deadline,
    required String reminderTiming,
  }) async {
    return await _tasksCollection.add({
      'title': title,
      'subject': subject,
      'description': description,
      'deadline': Timestamp.fromDate(deadline),
      'reminderTiming': reminderTiming,
      'isCompleted': false,
      'completedBy': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Memperbarui informasi tugas (Judul, Matkul, Deskripsi, Deadline, Reminder).
  static Future<void> updateTask({
    required String taskId,
    required String title,
    required String subject,
    required String description,
    required DateTime deadline,
    required String reminderTiming,
  }) async {
    await _tasksCollection.doc(taskId).update({
      'title': title,
      'subject': subject,
      'description': description,
      'deadline': Timestamp.fromDate(deadline),
      'reminderTiming': reminderTiming,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Mengubah status pengumpulan tugas untuk user tertentu (Personalized Task Completion).
  /// Aman: checklist personal (termasuk admin) HANYA memperbarui array `completedBy`
  /// akun tersebut dan TIDAK merusak/mengubah status pengumpulan global mahasiswa lain.
  static Future<void> toggleTaskCompletion({
    required String taskId,
    required String userId,
    String? userNim,
    required bool isCurrentlyCompleted,
    bool isAdmin = false,
  }) async {
    final trimmedUid = userId.trim();
    final trimmedNim = (userNim ?? '').trim();
    if (trimmedUid.isEmpty && !ClassData.hasValidNim(trimmedNim)) return;

    if (isCurrentlyCompleted) {
      final toRemove = <String>[];
      if (trimmedUid.isNotEmpty) toRemove.add(trimmedUid);
      if (ClassData.hasValidNim(trimmedNim)) toRemove.add(trimmedNim);
      if (toRemove.isEmpty) return;
      await _tasksCollection.doc(taskId).update({
        'completedBy': FieldValue.arrayRemove(toRemove),
      });
    } else {
      final toAdd = <String>[];
      if (trimmedUid.isNotEmpty) {
        toAdd.add(trimmedUid);
      } else if (ClassData.hasValidNim(trimmedNim)) {
        toAdd.add(trimmedNim);
      }
      if (toAdd.isEmpty) return;
      await _tasksCollection.doc(taskId).update({
        'completedBy': FieldValue.arrayUnion(toAdd),
      });
    }
  }

  /// Mengubah status pengumpulan untuk mahasiswa spesifik dari layar rekap (oleh Admin).
  static Future<void> toggleStudentStatusByAdmin({
    required String taskId,
    String? studentUid,
    required String studentNim,
    required List<String> currentCompletedBy,
    required Map<String, Map<String, dynamic>> registeredUsers,
    required bool isCurrentlyCompleted,
  }) async {
    final trimmedUid = (studentUid ?? '').trim();
    final lowerNim = studentNim.trim().toLowerCase();
    final hasValidNim = ClassData.hasValidNim(lowerNim);
    final isUniqueNim =
        hasValidNim && ClassData.isNimUniqueInUsers(registeredUsers, lowerNim);
    final allowNimCleanup = isUniqueNim || trimmedUid.isEmpty;

    if (isCurrentlyCompleted) {
      final toRemove = <String>[];
      for (final idOrNim in currentCompletedBy) {
        final trimmed = idOrNim.trim();
        final lower = trimmed.toLowerCase();
        if (trimmedUid.isNotEmpty && trimmed == trimmedUid) {
          toRemove.add(idOrNim);
        } else if (allowNimCleanup && hasValidNim && lower == lowerNim) {
          toRemove.add(idOrNim);
        } else if (allowNimCleanup &&
            hasValidNim &&
            registeredUsers.containsKey(trimmed)) {
          final uNim = ClassData.extractNim(
            registeredUsers[trimmed]!,
          ).toLowerCase();
          if (uNim == lowerNim) {
            toRemove.add(idOrNim);
          }
        }
      }
      if (toRemove.isEmpty) {
        if (trimmedUid.isNotEmpty) toRemove.add(trimmedUid);
        if (allowNimCleanup && hasValidNim) toRemove.add(studentNim);
      }
      if (toRemove.isEmpty) return;
      await _tasksCollection.doc(taskId).update({
        'completedBy': FieldValue.arrayRemove(toRemove),
      });
    } else {
      final toAdd = <String>[];
      if (trimmedUid.isNotEmpty) {
        toAdd.add(trimmedUid);
      } else if (hasValidNim) {
        toAdd.add(studentNim);
        for (final entry in registeredUsers.entries) {
          final uNim = ClassData.extractNim(entry.value).toLowerCase();
          if (uNim == lowerNim) {
            toAdd.add(entry.key);
          }
        }
      }
      if (toAdd.isEmpty) return;
      await _tasksCollection.doc(taskId).update({
        'completedBy': FieldValue.arrayUnion(toAdd),
      });
    }
  }

  /// Menghapus sisa entry [completedBy] milik akun yang sudah tidak terdaftar lagi.
  static Future<void> removeCompletedByEntries({
    required String taskId,
    required List<String> entries,
  }) async {
    if (entries.isEmpty) return;
    await _tasksCollection.doc(taskId).update({
      'completedBy': FieldValue.arrayRemove(entries),
    });
  }

  /// Menghapus data akun mahasiswa dari collection 'users' (khusus Admin)
  /// dan membersihkan UID/NIM-nya dari array completedBy di seluruh tugas.
  static Future<void> removeStudentFromClass({
    required String studentUid,
    String? studentNim,
  }) async {
    final trimmedUid = studentUid.trim();
    if (trimmedUid.isEmpty) return;

    await FirebaseFirestore.instance.collection('users').doc(trimmedUid).delete();

    final trimmedNim = (studentNim ?? '').trim();
    final lowerNim = trimmedNim.toLowerCase();
    var shouldRemoveNim = ClassData.hasValidNim(trimmedNim);

    if (shouldRemoveNim) {
      final usersSnap = await FirebaseFirestore.instance
          .collection('users')
          .get();
      for (final userDoc in usersSnap.docs) {
        if (userDoc.id == trimmedUid) continue;
        final data = userDoc.data();
        if (ClassData.isMarkedDeleted(data)) continue;
        if (ClassData.extractNim(data).toLowerCase() == lowerNim) {
          shouldRemoveNim = false;
          break;
        }
      }
    }

    final tasksSnap = await _tasksCollection.get();
    final batch = FirebaseFirestore.instance.batch();
    var hasBatchUpdates = false;

    for (final doc in tasksSnap.docs) {
      final rawList = doc.data()['completedBy'];
      if (rawList is! List || rawList.isEmpty) continue;

      final toRemove = <String>[];
      for (final rawEntry in rawList) {
        final entryStr = rawEntry.toString();
        final trimmedEntry = entryStr.trim();
        if (trimmedEntry == trimmedUid ||
            (shouldRemoveNim && trimmedEntry.toLowerCase() == lowerNim)) {
          toRemove.add(entryStr);
        }
      }
      if (toRemove.isNotEmpty) {
        batch.update(doc.reference, {
          'completedBy': FieldValue.arrayRemove(toRemove),
        });
        hasBatchUpdates = true;
      }
    }

    if (hasBatchUpdates) {
      await batch.commit();
    }
  }

  /// Menghapus dokumen tugas secara permanen dari Firestore.
  static Future<void> deleteTask(String taskId) async {
    await _tasksCollection.doc(taskId).delete();
  }
}
