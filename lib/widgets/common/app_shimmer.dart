import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../services/theme_service.dart';
import '../../utils/app_tokens.dart';

/// Dark-mode aware base shimmer wrapper
class AppShimmer extends StatelessWidget {
  final Widget child;

  const AppShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeService.isDarkMode(context);

    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
      highlightColor: isDark
          ? const Color(0xFF334155)
          : const Color(0xFFF8FAFC),
      period: const Duration(milliseconds: 1400),
      child: child,
    );
  }
}

/// A versatile skeleton placeholder container
class AppShimmerBox extends StatelessWidget {
  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  const AppShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? AppRadius.rMd,
      ),
    );
  }
}

/// Complete skeleton view for Home Screen while tasks/data is loading
class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Banner Skeleton
            const AppShimmerBox(height: 180, borderRadius: AppRadius.rXl),
            const SizedBox(height: 20),

            // Metrics row title placeholder
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                AppShimmerBox(
                  width: 130,
                  height: 22,
                  borderRadius: AppRadius.rXs,
                ),
                AppShimmerBox(
                  width: 80,
                  height: 22,
                  borderRadius: AppRadius.rXs,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 4 Metrics Cards Skeleton
            Row(
              children: List.generate(
                4,
                (index) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: const AppShimmerBox(
                      height: 105,
                      borderRadius: AppRadius.rLg,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Subject Chips Skeleton
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Row(
                children: List.generate(
                  4,
                  (index) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: AppShimmerBox(
                      width: 90 + (index * 15),
                      height: 36,
                      borderRadius: AppRadius.rLg,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 3 Task Cards Skeleton
            ...List.generate(
              3,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: const AppShimmerBox(
                  height: 125,
                  borderRadius: AppRadius.rLg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for Profile Screen
class ProfileLoadingSkeleton extends StatelessWidget {
  const ProfileLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          children: [
            // Avatar and Name Card
            const AppShimmerBox(height: 220, borderRadius: AppRadius.rXl),
            const SizedBox(height: 16),

            // Stats Row
            Row(
              children: List.generate(
                3,
                (index) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: index < 2 ? 10 : 0),
                    child: const AppShimmerBox(
                      height: 95,
                      borderRadius: AppRadius.rLg,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Info sections
            ...List.generate(
              3,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: const AppShimmerBox(
                  height: 70,
                  borderRadius: AppRadius.rMd,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
