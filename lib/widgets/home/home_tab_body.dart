import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/task_model.dart';
import '../../services/theme_service.dart';
import '../../screens/profile_screen.dart';
import '../../utils/task_filter_helper.dart';
import '../schedule/schedule_section.dart';
import '../info/info_header.dart';
import 'urgent_deadline_timeline.dart';
import 'subject_distribution_widget.dart';
import 'home_search_filter_bar.dart';
import 'home_task_list_builder.dart';
import 'kbiz_hero_header.dart';
import '../metrics_grid_widget.dart';

class HomeTabBody extends StatelessWidget {
  final int mobileTabIndex;
  final String userName;
  final String userNim;
  final String userRole;
  final List<String> availableSubjects;
  final int total;
  final int pending;
  final int urgentCount;
  final int done;
  final List<Task> urgentTasks;
  final List<Task> allTasks;
  final List<Task> filteredTasks;
  final TextEditingController searchController;
  final String selectedFilter;
  final String selectedSubject;
  final ValueChanged<String> onSelectFilter;
  final ValueChanged<String> onSelectSubject;
  final VoidCallback onChanged;
  final VoidCallback onResetFilters;
  final ValueChanged<int> onSwitchTab;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenReports;
  final void Function(String name, String nim)? onProfileUpdated;

  const HomeTabBody({
    super.key,
    required this.mobileTabIndex,
    required this.userName,
    required this.userNim,
    required this.userRole,
    required this.availableSubjects,
    required this.total,
    required this.pending,
    required this.urgentCount,
    required this.done,
    required this.urgentTasks,
    required this.allTasks,
    required this.filteredTasks,
    required this.searchController,
    required this.selectedFilter,
    required this.selectedSubject,
    required this.onSelectFilter,
    required this.onSelectSubject,
    required this.onChanged,
    required this.onResetFilters,
    required this.onSwitchTab,
    required this.onOpenNotifications,
    required this.onOpenReports,
    this.onProfileUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    switch (mobileTabIndex) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Header + Floating Search Bar + Connected Folder-Tab Card
            KbizHeroHeader(
              userName: userName,
              userRole: userRole,
              total: total,
              pending: pending,
              urgentCount: urgentCount,
              done: done,
              urgentTasks: urgentTasks,
              searchController: searchController,
              onSearchChanged: onChanged,
              onOpenNotifications: onOpenNotifications,
              onSelectFilter: onSelectFilter,
              onOpenTasks: () => onSwitchTab(1),
            ),
            // Curved White Sheet (Stretches behind bottom nav bar cleanly)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0F172A) : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(0, 22, 0, 108),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (searchController.text.isNotEmpty) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.search_rounded,
                                        color: Color(0xFF0284C7),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Hasil Pencarian ("${searchController.text}")',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: ThemeService.textPrimary(
                                              context,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: onResetFilters,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: Color(0xFFEF4444),
                                  ),
                                  label: const Text(
                                    'Reset',
                                    style: TextStyle(
                                      color: Color(0xFFEF4444),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            HomeTaskListBuilder(
                              filteredTasks: TaskFilterHelper.filterTasks(
                                tasks: allTasks,
                                currentUserId:
                                    FirebaseAuth.instance.currentUser?.uid ??
                                    '',
                                currentUserNim: userNim,
                                searchQuery: searchController.text,
                                selectedSubject: 'Semua',
                                selectedFilter: 'Semua',
                                sortBy: 'deadline_asc',
                              ),
                              userRole: userRole,
                              userNim: userNim,
                              hasActiveFilters: true,
                              onResetFilters: onResetFilters,
                            ),
                            const SizedBox(height: 22),
                          ],
                          // Quick Shortcut Row (5 items matching reference)
                          MetricsGridWidget(
                            total: total,
                            pending: pending,
                            urgentCount: urgentCount,
                            done: done,
                            userRole: userRole,
                            onSelectFilter: (k) {
                              onSelectFilter(k);
                              onSwitchTab(1);
                            },
                            onOpenReports: onOpenReports,
                            onOpenSchedule: () => onSwitchTab(2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    // Ringkasan Kalender Akademik Resmi PNL
                    const UrgentDeadlineTimeline(),
                  ],
                ),
              ),
            ),
          ],
        );
      case 1:
        return Column(
          children: [
            HomeSearchFilterBar(
              searchController: searchController,
              selectedFilter: selectedFilter,
              selectedSubject: selectedSubject,
              subjects: availableSubjects,
              totalCount: total,
              pendingCount: (pending - urgentCount).clamp(0, total),
              urgentCount: urgentCount,
              doneCount: done,
              onFilterChanged: onSelectFilter,
              onSubjectChanged: onSelectSubject,
              onChanged: onChanged,
            ),
            const SizedBox(height: 18),
            HomeTaskListBuilder(
              filteredTasks: filteredTasks,
              userRole: userRole,
              userNim: userNim,
              hasActiveFilters:
                  searchController.text.isNotEmpty ||
                  selectedSubject != 'Semua' ||
                  selectedFilter != 'Semua',
              onResetFilters: onResetFilters,
            ),
            const SizedBox(height: 28),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoHeader(
              userName: userName,
              userRole: userRole,
              urgentTasks: urgentTasks,
              onOpenNotifications: onOpenNotifications,
            ),
            Transform.translate(
              offset: const Offset(0, -22),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const ScheduleSection(),
                    const SizedBox(height: 18),
                    SubjectDistributionWidget(
                      tasks: allTasks,
                      onSelectSubject: (subj) {
                        onSelectSubject(subj);
                        onSwitchTab(1);
                      },
                    ),
                    const SizedBox(height: 96),
                  ],
                ),
              ),
            ),
          ],
        );
      case 3:
        return ProfileScreen(
          completedTasksCount: done,
          pendingTasksCount: pending,
          totalTasksCount: total,
          onProfileUpdated: onProfileUpdated,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
