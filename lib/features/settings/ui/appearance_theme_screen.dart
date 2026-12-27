import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../state/settings_notifier.dart';

class AppearanceThemeScreen extends ConsumerWidget {
  const AppearanceThemeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final bg = AppColors.getBackground(context);
    final surface = AppColors.getSurface(context);
    final border = AppColors.getBorder(context);
    final primary = AppColors.getTextPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: primary),
          onPressed: () => context.pop(),
        ),
        backgroundColor: bg,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Appearance & Theme Engine',
              style: TextStyle(fontFamily: 'Inter', fontSize: 18,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),
            Text(
              'Customise UI, Themes & Haptics',
              style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                color: secondary,
              ),
            ),
          ],
        ),
      ),
      body: stateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (state) {
          final currentTheme = state.values['theme_mode'] ?? 'dark';
          final hapticsEnabled = (state.values['haptics_enabled'] ?? 'true') == 'true';

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const BouncingScrollPhysics(),
            children: [
              // Theme Live Preview Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AppColors.accent.withOpacity(0.4), width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(LucideIcons.eye, color: AppColors.accent, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'LIVE INTERFACE PREVIEW',
                              style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accentMuted,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.accentBorder, width: 1),
                          ),
                          child: Text(
                            currentTheme.toUpperCase(),
                            style: TextStyle(fontFamily: 'Inter', fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: currentTheme == 'amoled' ? Colors.black : surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.accent, width: 1.5),
                            ),
                            child: ClipOval(
                              child: Image.asset('logo.png', width: 46, height: 46, fit: BoxFit.cover),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Project 70 Operator',
                                  style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: primary,
                                  ),
                                ),
                                Text(
                                  '70 kg Mission Active • 🔥 21 Day Streak',
                                  style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                                    color: secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'COLOR SCHEME MODE',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  _buildThemeChip(
                    context,
                    label: 'Dark Mode',
                    icon: LucideIcons.moon,
                    isSelected: currentTheme == 'dark',
                    onTap: () {
                      AppHaptics.selectionClick();
                      notifier.setThemeMode('dark');
                    },
                  ),
                  _buildThemeChip(
                    context,
                    label: 'AMOLED Black',
                    icon: LucideIcons.circleDot,
                    isSelected: currentTheme == 'amoled',
                    onTap: () {
                      AppHaptics.selectionClick();
                      notifier.setThemeMode('amoled');
                    },
                  ),
                  _buildThemeChip(
                    context,
                    label: 'Light Mode',
                    icon: LucideIcons.sun,
                    isSelected: currentTheme == 'light',
                    onTap: () {
                      AppHaptics.selectionClick();
                      notifier.setThemeMode('light');
                    },
                  ),
                  _buildThemeChip(
                    context,
                    label: 'System Auto',
                    icon: LucideIcons.monitor,
                    isSelected: currentTheme == 'system',
                    onTap: () {
                      AppHaptics.selectionClick();
                      notifier.setThemeMode('system');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text(
                'INTERACTION PREFERENCES',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Haptic Feedback',
                          style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Tactile vibration on taps & check-in actions',
                          style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                            color: secondary,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: hapticsEnabled,
                      activeColor: AppColors.accent,
                      onChanged: (val) {
                        AppHaptics.mediumImpact();
                        notifier.setHapticsEnabled(val);
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildThemeChip(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final surface = AppColors.getSurface(context);
    final primary = AppColors.getTextPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentMuted : surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.getBorder(context),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.accent : secondary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? AppColors.accent : primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
