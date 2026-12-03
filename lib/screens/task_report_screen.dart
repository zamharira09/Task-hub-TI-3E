import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';
import '../models/student_model.dart';
import '../services/theme_service.dart';
import '../services/task_service.dart';
import '../widgets/reports/report_header_card.dart';
import '../widgets/reports/student_report_list.dart';
import '../widgets/reports/report_search_tab_bar.dart';
import '../widgets/common/custom_app_bar_header.dart';
import '../widgets/dialogs/confirm_remove_student_dialog.dart';
import '../widgets/dialogs/send_email_reminder_modal.dart';

class TaskReportScreen extends StatefulWidget {
  final Task task;

  const TaskReportScreen({super.key, required this.task});

  @override
  State<TaskReportScreen> createState() => _TaskReportScreenState();
}

class _TaskReportScreenState extends State<TaskReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  late Stream<DocumentSnapshot<Map<String, dynamic>>> _taskStream;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _usersStream;
  String? _lastPrunedSignature;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initStreams();
  }

  void _initStreams() {
    _taskStream = TaskService.getTaskDocStream(widget.task.id);
    _usersStream = FirebaseFirestore.instance.collection('users').snapshots();
  }

  Future<void> _refreshFromServer() async {
    try {
      await Future.wait([
        FirebaseFirestore.instance
            .collection('users')
            .get(const GetOptions(source: Source.server)),
        FirebaseFirestore.instance
            .collection('tasks')
            .doc(widget.task.id)
            .get(const GetOptions(source: Source.server)),
      ]);
    } catch (_) {
      // Tetap lanjutkan dengan stream aktif bila sedang offline
    }
    if (!mounted) return;
    setState(() {
      _lastPrunedSignature = null;
      _initStreams();
    });
  }

  void _scheduleOrphanCleanupIfNeeded({
    required bool isAdmin,
    required Task liveTask,
    required bool taskFromCache,
    required bool usersFromCache,
    required Map<String, Map<String, dynamic>> registeredUsers,
  }) {
    if (!isAdmin || taskFromCache || usersFromCache || registeredUsers.isEmpty) {
      return;
    }
    final orphans = ClassData.findOrphanCompletedEntries(
      completedBy: liveTask.completedBy,
      registeredUsers: registeredUsers,
    );
    if (orphans.isEmpty) return;

    final sortedOrphans = List<String>.from(orphans)..sort();
    final signature = '${liveTask.id}:${sortedOrphans.join('|')}';
    if (_lastPrunedSignature == signature) return;
    _lastPrunedSignature = signature;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      TaskService.removeCompletedByEntries(
        taskId: liveTask.id,
        entries: orphans,
      ).catchError((_) {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeModeNotifier,
      builder: (context, themeMode, _) {
        final isDark = ThemeService.isDarkMode(context);
        final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

        return Scaffold(
          backgroundColor: ThemeService.scaffoldBg(context),
          appBar: const PreferredSize(
            preferredSize: Size.fromHeight(80),
            child: CustomAppBarHeader(
              title: 'Rekapitulasi Pengumpulan Tugas',
              subtitle: 'Kelas TI-3E • Mahasiswa Terdaftar',
              icon: Icons.analytics_rounded,
            ),
          ),
          body: SafeArea(
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _taskStream,
              builder: (context, taskSnapshot) {
                if (taskSnapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Gagal memuat detail tugas: ${taskSnapshot.error}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: ThemeService.textSecondary(context),
                        ),
                      ),
                    ),
                  );
                }

                if (taskSnapshot.hasData && !taskSnapshot.data!.exists) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.assignment_late_outlined,
                            size: 44,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Tugas ini sudah dihapus.',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ThemeService.textPrimary(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final liveTask =
                    (taskSnapshot.hasData && taskSnapshot.data!.exists)
                    ? Task.fromFirestore(taskSnapshot.data!)
                    : widget.task;
                final completedBy = liveTask.completedBy;

                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _usersStream,
                  builder: (context, usersSnapshot) {
                    if (usersSnapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Gagal memuat daftar akun mahasiswa: ${usersSnapshot.error}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: ThemeService.textSecondary(context),
                            ),
                          ),
                        ),
                      );
                    }

                    if (usersSnapshot.connectionState ==
                            ConnectionState.waiting &&
                        !usersSnapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF0284C7),
                        ),
                      );
                    }

                    final Map<String, Map<String, dynamic>> registeredUsers =
                        {};
                    for (var userDoc in usersSnapshot.data?.docs ?? []) {
                      registeredUsers[userDoc.id] = userDoc.data();
                    }

                    final currentUserRole =
                        (registeredUsers[currentUserId]?['role'] ?? 'Mahasiswa')
                            .toString()
                            .trim()
                            .toLowerCase();
                    final isAdmin = currentUserRole == 'admin';

                    _scheduleOrphanCleanupIfNeeded(
                      isAdmin: isAdmin,
                      liveTask: liveTask,
                      taskFromCache:
                          !(taskSnapshot.hasData &&
                              !taskSnapshot.data!.metadata.isFromCache),
                      usersFromCache:
                          !(usersSnapshot.hasData &&
                              !usersSnapshot.data!.metadata.isFromCache),
                      registeredUsers: registeredUsers,
                    );

                    final query = _searchController.text.trim().toLowerCase();
                    final isSearching = query.isNotEmpty;

                    final registeredStudents = ClassData.buildRegisteredStudents(
                      registeredUsers,
                    );
                    final nimCounts = ClassData.countNormalizedNims(
                      registeredStudents,
                    );

                    bool isStudentDone(Map<String, String> mhs) {
                      final nimLower = (mhs['nim'] ?? '').trim().toLowerCase();
                      final isUniqueNim = (nimCounts[nimLower] ?? 0) <= 1;
                      return ClassData.isStudentCompleted(
                        mhs: mhs,
                        completedBy: completedBy,
                        allowNimMatch: isUniqueNim,
                      );
                    }

                    final allPendingStudents = registeredStudents
                        .where((mhs) => !isStudentDone(mhs))
                        .toList();

                    final filteredStudents = registeredStudents
                        .where((mhs) {
                          if (!isSearching) return true;
                          return mhs['nama']!.toLowerCase().contains(query) ||
                              mhs['nim']!.toLowerCase().contains(query) ||
                              (mhs['email'] ?? '').toLowerCase().contains(
                                query,
                              );
                        })
                        .toList();

                    final completedStudents = filteredStudents
                        .where(isStudentDone)
                        .toList();

                    final pendingStudents = filteredStudents
                        .where((mhs) => !isStudentDone(mhs))
                        .toList();

                    final totalRegisteredCount = registeredStudents.length;
                    final totalPendingCount = allPendingStudents.length;
                    final totalCompletedCount =
                        totalRegisteredCount - totalPendingCount;

                    final dynamicHeight =
                        (MediaQuery.of(context).size.height * 0.65).clamp(
                          420.0,
                          780.0,
                        );

                    Future<void> handleToggleStudent(
                      Map<String, String> mhs,
                      bool isCurrentlyCompleted,
                    ) async {
                      if (!isAdmin) return;
                      final studentName = mhs['nama'] ?? '';
                      final studentNim = mhs['nim'] ?? '';
                      final studentUid = mhs['uid'];
                      final messenger = ScaffoldMessenger.of(context);

                      try {
                        await TaskService.toggleStudentStatusByAdmin(
                          taskId: liveTask.id,
                          studentUid: studentUid,
                          studentNim: studentNim,
                          currentCompletedBy: completedBy,
                          registeredUsers: registeredUsers,
                          isCurrentlyCompleted: isCurrentlyCompleted,
                        );

                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              isCurrentlyCompleted
                                  ? '$studentName ditandai belum selesai.'
                                  : '$studentName ditandai selesai.',
                            ),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: isCurrentlyCompleted
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF10B981),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Gagal memperbarui status $studentName: $e',
                            ),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: const Color(0xFFEF4444),
                          ),
                        );
                      }
                    }

                    void handleDeleteStudent(Map<String, String> mhs) {
                      if (!isAdmin) return;
                      final studentUid = (mhs['uid'] ?? '').trim();
                      if (studentUid.isEmpty || studentUid == currentUserId) {
                        return;
                      }
                      final studentName = (mhs['nama'] ?? 'Mahasiswa').trim();
                      final studentNim = mhs['nim'];
                      final messenger = ScaffoldMessenger.of(context);

                      ConfirmRemoveStudentDialog.show(
                        context,
                        student: mhs,
                        onConfirm: () async {
                          try {
                            await TaskService.removeStudentFromClass(
                              studentUid: studentUid,
                              studentNim: studentNim,
                            );
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '$studentName dihapus dari daftar kelas TI-3E.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  backgroundColor: const Color(0xFF10B981),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Gagal menghapus $studentName: $e',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  backgroundColor: const Color(0xFFEF4444),
                                ),
                              );
                            }
                            rethrow;
                          }
                        },
                      );
                    }

                    return RefreshIndicator(
                      color: const Color(0xFF0284C7),
                      onRefresh: _refreshFromServer,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 900),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ReportHeaderCard(
                                  task: liveTask,
                                  totalCompleted: totalCompletedCount,
                                  totalPending: totalPendingCount,
                                  totalCount: totalRegisteredCount,
                                  isDark: isDark,
                                ),
                                if (isAdmin && totalPendingCount > 0) ...[
                                  const SizedBox(height: 16),
                                  _buildEmailReminderButton(
                                    context: context,
                                    task: liveTask,
                                    pendingStudents: allPendingStudents,
                                    registeredUsers: registeredUsers,
                                    totalPending: totalPendingCount,
                                  ),
                                ],
                                const SizedBox(height: 24),
                                ReportSearchBar(
                                  searchController: _searchController,
                                  onChanged: (_) => setState(() {}),
                                ),
                                const SizedBox(height: 20),
                                ReportTabBarWidget(
                                  tabController: _tabController,
                                  pendingCount: pendingStudents.length,
                                  completedCount: completedStudents.length,
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  height: dynamicHeight,
                                  child: TabBarView(
                                    controller: _tabController,
                                    children: [
                                      StudentReportList(
                                        students: pendingStudents,
                                        totalRegisteredCount:
                                            totalRegisteredCount,
                                        isCompleted: false,
                                        isSearching: isSearching,
                                        searchQuery: _searchController.text
                                            .trim(),
                                        onToggleStudent: isAdmin
                                            ? (mhs) =>
                                                  handleToggleStudent(mhs, false)
                                            : null,
                                        onDeleteStudent: isAdmin
                                            ? handleDeleteStudent
                                            : null,
                                      ),
                                      StudentReportList(
                                        students: completedStudents,
                                        totalRegisteredCount:
                                            totalRegisteredCount,
                                        isCompleted: true,
                                        isSearching: isSearching,
                                        searchQuery: _searchController.text
                                            .trim(),
                                        onToggleStudent: isAdmin
                                            ? (mhs) =>
                                                  handleToggleStudent(mhs, true)
                                            : null,
                                        onDeleteStudent: isAdmin
                                            ? handleDeleteStudent
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmailReminderButton({
    required BuildContext context,
    required Task task,
    required List<Map<String, String>> pendingStudents,
    required Map<String, Map<String, dynamic>> registeredUsers,
    required int totalPending,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            SendEmailReminderModal.show(
              context,
              task: task,
              pendingStudents: pendingStudents,
              registeredUsers: registeredUsers,
            );
          },
          borderRadius: BorderRadius.circular(14),
          splashColor: Colors.white.withValues(alpha: 0.16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.mark_email_unread_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kirim Pengingat Email ke Mahasiswa',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kirim notifikasi deadline ke $totalPending mahasiswa yang belum selesai',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 13,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
