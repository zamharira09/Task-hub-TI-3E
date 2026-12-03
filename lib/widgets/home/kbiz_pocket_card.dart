import 'package:flutter/material.dart';

import '../../utils/app_tokens.dart';

class KbizPocketCard extends StatefulWidget {
  final int total;
  final int pending;
  final int urgentCount;
  final int done;
  final String userRole;
  final ValueChanged<String> onSelectFilter;
  final VoidCallback onOpenTasks;

  const KbizPocketCard({
    super.key,
    required this.total,
    required this.pending,
    required this.urgentCount,
    required this.done,
    required this.userRole,
    required this.onSelectFilter,
    required this.onOpenTasks,
  });

  @override
  State<KbizPocketCard> createState() => _KbizPocketCardState();
}

class _KbizPocketCardState extends State<KbizPocketCard> {
  int _selectedSubTab = 0;

  static const double _tabHeight = 38.0;
  static const double _bodyRadius = 18.0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.userRole == 'Admin';
    final subTabs = isAdmin
        ? ['Semua Tugas', 'Pending', 'Mendesak']
        : ['Belum Selesai', 'Selesai', 'Mendesak'];

    return CustomPaint(
      painter: _FolderCardPainter(
        activeIndex: _selectedSubTab,
        tabCount: subTabs.length,
        tabHeight: _tabHeight,
        radius: _bodyRadius,
        fillColor: const Color(0xFF09192B),
        borderColor: Colors.white.withValues(alpha: 0.13),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Connected Folder Tabs ──
          SizedBox(
            height: _tabHeight,
            child: Row(
              children: List.generate(subTabs.length, (idx) {
                final isSelected = _selectedSubTab == idx;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      AppHaptics.selection();
                      setState(() => _selectedSubTab = idx);
                    },
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          subTabs[idx],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.56),
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // ── Card Body ──
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              AppHaptics.light();
              _handleDetailNavigation(isAdmin);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: _buildStatusContent(isAdmin),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusContent(bool isAdmin) {
    final status = _resolveStatusData(isAdmin);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _ClassPassThumbnail(cardColor: status.cardColor),
        const SizedBox(width: 14),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: [...previousChildren, ?currentChild],
              );
            },
            child: Column(
              key: ValueKey('$_selectedSubTab-$isAdmin-${status.title}'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  status.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          Icons.chevron_right_rounded,
          color: Colors.white.withValues(alpha: 0.42),
          size: 20,
        ),
      ],
    );
  }

  _PocketStatusData _resolveStatusData(bool isAdmin) {
    final regularPending = (widget.pending - widget.urgentCount).clamp(
      0,
      widget.total,
    );

    if (isAdmin) {
      if (_selectedSubTab == 0) {
        if (widget.total == 0) {
          return const _PocketStatusData(
            title: 'Belum Ada Tugas Kelas',
            subtitle: 'Buat tugas baru untuk mahasiswa TI-3E.',
            cardColor: Color(0xFF0284C7),
          );
        }
        if (widget.pending == 0) {
          return _PocketStatusData(
            title: 'Semua Tugas Sudah Selesai',
            subtitle:
                'Seluruh ${widget.total} tugas kelas TI-3E telah dituntaskan.',
            cardColor: const Color(0xFF0284C7),
          );
        }
        return _PocketStatusData(
          title: '${widget.total} Tugas Terdata TI-3E',
          subtitle:
              '${widget.done} sudah selesai, ${widget.pending} masih berjalan.',
          cardColor: const Color(0xFF0284C7),
        );
      }

      if (_selectedSubTab == 1) {
        if (widget.pending == 0) {
          return const _PocketStatusData(
            title: 'Semua Tugas Sudah Selesai',
            subtitle: 'Tidak ada tugas yang tersisa untuk diselesaikan.',
            cardColor: Color(0xFF059669),
          );
        }
        if (regularPending == 0) {
          return _PocketStatusData(
            title: 'Semua Masuk Kategori Mendesak',
            subtitle: '${widget.urgentCount} tugas butuh perhatian segera.',
            cardColor: const Color(0xFFD97706),
          );
        }
        return _PocketStatusData(
          title: '$regularPending Tugas Tertunda',
          subtitle:
              'Tenggat masih di atas 24 jam (dari ${widget.total} tugas).',
          cardColor: const Color(0xFFD97706),
        );
      }

      if (widget.urgentCount == 0) {
        return const _PocketStatusData(
          title: 'Tidak Ada Deadline Dekat',
          subtitle: 'Semua tenggat pengumpulan masih di atas 24 jam.',
          cardColor: Color(0xFF0284C7),
        );
      }
      return _PocketStatusData(
        title: '${widget.urgentCount} Tugas Mendesak / Terlewat',
        subtitle: 'Batas waktu ≤ 24 jam atau sudah terlewat.',
        cardColor: const Color(0xFFDC2626),
      );
    }

    if (_selectedSubTab == 0) {
      if (widget.total == 0) {
        return const _PocketStatusData(
          title: 'Belum Ada Tugas Kelas',
          subtitle: 'Tugas praktikum TI-3E akan tampil di sini.',
          cardColor: Color(0xFF0284C7),
        );
      }
      if (widget.pending == 0) {
        return _PocketStatusData(
          title: 'Semua Tugas Kamu Beres',
          subtitle: 'Seluruh ${widget.total} tugas kelas TI-3E telah selesai.',
          cardColor: const Color(0xFF059669),
        );
      }
      return _PocketStatusData(
        title: '${widget.pending} Tugas Perlu Dikerjakan',
        subtitle:
            '${widget.done} dari ${widget.total} tugas sudah kamu selesaikan.',
        cardColor: const Color(0xFF0284C7),
      );
    }

    if (_selectedSubTab == 1) {
      if (widget.done == 0) {
        return const _PocketStatusData(
          title: 'Belum Ada Tugas Selesai',
          subtitle: 'Tandai tugas selesai setelah kamu kumpulkan.',
          cardColor: Color(0xFF0284C7),
        );
      }
      return _PocketStatusData(
        title: '${widget.done} Tugas Sudah Selesai',
        subtitle: 'Dari total ${widget.total} tugas praktikum TI-3E.',
        cardColor: const Color(0xFF059669),
      );
    }

    if (widget.urgentCount == 0) {
      return const _PocketStatusData(
        title: 'Deadline Masih Aman',
        subtitle: 'Tidak ada tugas dengan tenggat ≤ 24 jam atau terlewat.',
        cardColor: Color(0xFF0284C7),
      );
    }
    return _PocketStatusData(
      title: '${widget.urgentCount} Tugas Mendesak / Terlewat',
      subtitle: 'Tenggat ≤ 24 jam atau sudah melewati batas waktu.',
      cardColor: const Color(0xFFDC2626),
    );
  }

  void _handleDetailNavigation(bool isAdmin) {
    if (_selectedSubTab == 0) {
      widget.onSelectFilter('Semua');
    } else if (_selectedSubTab == 1) {
      widget.onSelectFilter(isAdmin ? 'Tertunda' : 'Selesai');
    } else {
      widget.onSelectFilter('Segera');
    }
    widget.onOpenTasks();
  }
}

/// Vector painter for the connected folder-tab card outline & fill
class _FolderCardPainter extends CustomPainter {
  final int activeIndex;
  final int tabCount;
  final double tabHeight;
  final double radius;
  final Color fillColor;
  final Color borderColor;

  _FolderCardPainter({
    required this.activeIndex,
    required this.tabCount,
    required this.tabHeight,
    required this.radius,
    required this.fillColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final th = tabHeight;
    final r = radius;
    final tabR = 14.0;
    final tabW = w / tabCount;

    final double leftX = activeIndex * tabW;
    final double rightX = (activeIndex + 1) * tabW;

    final path = Path();

    if (activeIndex == 0) {
      path.moveTo(0, th);
      path.lineTo(0, tabR);
      path.quadraticBezierTo(0, 0, tabR, 0);
      path.lineTo(rightX - tabR, 0);
      path.quadraticBezierTo(rightX, 0, rightX, tabR);
      path.lineTo(rightX, th - 10);
      path.quadraticBezierTo(rightX, th, rightX + 10, th);
      path.lineTo(w - r, th);
      path.quadraticBezierTo(w, th, w, th + r);
    } else if (activeIndex == tabCount - 1) {
      path.moveTo(0, th + r);
      path.quadraticBezierTo(0, th, r, th);
      path.lineTo(leftX - 10, th);
      path.quadraticBezierTo(leftX, th, leftX, th - 10);
      path.lineTo(leftX, tabR);
      path.quadraticBezierTo(leftX, 0, leftX + tabR, 0);
      path.lineTo(w - tabR, 0);
      path.quadraticBezierTo(w, 0, w, tabR);
    } else {
      path.moveTo(0, th + r);
      path.quadraticBezierTo(0, th, r, th);
      path.lineTo(leftX - 10, th);
      path.quadraticBezierTo(leftX, th, leftX, th - 10);
      path.lineTo(leftX, tabR);
      path.quadraticBezierTo(leftX, 0, leftX + tabR, 0);
      path.lineTo(rightX - tabR, 0);
      path.quadraticBezierTo(rightX, 0, rightX, tabR);
      path.lineTo(rightX, th - 10);
      path.quadraticBezierTo(rightX, th, rightX + 10, th);
      path.lineTo(w - r, th);
      path.quadraticBezierTo(w, th, w, th + r);
    }

    path.lineTo(w, h - r);
    path.quadraticBezierTo(w, h, w - r, h);
    path.lineTo(r, h);
    path.quadraticBezierTo(0, h, 0, h - r);
    path.close();

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _FolderCardPainter oldDelegate) {
    return oldDelegate.activeIndex != activeIndex ||
        oldDelegate.tabCount != tabCount ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}

class _PocketStatusData {
  final String title;
  final String subtitle;
  final Color cardColor;

  const _PocketStatusData({
    required this.title,
    required this.subtitle,
    required this.cardColor,
  });
}

class _ClassPassThumbnail extends StatelessWidget {
  final Color cardColor;

  const _ClassPassThumbnail({required this.cardColor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.rotate(
            angle: 0.08,
            child: Container(
              width: 58,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF142B43),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 0.8,
                ),
              ),
            ),
          ),
          Transform.rotate(
            angle: -0.05,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 62,
              height: 44,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.22),
                  width: 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.30),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.2),
                child: Stack(
                  children: [
                    Positioned(
                      right: -12,
                      bottom: -14,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 5,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 9,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.32),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'SEM 5',
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.88,
                                      ),
                                      fontSize: 7.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.bottomLeft,
                              child: Text(
                                'TI-3E',
                                maxLines: 1,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.3,
                                  height: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
