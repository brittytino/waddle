import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class NotesInput extends StatelessWidget {
  final TextEditingController controller;

  const NotesInput({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.edit_note_rounded, color: AppColors.accent, size: 16),
            const SizedBox(width: 6),
            Text(
              'OPTIONAL REFLECTION & NOTES',
              style: TextStyle(fontFamily: 'Outfit', color: AppColors.accent,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.getBorder(context)),
          ),
          child: TextField(
            controller: controller,
            maxLines: 3,
            style: TextStyle(fontFamily: 'Inter', fontSize: 13,
              color: Colors.white,
            ),
            decoration: InputDecoration(
              hintText: 'Any thoughts, energy levels, or meals worth noting?',
              hintStyle: TextStyle(fontFamily: 'Inter', color: AppColors.getTextSecondary(context), fontSize: 13),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}
