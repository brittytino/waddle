import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/services/haptic_service.dart';
import '../../core/theme/app_colors.dart';
import '../../features/progress/state/progress_notifier.dart';

class P70BottomNavScaffold extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const P70BottomNavScaffold({super.key, required this.navigationShell});

  void _onTap(int branchIndex) {
    AppHaptics.lightImpact();
    navigationShell.goBranch(
      branchIndex,
      initialLocation: branchIndex == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressState = ref.watch(progressProvider);
    final streakCount = progressState.asData?.value.streak ?? 1;
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      body: Stack(
        children: [
          navigationShell,
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: _buildFloatingBar(context, streakCount, currentIndex),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBar(BuildContext context, int streakCount, int currentIndex) {
    final bg = AppColors.getSurface(context).withOpacity(0.88);
    final border = AppColors.getBorder(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Tab 0: Today
              _buildNavItem(
                context,
                icon: LucideIcons.layoutGrid,
                label: 'Today',
                isSelected: currentIndex == 0,
                onTap: () => _onTap(0),
              ),

              // Tab 1: Progress
              _buildNavItem(
                context,
                icon: LucideIcons.trendingUp,
                label: 'Progress',
                isSelected: currentIndex == 1,
                onTap: () => _onTap(1),
              ),

              // Center Mascot + Streak Badge
              GestureDetector(
                onTap: () {
                  AppHaptics.mediumImpact();
                  context.push('/checkin');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accentMuted,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.accentBorder, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.accent, width: 1.2),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'logo.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              LucideIcons.flame,
                              color: AppColors.accent,
                              size: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${streakCount}d',
                        style: TextStyle(fontFamily: 'Inter', color: AppColors.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Tab 2: History
              _buildNavItem(
                context,
                icon: LucideIcons.calendar,
                label: 'History',
                isSelected: currentIndex == 2,
                onTap: () => _onTap(2),
              ),

              // Tab 3: Reports
              _buildNavItem(
                context,
                icon: LucideIcons.fileText,
                label: 'Reports',
                isSelected: currentIndex == 3,
                onTap: () => _onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final activeColor = AppColors.accent;
    final inactiveColor = AppColors.getTextSecondary(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
