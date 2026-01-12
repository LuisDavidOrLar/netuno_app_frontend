import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import 'profile_menu_bottom_sheet.dart';

class MyFilesHeader extends StatelessWidget {
  const MyFilesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      color: AppColors.homeBackground,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            color: AppColors.darkText,
            onPressed: () {
              // Navigation logic if needed, or if it's just a tab switch it might not do anything
              // For now, let's assume it goes back to Home tab
              // But strictly speaking, tabs don't have "back" to other tabs in standard nav
            },
          ),
          Text(
            'Mis archivos',
            style: TextStyles.title.copyWith(fontSize: 18, color: AppColors.darkText),
          ),
          IconButton(
            icon: const Icon(Icons.menu),
            color: AppColors.darkText,
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (context) => const ProfileMenuBottomSheet(),
              );
            },
          ),
        ],
      ),
    );
  }
}
