import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/task_model.dart';
import '../../utils/app_tokens.dart';
import 'kbiz_pocket_card.dart';

class KbizHeroHeader extends StatefulWidget {
  final String userName;
  final String userRole;
  final int total;
  final int pending;
  final int urgentCount;
  final int done;
  final List<Task> urgentTasks;
  final TextEditingController? searchController;
  final VoidCallback? onSearchChanged;
  final VoidCallback? onOpenNotifications;
  final ValueChanged<String> onSelectFilter;
  final VoidCallback onOpenTasks;

  const KbizHeroHeader({
    super.key,
    required this.userName,
    required this.userRole,
    required this.total,
    required this.pending,
    required this.urgentCount,
    required this.done,
    required this.urgentTasks,
    this.searchController,
    this.onSearchChanged,
    this.onOpenNotifications,
    required this.onSelectFilter,
    required this.onOpenTasks,
  });

  @override
  State<KbizHeroHeader> createState() => _KbizHeroHeaderState();
}

class _KbizHeroHeaderState extends State<KbizHeroHeader> {
  int _heroPhotoIndex = 0;
  late final PageController _pageController;
  Timer? _autoSlideTimer;

  static const List<String> _heroPhotos = [
    'assets/class_photo.jpg',
    'assets/class_photo_2.jpg',
    'assets/class_photo_3.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final nextIndex = (_heroPhotoIndex + 1) % _heroPhotos.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _goToPage(int index) {
    if (!mounted || !_pageController.hasClients) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
    _startAutoSlide();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.userRole == 'Admin';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topNavyColor = isDark
        ? const Color(0xFF0A192F)
        : const Color(0xFF082032);
    final mediaTop = MediaQuery.of(context).viewPadding.top > 0
        ? MediaQuery.of(context).viewPadding.top
        : MediaQuery.of(context).padding.top;
    final topPadding = mediaTop > 0 ? mediaTop + 4.0 : 14.0;

    final displayName = widget.userName.isNotEmpty
        ? widget.userName
        : (isAdmin ? 'Admin TI-3E' : 'Mahasiswa TI-3E');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: topNavyColor,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
        width: double.infinity,
        color: topNavyColor,
        child: Stack(
          children: [
            // ── Top Atmospheric Class Photo Slider with Dark Vignette ──
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 285,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ScrollConfiguration(
                    behavior: const MaterialScrollBehavior().copyWith(
                      dragDevices: const {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      itemCount: _heroPhotos.length,
                      onPageChanged: (index) {
                        setState(() => _heroPhotoIndex = index);
                        _startAutoSlide();
                      },
                      itemBuilder: (context, index) {
                        return SizedBox.expand(
                          child: Align(
                            alignment: Alignment.topRight,
                            child: FractionallySizedBox(
                              widthFactor: 0.78,
                              heightFactor: 1.0,
                              child: Image.asset(
                                _heroPhotos[index],
                                fit: BoxFit.cover,
                                alignment: const Alignment(0, -0.05),
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Left-to-right vignette: solid #082032 left -> reveals photo right
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: const [0.0, 0.36, 0.68, 1.0],
                          colors: [
                            topNavyColor,
                            topNavyColor,
                            topNavyColor.withValues(alpha: 0.48),
                            topNavyColor.withValues(alpha: 0.18),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Top & bottom vertical fade into #082032 (seamless under status bar)
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.24, 0.65, 1.0],
                          colors: [
                            topNavyColor,
                            topNavyColor.withValues(alpha: 0.08),
                            topNavyColor.withValues(alpha: 0.58),
                            topNavyColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Foreground Content ──
            Padding(
              padding: EdgeInsets.fromLTRB(16, topPadding, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Top Floating Search & Utility Bar
                  _buildTopBar(context, isAdmin),

                  const SizedBox(height: 22),

                  // 2. Hero Brand Title + Tagline (non-blocking for horizontal swipes)
                  IgnorePointer(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TaskHub TI-3E',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Halo, $displayName · Semester 5',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.84),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // 3. Interactive Hero Photo Dots
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(_heroPhotos.length, (i) {
                        final active = _heroPhotoIndex == i;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            AppHaptics.selection();
                            _goToPage(i);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 3,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: active ? 16 : 5,
                              height: 4,
                              decoration: BoxDecoration(
                                color: active
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 4. Connected Dark Folder-Tab Card
                  KbizPocketCard(
                    total: widget.total,
                    pending: widget.pending,
                    urgentCount: widget.urgentCount,
                    done: widget.done,
                    userRole: widget.userRole,
                    onSelectFilter: widget.onSelectFilter,
                    onOpenTasks: widget.onOpenTasks,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isAdmin) {
    return Row(
      children: [
        // Left TaskHub brand mark (non-interactive)
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF0284C7),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.20),
              width: 1,
            ),
          ),
          child: const Icon(
            Icons.task_alt_rounded,
            color: Colors.white,
            size: 21,
          ),
        ),
        const SizedBox(width: 10),

        // Right unified dark translucent search + utility pill
        Expanded(
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF0A1624).withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: widget.searchController != null
                      ? ValueListenableBuilder<TextEditingValue>(
                          valueListenable: widget.searchController!,
                          builder: (_, val, _) {
                            return Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: widget.searchController,
                                    onChanged: (_) =>
                                        widget.onSearchChanged?.call(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    cursorColor: const Color(0xFF38BDF8),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                      hintText: 'Cari tugas TI-3E...',
                                      hintStyle: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.62,
                                        ),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                                if (val.text.isNotEmpty)
                                  GestureDetector(
                                    onTap: () {
                                      widget.searchController!.clear();
                                      widget.onSearchChanged?.call();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 4),
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 15,
                                        color: Colors.white.withValues(
                                          alpha: 0.75,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        )
                      : Text(
                          'Cari tugas TI-3E...',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.62),
                            fontSize: 12.5,
                          ),
                        ),
                ),

                // Divider + Bell + Role Chip
                Container(
                  width: 1,
                  height: 18,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: Colors.white.withValues(alpha: 0.18),
                ),

                // Notification bell
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    AppHaptics.light();
                    widget.onOpenNotifications?.call();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(
                          Icons.notifications_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        if (widget.urgentTasks.isNotEmpty)
                          Positioned(
                            right: -2,
                            top: -2,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF0A1624),
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                Container(
                  width: 1,
                  height: 18,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: Colors.white.withValues(alpha: 0.18),
                ),

                // Compact Role Chip (non-interactive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isAdmin
                        ? const Color(0xFFF59E0B).withValues(alpha: 0.22)
                        : const Color(0xFF0284C7).withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isAdmin ? 'Admin' : 'TI-3E',
                    style: TextStyle(
                      color: isAdmin
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFFBAE6FD),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
