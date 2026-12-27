import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';

class ApplicationGuideScreen extends StatelessWidget {
  const ApplicationGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'How Project 70 Works',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              'Architecture & Rules Guide',
              style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        physics: const BouncingScrollPhysics(),
        children: [
          _buildGuideCard(
            context,
            icon: Icons.local_fire_department_rounded,
            title: 'Permanent Active Streak & Emergency Rest',
            subtitle: 'Identity over guilt',
            description:
                'Your streak counts consecutive daily check-ins. If you are sick, travelling, or exhausted, selecting Emergency Rest preserves your active streak. Project 70 is built to reinforce your identity as the person who never quits.',
          ),
          const SizedBox(height: 12),
          _buildGuideCard(
            context,
            icon: Icons.shield_outlined,
            title: '0–100 Discipline Integrity Score',
            subtitle: 'Holistic accountability metric',
            description:
                'Integrity score measures how consistently you honor your promises across gym attendance, sugar cuts, study hours, DDIA reading, LeetCode, and mental clarity.',
          ),
          const SizedBox(height: 12),
          _buildGuideCard(
            context,
            icon: Icons.trending_down_rounded,
            title: 'Metabolic Velocity & Future Self Date',
            subtitle: 'Linear regression forecasting',
            description:
                'Once 3 or more weight entries are recorded, Project 70 calculates your weekly loss rate (kg/week) and mathematically predicts the exact calendar date you will reach 70 kg.',
          ),
          const SizedBox(height: 12),
          _buildGuideCard(
            context,
            icon: Icons.auto_awesome_outlined,
            title: 'Atlas — AI Accountability Coach',
            subtitle: 'Multi-model OpenRouter cascade',
            description:
                'Atlas analyzes your patterns and provides tough-love coaching. Using OpenRouter, it seamlessly cascades across Nvidia Nemotron, Ling-3.0, and Gemma models to ensure reliable daily reflections.',
          ),
          const SizedBox(height: 12),
          _buildGuideCard(
            context,
            icon: Icons.cloud_done_outlined,
            title: 'Silent Background Sheet Backup',
            subtitle: 'Zero configuration required',
            description:
                'Every check-in is instantly persisted to SQLite and backed up automatically to your Google Sheet in the background. No manual sync buttons or triggers needed.',
          ),
          const SizedBox(height: 12),
          _buildGuideCard(
            context,
            icon: Icons.calendar_month_rounded,
            title: 'Historical Missed-Day Recovery',
            subtitle: 'Backfill gaps without duplicates',
            description:
                'Missed logging a day? Tap Backfill in History or Check-in to log earlier dates. Streaks, charts, and AI analytics immediately recompute.',
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildGuideCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.accentMuted,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.accent, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(fontFamily: 'Inter', fontSize: 13,
              height: 1.4,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }
}
