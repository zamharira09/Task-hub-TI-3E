import 'package:flutter_test/flutter_test.dart';
import 'package:workshop_perangkat_lunak/data/academic_calendar_data.dart';
import 'package:workshop_perangkat_lunak/data/schedule_data.dart';
import 'package:workshop_perangkat_lunak/firebase_options.dart';
import 'package:workshop_perangkat_lunak/models/student_model.dart';
import 'package:workshop_perangkat_lunak/models/task_model.dart';
import 'package:workshop_perangkat_lunak/utils/task_constants.dart';
import 'package:workshop_perangkat_lunak/utils/task_filter_helper.dart';

void main() {
  group('Task model & reminder windows', () {
    test('isCompletedForUser matches uid and case-insensitive nim', () {
      final task = Task(
        id: 't1',
        title: 'Modul Akhir',
        subject: 'Pemrograman Mobile',
        deadline: DateTime.now().add(const Duration(hours: 12)),
        completedBy: const ['uid_123', '2024573010051'],
      );

      expect(task.isCompletedForUser('uid_123'), isTrue);
      expect(task.isCompletedForUser('other_uid', ' 2024573010051 '), isTrue);
      expect(task.isCompletedForUser('other_uid', '99999999'), isFalse);
    });

    test('isWithinReminderWindow respects configured reminderTiming', () {
      final now = DateTime(2026, 11, 29, 12, 0);
      final dueInTwoHours = now.add(const Duration(hours: 2));

      final task3Jam = Task(
        id: '1',
        title: 'A',
        subject: 'TI',
        deadline: dueInTwoHours,
        reminderTiming: '3_jam',
      );
      final task1Jam = task3Jam.copyWith(reminderTiming: '1_jam');

      expect(task3Jam.isWithinReminderWindow(now), isTrue);
      expect(task1Jam.isWithinReminderWindow(now), isFalse);
    });
  });

  group('TaskFilterHelper', () {
    test('filterTasks classifies Segera, Tertunda, Selesai and supports A-Z / Z-A sorting', () {
      final now = DateTime.now();
      final tasks = [
        Task(
          id: 'urgent',
          title: 'Alpha Task',
          subject: 'Pemrograman Mobile',
          deadline: now.add(const Duration(hours: 6)),
        ),
        Task(
          id: 'pending',
          title: 'Zeta Task',
          subject: 'Pengolahan Citra Digital',
          deadline: now.add(const Duration(days: 3)),
        ),
        Task(
          id: 'done',
          title: 'Beta Task',
          subject: 'Bahasa Indonesia',
          deadline: now.add(const Duration(days: 1)),
          completedBy: const ['uid_1'],
        ),
      ];

      final pendingOnly = TaskFilterHelper.filterTasks(
        tasks: tasks,
        currentUserId: 'uid_1',
        searchQuery: '',
        selectedSubject: 'Semua',
        selectedFilter: 'Tertunda',
      );
      expect(pendingOnly.map((t) => t.id), ['pending']);

      final urgentOnly = TaskFilterHelper.filterTasks(
        tasks: tasks,
        currentUserId: 'uid_1',
        searchQuery: '',
        selectedSubject: 'Semua',
        selectedFilter: 'Segera',
      );
      expect(urgentOnly.map((t) => t.id), ['urgent']);

      final sortedZtoA = TaskFilterHelper.filterTasks(
        tasks: tasks,
        currentUserId: 'uid_1',
        searchQuery: '',
        selectedSubject: 'Semua',
        selectedFilter: 'Selesai',
        sortBy: 'title_desc',
      );
      expect(sortedZtoA.map((t) => t.id), ['done']);

      expect(
        TaskFilterHelper.formatTitleCase('tugas uas rpl pnl'),
        'Tugas UAS RPL PNL',
      );
    });
  });

  group('ClassData & ScheduleData consistency', () {
    test(
      'buildRegisteredStudents builds non-admin roster dynamically and matches completion by uid/nim',
      () {
        final registered = <String, Map<String, dynamic>>{
          'uid_admin': {
            'name': 'Admin Kelas',
            'nim': 'ADM-TI3E',
            'email': 'admin@pnl.ac.id',
            'role': 'Admin',
          },
          'uid_fauzan': {
            'name': 'Fauzan',
            'nim': '2024573010124',
            'email': 'fauzan@gmail.com',
            'role': 'Mahasiswa',
          },
          'uid_fatah': {
            'name': 'Fatah',
            'nim': '2024573010036',
            'email': 'fatah@gmail.com',
            'role': 'Mahasiswa',
          },
        };

        final students = ClassData.buildRegisteredStudents(registered);
        expect(students.length, 2);
        expect(students[0]['nama'], 'Fatah');
        expect(students[0]['no'], '1');
        expect(students[1]['nama'], 'Fauzan');
        expect(students[1]['no'], '2');

        expect(
          ClassData.isStudentCompleted(
            mhs: students[0],
            completedBy: const ['uid_fatah'],
          ),
          isTrue,
        );
        expect(
          ClassData.isStudentCompleted(
            mhs: students[1],
            completedBy: const ['2024573010124'],
          ),
          isTrue,
        );
        expect(
          ClassData.isStudentCompleted(
            mhs: students[1],
            completedBy: const ['uid_fatah'],
          ),
          isFalse,
        );
      },
    );

    test(
      'ClassData extracts uppercase/numeric NIM fields and formats missing-NIM subtitle cleanly',
      () {
        final registered = <String, Map<String, dynamic>>{
          'uid_1': {
            'name': 'Aziz',
            'NIM': 2024573010089,
            'email': 'aziz@gmail.com',
            'role': 'Mahasiswa',
          },
          'uid_2': {
            'name': 'Fatah',
            'email': 'fatah@gmail.com',
            'role': 'Mahasiswa',
          },
          'uid_3': {
            'name': 'Mirja',
            'role': 'Mahasiswa',
          },
        };

        final students = ClassData.buildRegisteredStudents(registered);
        expect(students[0]['nim'], '2024573010089');
        expect(
          ClassData.formatStudentSubtitle(students[0]),
          'NIM: 2024573010089',
        );
        expect(students[1]['nim'], '-');
        expect(
          ClassData.formatStudentSubtitle(students[1]),
          'NIM belum diisi • fatah@gmail.com',
        );
        expect(
          ClassData.formatStudentSubtitle(students[2]),
          'NIM belum diisi',
        );
      },
    );

    test(
      'ClassData excludes deleted/empty docs and finds orphan completedBy entries without touching Admin',
      () {
        final registered = <String, Map<String, dynamic>>{
          'uid_admin': {
            'name': 'Admin Kelas',
            'nim': 'ADM-TI3E',
            'role': 'Admin',
          },
          'uid_active': {
            'name': 'Fauzan',
            'nim': '2024573010124',
            'email': 'fauzan@gmail.com',
            'role': 'Mahasiswa',
          },
          'uid_empty': {},
          'uid_soft_deleted': {
            'name': 'Lama',
            'nim': '2024573010999',
            'role': 'Mahasiswa',
            'deleted': true,
          },
          'uid_ghost': {
            'role': 'Mahasiswa',
          },
        };

        final students = ClassData.buildRegisteredStudents(registered);
        expect(students.map((s) => s['uid']), ['uid_active']);

        final orphans = ClassData.findOrphanCompletedEntries(
          completedBy: const [
            'uid_admin',
            'uid_active',
            '2024573010124',
            'uid_deleted_mhs',
            '2024573010999',
          ],
          registeredUsers: registered,
        );
        expect(orphans, ['uid_deleted_mhs', '2024573010999']);
      },
    );

    test(
      'TaskFilterHelper enforces exact 24-hour boundary and ClassData isolates duplicate NIMs',
      () {
        final now = DateTime(2026, 11, 29, 12, 0);
        expect(
          TaskFilterHelper.isUrgent(
            now.add(const Duration(hours: 24)),
            false,
            now,
          ),
          isTrue,
        );
        expect(
          TaskFilterHelper.isUrgent(
            now.add(const Duration(hours: 24, minutes: 1)),
            false,
            now,
          ),
          isFalse,
        );
        expect(
          TaskFilterHelper.isOverdue(
            now.subtract(const Duration(minutes: 1)),
            false,
            now,
          ),
          isTrue,
        );

        final registered = <String, Map<String, dynamic>>{
          'uid_zam_1': {
            'name': 'arirahmaz',
            'nim': '2024573010051',
            'role': 'Mahasiswa',
          },
          'uid_zam_2': {
            'name': 'zam',
            'nim': '2024573010051',
            'role': 'Mahasiswa',
          },
          'uid_unique': {
            'name': 'hawari',
            'nim': '2024573010123',
            'role': 'Mahasiswa',
          },
        };
        final students = ClassData.buildRegisteredStudents(registered);
        final counts = ClassData.countNormalizedNims(students);
        expect(counts['2024573010051'], 2);
        expect(counts['2024573010123'], 1);
        expect(ClassData.isNimUniqueInUsers(registered, '2024573010051'), isFalse);
        expect(ClassData.isNimUniqueInUsers(registered, '2024573010123'), isTrue);

        // When duplicate NIM exists, allowNimMatch: false avoids false completion for second account
        const completedBy = ['uid_zam_2', '2024573010051'];
        expect(
          ClassData.isStudentCompleted(
            mhs: students[0], // arirahmaz
            completedBy: completedBy,
            allowNimMatch: false,
          ),
          isFalse,
        );
        expect(
          ClassData.isStudentCompleted(
            mhs: students[2], // zam
            completedBy: completedBy,
            allowNimMatch: false,
          ),
          isTrue,
        );
      },
    );

    test(
      'ScheduleData course names align with TaskConstants.defaultSubjects',
      () {
        final mondayCourses = ScheduleData.getSchedulesByDay(1)
            .map((s) => s.course)
            .toList();
        expect(
          mondayCourses.contains('Sistem Pengambilan Keputusan & SIM-SIG'),
          isTrue,
        );
        expect(
          TaskConstants.defaultSubjects.contains(
            'Sistem Pengambilan Keputusan & SIM-SIG',
          ),
          isTrue,
        );
      },
    );

    test('AcademicCalendarData resolves active semester and upcoming PNL highlights', () {
      expect(
        AcademicCalendarData.resolveActiveSemesterIndex(DateTime(2026, 11, 29)),
        0,
      );
      expect(
        AcademicCalendarData.resolveActiveSemesterIndex(DateTime(2026, 4, 15)),
        1,
      );
      expect(
        AcademicCalendarData.resolveActiveSemesterIndex(DateTime(2025, 10, 10)),
        2,
      );

      final highlights = AcademicCalendarData.getHomeHighlights(
        reference: DateTime(2026, 11, 29),
        limit: 3,
      );
      expect(highlights.length, 3);
      expect(
        highlights[0].title,
        'Penggantian Jam Kuliah (Minggu ke-16) / Minggu Tenang',
      );
      expect(highlights[0].compactTitle, 'Minggu Tenang & Penggantian Kuliah');
      expect(highlights[1].compactTitle, 'Ujian Akhir Semester (UAS) Ganjil');
      expect(highlights[1].monthYearLabel, 'Desember 2026');
      expect(highlights[2].title, 'Ujian Perbaikan (HER) / Remedial');
      expect(highlights[1].dayBadgeNumber, '21');
      expect(highlights[1].monthBadgeAbbr, 'DES');
    });
  });

  group('DefaultFirebaseOptions dart-define config', () {
    test('loads options from dart-define or fails fast when omitted', () {
      const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
      if (apiKey.trim().isEmpty) {
        expect(() => DefaultFirebaseOptions.web, throwsStateError);
        expect(() => DefaultFirebaseOptions.android, throwsStateError);
      } else {
        final web = DefaultFirebaseOptions.web;
        final android = DefaultFirebaseOptions.android;
        expect(web.apiKey, isNotEmpty);
        expect(web.appId, isNotEmpty);
        expect(web.projectId, isNotEmpty);
        expect(android.apiKey, isNotEmpty);
        expect(android.appId, isNotEmpty);
        expect(android.projectId, isNotEmpty);
      }
    });
  });
}
