import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'add_task_screen.dart';
import 'auth_screen.dart';
import 'task_report_screen.dart';
import '../models/student_model.dart';
import '../models/task_model.dart';
import '../services/theme_service.dart';
import '../services/task_service.dart';
import '../utils/task_filter_helper.dart';
import '../utils/app_tokens.dart';
import '../utils/subject_helper.dart';
import '../widgets/common/app_shimmer.dart';
import '../widgets/top_app_bar_widget.dart';
import '../widgets/dialogs/confirm_delete_dialog.dart';
import '../widgets/dialogs/notification_center_modal.dart';
import '../widgets/dialogs/task_detail_modal.dart';
import '../widgets/dialogs/task_sort_filter_modal.dart';
import '../widgets/dialogs/urgent_deadline_dialog.dart';
import '../widgets/home/home_tab_body.dart';
import '../widgets/home/home_bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Semua';
  String _selectedSubject = 'Semua';
  String _sortBy = 'deadline_asc';
  String _userRole = 'Mahasiswa';
  String _userName = '';
  String _userNim = '';
  bool _hasShownUrgentAlert = false;
  bool _isCheckingUrgentAlert = false;
  bool _isCheckingReminders = false;
  bool _isProfileLoaded = false;
  int _mobileTabIndex = 0;
  late Stream<QuerySnapshot> _tasksStream;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;
  bool _isHandlingDeletedAccount = false;
  Timer? _reminderTimer;
  List<Task> _latestTasks = const [];

  @override
  void initState() {
    super.initState();
    _tasksStream = TaskService.getTasksStream();
    _subscribeUserProfile();
    _loadUserProfile();
    _reminderTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (mounted && _latestTasks.isNotEmpty) {
        _checkAndTriggerTimedReminders(_latestTasks);
      }
    });
  }

  @override
  void dispose() {
    _profileSub?.cancel();
    _reminderTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _subscribeUserProfile() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    _profileSub?.cancel();
    _profileSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen(
          (doc) => _applyUserDocSnapshot(doc, user),
          onError: (e) => debugPrint('Listener profil terhenti: $e'),
        );
  }

  Future<void> _signOutDeletedAccount() async {
    if (_isHandlingDeletedAccount || !mounted) return;
    _isHandlingDeletedAccount = true;
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    if (!mounted) return;
    navigator.pushAndRemoveUntil(
      AppPageTransitions.slideFade(const AuthScreen()),
      (route) => false,
    );
    messenger.showSnackBar(
      SnackBar(
        content: const Text(
          'Akun Anda sudah dihapus atau tidak terdaftar lagi di kelas TI-3E.',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: const Color(0xFFEF4444),
      ),
    );
  }

  void _applyUserDocSnapshot(
    DocumentSnapshot<Map<String, dynamic>> doc,
    User user,
  ) {
    if (!mounted) return;
    final data = doc.data() ?? const <String, dynamic>{};
    final isRemoved = !doc.exists || ClassData.isMarkedDeleted(data);
    if (!doc.metadata.isFromCache &&
        !doc.metadata.hasPendingWrites &&
        isRemoved) {
      _signOutDeletedAccount();
      return;
    }
    if (!doc.exists || ClassData.isMarkedDeleted(data)) return;

    final rawRole = (data['role'] ?? 'Mahasiswa').toString().trim();
    final normalizedRole = rawRole.toLowerCase() == 'admin'
        ? 'Admin'
        : 'Mahasiswa';
    final extractedName = ClassData.extractName(data);
    final extractedNim = ClassData.extractNim(data);
    setState(() {
      _userRole = normalizedRole;
      _userName = extractedName.isNotEmpty
          ? extractedName
          : (user.displayName ?? '');
      _userNim = extractedNim.isNotEmpty
          ? extractedNim
          : (normalizedRole == 'Admin' ? 'ADM-TI3E' : '');
      _isProfileLoaded = true;
    });
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get(const GetOptions(source: Source.serverAndCache));
        if (mounted) {
          _applyUserDocSnapshot(doc, user);
          if (doc.exists &&
              !ClassData.isMarkedDeleted(
                doc.data() ?? const <String, dynamic>{},
              )) {
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('Gagal memuat profil pengguna: $e');
    }
    if (mounted && !_isHandlingDeletedAccount) {
      setState(() {
        final user = FirebaseAuth.instance.currentUser;
        if (_userName.isEmpty) {
          _userName = user?.displayName ?? '';
        }
        _isProfileLoaded = true;
      });
    }
  }

  void _openNotifications(List<Task> urgentTasks) {
    NotificationCenterModal.show(
      context,
      urgentTasks,
      userRole: _userRole,
      userNim: _userNim,
      onSelectTask: (task) {
        TaskDetailModal.show(
          context,
          task: task,
          userRole: _userRole,
          userNim: _userNim,
          onDeleteTask: () => ConfirmDeleteDialog.show(context, task),
        );
      },
    );
  }

  Future<bool> _isNotifEnabledForCurrentUser(
    SharedPreferences prefs,
    String uid,
  ) async {
    if (uid.isNotEmpty) {
      return prefs.getBool('user_notif_enabled_$uid') ??
          prefs.getBool('user_notif_enabled') ??
          true;
    }
    return prefs.getBool('user_notif_enabled') ?? true;
  }

  Future<void> _checkAndShowUrgentPopup(List<Task> urgentTasks) async {
    if (!_isProfileLoaded ||
        _userRole == 'Admin' ||
        _hasShownUrgentAlert ||
        _isCheckingUrgentAlert ||
        urgentTasks.isEmpty) {
      return;
    }
    _isCheckingUrgentAlert = true;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final prefs = await SharedPreferences.getInstance();
      final notifEnabled = await _isNotifEnabledForCurrentUser(prefs, uid);
      if (!notifEnabled) return;
      _hasShownUrgentAlert = true;
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        UrgentDeadlineDialog.show(
          context,
          urgentTasks: urgentTasks,
          onOpenNotifications: () => _openNotifications(urgentTasks),
        );
      });
    } catch (_) {
      // Abaikan kegagalan pembacaan preferensi notifikasi lokal
    } finally {
      _isCheckingUrgentAlert = false;
    }
  }

  /// Evaluasi reminderTiming tugas aktif saat aplikasi terbuka & tampilkan pengingat in-app sekali per window
  Future<void> _checkAndTriggerTimedReminders(List<Task> tasks) async {
    if (!_isProfileLoaded ||
        _userRole == 'Admin' ||
        _isCheckingReminders ||
        tasks.isEmpty) {
      return;
    }
    _isCheckingReminders = true;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (uid.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final notifEnabled = await _isNotifEnabledForCurrentUser(prefs, uid);
      if (!notifEnabled) return;

      final now = DateTime.now();
      for (final t in tasks) {
        if (t.isCompletedForUser(uid, _userNim)) continue;
        if (!t.isWithinReminderWindow(now)) continue;

        final reminderKey =
            'triggered_reminder_${uid}_${t.id}_${t.reminderTiming}';
        if (prefs.getBool(reminderKey) == true) continue;

        await prefs.setBool(reminderKey, true);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            duration: const Duration(seconds: 5),
            content: Row(
              children: [
                const Icon(
                  Icons.notifications_active_rounded,
                  color: Color(0xFF38BDF8),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pengingat (${t.reminderTimingLabel}): "${t.title}" — ${SubjectHelper.getTimeRemaining(t.deadline)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: 'Lihat',
              textColor: const Color(0xFF38BDF8),
              onPressed: () {
                TaskDetailModal.show(
                  context,
                  task: t,
                  userRole: _userRole,
                  userNim: _userNim,
                );
              },
            ),
          ),
        );
        break;
      }
    } catch (_) {
      // Abaikan kegagalan penyimpanan state pengingat lokal
    } finally {
      _isCheckingReminders = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeModeNotifier,
      builder: (context, themeMode, _) {
        final isDark = ThemeService.isDarkMode(context);
        final topNavyBg = isDark
            ? const Color(0xFF0A192F)
            : const Color(0xFF082032);

        return StreamBuilder<QuerySnapshot>(
          stream: _tasksStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: topNavyBg,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                ),
                child: Scaffold(
                  primary: false,
                  backgroundColor: ThemeService.scaffoldBg(context),
                  body: SafeArea(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              size: 48,
                              color: Color(0xFFEF4444),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Gagal memuat data tugas',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: ThemeService.textPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: ThemeService.textSecondary(context),
                              ),
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: () {
                                AppHaptics.light();
                                setState(
                                  () => _tasksStream =
                                      TaskService.getTasksStream(),
                                );
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Coba Lagi'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0284C7),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: topNavyBg,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                ),
                child: Scaffold(
                  primary: false,
                  backgroundColor: topNavyBg,
                  body: Column(
                    children: [
                      TopAppBarWidget(
                        userName: _userName,
                        userRole: _userRole,
                        urgentTasks: const [],
                        onOpenNotifications: () {},
                        searchController: _searchController,
                        onChanged: () {},
                        onTapFilter: () {},
                      ),
                      Expanded(
                        child: Container(
                          color: ThemeService.scaffoldBg(context),
                          child: const HomeLoadingSkeleton(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
            final tasks = TaskFilterHelper.parseTasks(docs)
              ..sort((a, b) => a.deadline.compareTo(b.deadline));
            _latestTasks = tasks;

            final total = tasks.length;
            final done = tasks
                .where((t) => t.isCompletedForUser(currentUserId, _userNim))
                .length;
            final pending = total - done;
            final urgentTasks = tasks.where((t) {
              final isDone = t.isCompletedForUser(currentUserId, _userNim);
              return TaskFilterHelper.isUrgent(t.deadline, isDone) ||
                  TaskFilterHelper.isOverdue(t.deadline, isDone);
            }).toList()..sort((a, b) => a.deadline.compareTo(b.deadline));

            if (_isProfileLoaded &&
                _userRole != 'Admin' &&
                urgentTasks.isNotEmpty) {
              _checkAndShowUrgentPopup(urgentTasks);
            }
            if (_isProfileLoaded && _userRole != 'Admin' && tasks.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _checkAndTriggerTimedReminders(tasks);
              });
            }

            final subjectsSet = <String>{'Semua'};
            for (var t in tasks) {
              if (t.subject.isNotEmpty) subjectsSet.add(t.subject);
            }
            final effectiveSubject = subjectsSet.contains(_selectedSubject)
                ? _selectedSubject
                : 'Semua';

            final filtered = TaskFilterHelper.filterTasks(
              tasks: tasks,
              currentUserId: currentUserId,
              currentUserNim: _userNim,
              searchQuery: _searchController.text,
              selectedSubject: effectiveSubject,
              selectedFilter: _selectedFilter,
              sortBy: _sortBy,
            );

            return PopScope(
              canPop: _mobileTabIndex == 0 && _searchController.text.isEmpty,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) return;
                if (_searchController.text.isNotEmpty) {
                  setState(() => _searchController.clear());
                } else if (_mobileTabIndex != 0) {
                  setState(() => _mobileTabIndex = 0);
                }
              },
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: topNavyBg,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                ),
                child: Scaffold(
                  primary: false,
                  extendBody: true,
                  backgroundColor: topNavyBg,
                  bottomNavigationBar: HomeBottomNavBar(
                    currentIndex: _mobileTabIndex,
                    onTap: (idx) {
                      AppHaptics.selection();
                      setState(() => _mobileTabIndex = idx);
                    },
                    userRole: _userRole,
                    onAddTask: _userRole == 'Admin'
                        ? () => AppPageTransitions.push(
                            context,
                            const AddTaskScreen(),
                          )
                        : null,
                  ),
                  body: _mobileTabIndex == 0
                      ? RefreshIndicator(
                          color: AppColors.accentBlue,
                          onRefresh: () async {
                            AppHaptics.light();
                            await _loadUserProfile();
                            if (mounted) setState(() {});
                          },
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                padding: EdgeInsets.zero,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: IntrinsicHeight(
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 280,
                                      ),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      transitionBuilder: (child, animation) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0, 0.03),
                                              end: Offset.zero,
                                            ).animate(animation),
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: KeyedSubtree(
                                        key: ValueKey<int>(_mobileTabIndex),
                                        child: _buildHomeTabBody(
                                          subjects: subjectsSet.toList(),
                                          effectiveSubject: effectiveSubject,
                                          total: total,
                                          pending: pending,
                                          urgentCount: urgentTasks.length,
                                          done: done,
                                          tasks: tasks,
                                          filtered: filtered,
                                          urgentTasks: urgentTasks,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : Column(
                          children: [
                            if (_mobileTabIndex != 2)
                              TopAppBarWidget(
                                userName: _userName,
                                userRole: _userRole,
                                urgentTasks: urgentTasks,
                                onOpenNotifications: () =>
                                    _openNotifications(urgentTasks),
                                searchController: _mobileTabIndex == 1
                                    ? _searchController
                                    : null,
                                title: _mobileTabIndex == 3
                                    ? 'Profil Akun'
                                    : null,
                                titleIcon: _mobileTabIndex == 3
                                    ? Icons.manage_accounts_rounded
                                    : null,
                                showDateChip: _mobileTabIndex == 3,
                                onChanged: () => setState(() {}),
                                onTapFilter: () {
                                  TaskSortFilterModal.show(
                                    context,
                                    currentSort: _sortBy,
                                    currentFilter: _selectedFilter,
                                    onApplySort: (s) =>
                                        setState(() => _sortBy = s),
                                    onApplyFilter: (f) => setState(() {
                                      _selectedFilter = f;
                                      _mobileTabIndex = 1;
                                    }),
                                    onOpenCalendar: () =>
                                        setState(() => _mobileTabIndex = 2),
                                  );
                                },
                              ),
                            Expanded(
                              child: Container(
                                color: ThemeService.scaffoldBg(context),
                                child: RefreshIndicator(
                                  color: AppColors.accentBlue,
                                  onRefresh: () async {
                                    AppHaptics.light();
                                    await _loadUserProfile();
                                    if (mounted) setState(() {});
                                  },
                                  child: SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(
                                          parent: BouncingScrollPhysics(),
                                        ),
                                    padding: _mobileTabIndex == 2
                                        ? EdgeInsets.zero
                                        : const EdgeInsets.fromLTRB(
                                            16,
                                            16,
                                            16,
                                            108,
                                          ),
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 280,
                                      ),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      transitionBuilder: (child, animation) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0, 0.03),
                                              end: Offset.zero,
                                            ).animate(animation),
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: KeyedSubtree(
                                        key: ValueKey<int>(_mobileTabIndex),
                                        child: _buildHomeTabBody(
                                          subjects: subjectsSet.toList(),
                                          effectiveSubject: effectiveSubject,
                                          total: total,
                                          pending: pending,
                                          urgentCount: urgentTasks.length,
                                          done: done,
                                          tasks: tasks,
                                          filtered: filtered,
                                          urgentTasks: urgentTasks,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHomeTabBody({
    required List<String> subjects,
    required String effectiveSubject,
    required int total,
    required int pending,
    required int urgentCount,
    required int done,
    required List<Task> tasks,
    required List<Task> filtered,
    required List<Task> urgentTasks,
  }) {
    return HomeTabBody(
      mobileTabIndex: _mobileTabIndex,
      userName: _userName,
      userNim: _userNim,
      userRole: _userRole,
      availableSubjects: subjects,
      total: total,
      pending: pending,
      urgentCount: urgentCount,
      done: done,
      urgentTasks: urgentTasks,
      allTasks: tasks,
      filteredTasks: filtered,
      searchController: _searchController,
      selectedFilter: _selectedFilter,
      selectedSubject: effectiveSubject,
      onSelectFilter: (k) {
        AppHaptics.light();
        setState(() {
          _selectedFilter = k;
          _mobileTabIndex = 1;
        });
      },
      onSelectSubject: (s) {
        AppHaptics.light();
        setState(() {
          _selectedSubject = s;
          _mobileTabIndex = 1;
        });
      },
      onChanged: () => setState(() {}),
      onResetFilters: () {
        AppHaptics.light();
        setState(() {
          _searchController.clear();
          _selectedSubject = 'Semua';
          _selectedFilter = 'Semua';
        });
      },
      onSwitchTab: (idx) {
        AppHaptics.selection();
        setState(() => _mobileTabIndex = idx);
      },
      onOpenNotifications: () => _openNotifications(urgentTasks),
      onProfileUpdated: (name, nim) => setState(() {
        _userName = name;
        _userNim = nim;
      }),
      onOpenReports: () {
        if (tasks.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Belum ada tugas untuk dilaporkan.')),
          );
          return;
        }
        if (tasks.length == 1) {
          AppPageTransitions.push(context, TaskReportScreen(task: tasks.first));
          return;
        }
        _showReportTaskPicker(tasks);
      },
    );
  }

  void _showReportTaskPicker(List<Task> tasks) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: ThemeService.cardBg(ctx),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ThemeService.borderColor(ctx),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Tugas untuk Rekap',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: ThemeService.textPrimary(ctx),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih salah satu tugas untuk melihat status pengumpulan kelas',
                style: TextStyle(
                  fontSize: 12,
                  color: ThemeService.textSecondary(ctx),
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.45,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: tasks.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final t = tasks[idx];
                    return Material(
                      color: ThemeService.inputBg(ctx),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: ThemeService.borderColor(ctx)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          if (!mounted) return;
                          AppPageTransitions.push(
                            context,
                            TaskReportScreen(task: t),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.subject,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0284C7),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      t.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: ThemeService.textPrimary(ctx),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: ThemeService.textSecondary(ctx),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
