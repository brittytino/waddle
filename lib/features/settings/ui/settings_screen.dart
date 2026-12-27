import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../state/settings_notifier.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(settingsProvider);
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
              'Personal Operating System',
              style: TextStyle(fontFamily: 'Inter', fontSize: 18,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),
            Text(
              'Customised for ${stateAsync.asData?.value.userName ?? 'You'}',
              style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                color: secondary,
              ),
            ),
          ],
        ),
      ),
      body: stateAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (state) {
          final targetWeight = state.targetWeightKg.toStringAsFixed(1);
          final startWeight = state.startWeightKg.toStringAsFixed(1);

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const BouncingScrollPhysics(),
            children: [
              // User Profile Header Card with Mascot PNG
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AppColors.accent.withOpacity(0.4), width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.accent, width: 2),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'logo.png',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            LucideIcons.user,
                            color: AppColors.accent,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.userName,
                            style: TextStyle(fontFamily: 'Inter', fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          RichText(
                            text: TextSpan(
                              style: TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600),
                              children: [
                                const TextSpan(text: 'Mission: ', style: TextStyle(color: AppColors.accent)),
                                TextSpan(text: '$startWeight kg → $targetWeight kg', style: TextStyle(color: primary)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Discipline • Growth • Identity-First',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                              color: secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // SECTION 1: CORE TARGETS & IDENTITY
              Text(
                'CORE TARGETS & IDENTITY',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    _buildNavTile(
                      context,
                      icon: LucideIcons.user,
                      iconColor: AppColors.accent,
                      title: 'Personal Profile & Identity',
                      subtitle: 'Revisit your Why Manifesto and personal mission statement.',
                      onTap: () => context.push('/settings/personal'),
                    ),
                    Divider(height: 1, color: border),
                    _buildNavTile(
                      context,
                      icon: LucideIcons.target,
                      iconColor: AppColors.accent,
                      title: 'Personal Goals & Body Metrics',
                      subtitle: 'Update target weight, starting weight, height, and target dates.',
                      onTap: () => context.push('/settings/goals'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // SECTION 2: APPEARANCE & SYSTEM
              Text(
                'APPEARANCE & SYSTEM',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    _buildNavTile(
                      context,
                      icon: LucideIcons.palette,
                      iconColor: AppColors.accent,
                      title: 'Appearance & Theme Engine',
                      subtitle: 'Switch between Dark, AMOLED, Light, and System themes.',
                      onTap: () => context.push('/settings/appearance'),
                    ),
                    Divider(height: 1, color: border),
                    _buildNavTile(
                      context,
                      icon: LucideIcons.bell,
                      iconColor: AppColors.accent,
                      title: 'Notification Protocols & Reminders',
                      subtitle: 'Configure automated local daily alerts and schedules.',
                      onTap: () => context.push('/settings/notifications'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // SECTION 3: LOCAL DATA & EXPORT
              Text(
                'OFFLINE DATA & BACKUP',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    _buildNavTile(
                      context,
                      icon: LucideIcons.fileText,
                      iconColor: AppColors.accent,
                      title: 'Export Reports (CSV & Markdown)',
                      subtitle: 'Generate weekly factual summaries and full tabular datasets.',
                      onTap: () => context.push('/settings/reports'),
                    ),
                    Divider(height: 1, color: border),
                    _buildNavTile(
                      context,
                      icon: LucideIcons.database,
                      iconColor: AppColors.accent,
                      title: 'Local Database Dump (.JSON)',
                      subtitle: 'Backup or restore your complete offline SQLite database.',
                      onTap: () => context.push('/settings/backup'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // SECTION 4: DOCUMENTATION & ABOUT
              Text(
                'DOCUMENTATION & ABOUT',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    _buildNavTile(
                      context,
                      icon: LucideIcons.bookOpen,
                      iconColor: AppColors.accent,
                      title: 'How Project 70 Works',
                      subtitle: 'Understand all rules, streak logic, emergency rest, and integrity score.',
                      onTap: () => context.push('/settings/guide'),
                    ),
                    Divider(height: 1, color: border),
                    _buildNavTile(
                      context,
                      icon: LucideIcons.info,
                      iconColor: AppColors.accent,
                      title: 'About Project 70 (Version 3)',
                      subtitle: 'Philosophy, deterministic engine, and craftsmanship.',
                      onTap: () => context.push('/settings/about'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNavTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final primary = AppColors.getTextPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return InkWell(
      onTap: () {
        AppHaptics.lightImpact();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.accentMuted,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                      color: secondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, color: secondary, size: 20),
          ],
        ),
      ),
    );
  }
}
