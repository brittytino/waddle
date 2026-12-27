import 'package:flutter/material.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';

class HabitToggleItem {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  const HabitToggleItem({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onChanged,
  });
}

class HabitToggleList extends StatelessWidget {
  final List<HabitToggleItem> items;

  const HabitToggleList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        final active = item.isSelected;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: active ? AppColors.accentMuted : AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: active ? AppColors.accent : AppColors.getBorder(context),
                width: active ? 1.0 : 0.5,
              ),
            ),
            child: InkWell(
              onTap: () {
                AppHaptics.lightImpact();
                item.onChanged(!active);
              },
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: active ? AppColors.habitActiveBg : AppColors.getSurface(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        size: 20,
                        color: active ? AppColors.accent : AppColors.getTextSecondary(context),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle,
                            style: TextStyle(fontFamily: 'Inter', color: AppColors.getTextSecondary(context),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: active ? AppColors.accent : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active ? AppColors.accent : const Color(0xFF4A4E5D),
                          width: 2,
                        ),
                      ),
                      child: active
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
