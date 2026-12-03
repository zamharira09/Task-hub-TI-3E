import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workshop_perangkat_lunak/main.dart';
import 'package:workshop_perangkat_lunak/screens/academic_calendar_screen.dart';
import 'package:workshop_perangkat_lunak/widgets/dialogs/confirm_remove_student_dialog.dart';
import 'package:workshop_perangkat_lunak/widgets/home/home_bottom_nav_bar.dart';
import 'package:workshop_perangkat_lunak/widgets/home/home_empty_state.dart';
import 'package:workshop_perangkat_lunak/widgets/home/kbiz_hero_header.dart';
import 'package:workshop_perangkat_lunak/widgets/home/kbiz_pocket_card.dart';
import 'package:workshop_perangkat_lunak/widgets/home/urgent_deadline_timeline.dart';
import 'package:workshop_perangkat_lunak/widgets/reports/student_card_item.dart';
import 'package:workshop_perangkat_lunak/widgets/reports/student_report_list.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    const app = MyApp();
    expect(app, isNotNull);
  });

  testWidgets(
    'HomeEmptyState displays contextual message and handles reset tap',
    (WidgetTester tester) async {
      var resetCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeEmptyState(
              hasActiveFilters: true,
              onResetFilters: () => resetCalled = true,
            ),
          ),
        ),
      );

      expect(find.text('Tidak ada tugas yang ditemukan'), findsOneWidget);
      expect(find.text('Reset Filter'), findsOneWidget);

      await tester.tap(find.text('Reset Filter'));
      expect(resetCalled, isTrue);
    },
  );

  testWidgets(
    'KbizPocketCard syncs regular pending count and filter selection for Admin & Mahasiswa',
    (WidgetTester tester) async {
      String? selectedFilter;
      var openedTasks = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KbizPocketCard(
              total: 5,
              pending: 4, // 2 regular + 2 urgent
              urgentCount: 2,
              done: 1,
              userRole: 'Admin',
              onSelectFilter: (f) => selectedFilter = f,
              onOpenTasks: () => openedTasks = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pending'));
      await tester.pumpAndSettle();
      expect(find.text('2 Tugas Tertunda'), findsOneWidget);

      await tester.tap(find.text('2 Tugas Tertunda'));
      expect(selectedFilter, 'Tertunda');
      expect(openedTasks, isTrue);
    },
  );

  testWidgets(
    'StudentReportList avoids false completion message when searching',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentReportList(
              students: [],
              isCompleted: false,
              isSearching: true,
              searchQuery: 'Budi',
            ),
          ),
        ),
      );

      expect(find.text('Mahasiswa Tidak Ditemukan'), findsOneWidget);
      expect(find.text('Semua Mahasiswa Tuntas'), findsNothing);
    },
  );

  testWidgets(
    'StudentReportList distinguishes no registered students vs all completed dynamically',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentReportList(
              students: [],
              totalRegisteredCount: 0,
              isCompleted: false,
              isSearching: false,
            ),
          ),
        ),
      );

      expect(find.text('Belum Ada Mahasiswa Terdaftar'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentReportList(
              students: [],
              totalRegisteredCount: 3,
              isCompleted: false,
              isSearching: false,
            ),
          ),
        ),
      );

      expect(find.text('Semua Mahasiswa Tuntas'), findsOneWidget);
      expect(
        find.text('Seluruh 3 Mahasiswa TI-3E telah mengumpulkan tugas ini!'),
        findsOneWidget,
      );
    },
  );

  testWidgets('HomeBottomNavBar shows Admin add button and responds to tap', (
    WidgetTester tester,
  ) async {
    var addTapped = false;
    var selectedTab = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: HomeBottomNavBar(
            currentIndex: 0,
            userRole: 'Admin',
            onTap: (idx) => selectedTab = idx,
            onAddTask: () => addTapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(addTapped, isTrue);

    await tester.tap(find.text('Informasi'));
    expect(selectedTab, 2);
  });

  testWidgets(
    'UrgentDeadlineTimeline renders PNL academic calendar highlights and opens AcademicCalendarScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: UrgentDeadlineTimeline(
                referenceDate: DateTime(2026, 11, 29),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Kalender Akademik'), findsOneWidget);
      expect(find.text('Lihat Semua'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(UrgentDeadlineTimeline),
          matching: find.byIcon(Icons.chevron_right_rounded),
        ),
        findsNothing,
      );
      expect(find.text('Semester Ganjil T.A. 2026/2027'), findsOneWidget);
      expect(find.text('Minggu Tenang & Penggantian Kuliah'), findsOneWidget);
      expect(find.text('Ujian Akhir Semester (UAS) Ganjil'), findsOneWidget);

      // Tapping the card header strip navigates to the full calendar page
      await tester.tap(find.text('Semester Ganjil T.A. 2026/2027'));
      await tester.pumpAndSettle();

      expect(find.byType(AcademicCalendarScreen), findsOneWidget);
      expect(find.text('Kalender Akademik PNL'), findsOneWidget);
      expect(find.text('AGENDA BERIKUTNYA'), findsOneWidget);
      expect(find.text('Ganjil 26/27'), findsOneWidget);
      expect(find.text('Genap 25/26'), findsOneWidget);

      // Navigate back via CustomAppBarHeader and verify tapping an agenda row also opens full calendar
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ujian Akhir Semester (UAS) Ganjil'));
      await tester.pumpAndSettle();
      expect(find.byType(AcademicCalendarScreen), findsOneWidget);
    },
  );

  testWidgets(
    'KbizHeroHeader keeps search and notification bell interactive while logo and role chip stay non-clickable',
    (WidgetTester tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var searchChanges = 0;
      var notificationTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: KbizHeroHeader(
                userName: 'Zamharira',
                userRole: 'Mahasiswa',
                total: 2,
                pending: 2,
                urgentCount: 1,
                done: 0,
                urgentTasks: const [],
                searchController: controller,
                onSearchChanged: () => searchChanges++,
                onOpenNotifications: () => notificationTaps++,
                onSelectFilter: (_) {},
                onOpenTasks: () {},
              ),
            ),
          ),
        ),
      );

      final logoCheckFinder = find.byIcon(Icons.task_alt_rounded);
      final bellFinder = find.byIcon(Icons.notifications_rounded);
      final roleChipFinder = find.text('TI-3E').first;
      expect(logoCheckFinder, findsOneWidget);
      expect(bellFinder, findsOneWidget);
      expect(roleChipFinder, findsOneWidget);

      // Left brand logo and right role chip stay non-clickable
      final heroHeaderScope = find.byType(KbizHeroHeader);
      final clickableGesture = find.byWidgetPredicate(
        (w) => w is GestureDetector && w.onTap != null,
      );
      for (final target in [logoCheckFinder, roleChipFinder]) {
        expect(
          find.descendant(
            of: heroHeaderScope,
            matching: find.ancestor(of: target, matching: clickableGesture),
          ),
          findsNothing,
        );
      }

      await tester.tap(logoCheckFinder);
      await tester.tap(roleChipFinder);
      await tester.pump();
      expect(searchChanges, 0);
      expect(notificationTaps, 0);

      // Notification bell triggers notification modal callback on tap
      await tester.tap(bellFinder);
      await tester.pump();
      expect(notificationTaps, 1);

      // Search field and clear button stay interactive
      await tester.enterText(find.byType(TextField), 'Algoritma');
      await tester.pump();
      expect(controller.text, 'Algoritma');
      expect(searchChanges, 1);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(searchChanges, 2);
    },
  );

  testWidgets(
    'StudentCardItem renders NIM when present and email fallback when NIM is empty',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StudentCardItem(
                  mhs: {
                    'no': '1',
                    'nama': 'Fauzan',
                    'nim': '2024573010124',
                    'email': 'fauzan@gmail.com',
                  },
                  isCompleted: true,
                ),
                StudentCardItem(
                  mhs: {
                    'no': '2',
                    'nama': 'Aziz',
                    'nim': '-',
                    'email': 'aziz@gmail.com',
                  },
                  isCompleted: false,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('NIM: 2024573010124'), findsOneWidget);
      expect(find.text('NIM belum diisi • aziz@gmail.com'), findsOneWidget);
      expect(find.text('NIM: -'), findsNothing);
    },
  );

  testWidgets(
    'StudentReportList keys items by uid and removes deleted student without stale state',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentReportList(
              students: [
                {
                  'uid': 'uid_1',
                  'no': '1',
                  'nama': 'Aziz',
                  'nim': '2024573010089',
                },
                {
                  'uid': 'uid_2',
                  'no': '2',
                  'nama': 'Fatah',
                  'nim': '2024573010036',
                },
              ],
              totalRegisteredCount: 2,
              isCompleted: false,
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('uid_1')), findsOneWidget);
      expect(find.byKey(const ValueKey('uid_2')), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentReportList(
              students: [
                {
                  'uid': 'uid_2',
                  'no': '1',
                  'nama': 'Fatah',
                  'nim': '2024573010036',
                },
              ],
              totalRegisteredCount: 1,
              isCompleted: false,
            ),
          ),
        ),
      );

      expect(find.text('Aziz'), findsNothing);
      expect(find.byKey(const ValueKey('uid_1')), findsNothing);
      expect(find.byKey(const ValueKey('uid_2')), findsOneWidget);
    },
  );

  testWidgets(
    'StudentCardItem delete button shows only for Admin and triggers ConfirmRemoveStudentDialog independently from toggle',
    (WidgetTester tester) async {
      var toggled = false;
      var removed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  StudentCardItem(
                    mhs: const {
                      'uid': 'uid_student',
                      'no': '1',
                      'nama': 'Aziz',
                      'nim': '-',
                      'email': 'aziz123@gmail.com',
                    },
                    isCompleted: false,
                    onToggle: () => toggled = true,
                    onDelete: () => ConfirmRemoveStudentDialog.show(
                      context,
                      student: const {
                        'uid': 'uid_student',
                        'nama': 'Aziz',
                        'nim': '-',
                        'email': 'aziz123@gmail.com',
                      },
                      onConfirm: () async => removed = true,
                    ),
                  ),
                  const StudentCardItem(
                    mhs: {
                      'uid': 'uid_other',
                      'no': '2',
                      'nama': 'Fauzan',
                      'nim': '2024573010124',
                    },
                    isCompleted: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Delete icon appears once (only on Admin card with onDelete)
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

      // Tapping delete opens confirmation dialog without triggering toggle
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      expect(toggled, isFalse);
      expect(find.text('Hapus Mahasiswa'), findsOneWidget);
      expect(
        find.text(
          'Hapus "Aziz" (NIM belum diisi • aziz123@gmail.com) dari daftar mahasiswa TI-3E?',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(removed, isTrue);
      expect(find.byType(ConfirmRemoveStudentDialog), findsNothing);
    },
  );
}
