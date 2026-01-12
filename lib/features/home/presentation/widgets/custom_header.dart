import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import 'profile_menu_bottom_sheet.dart';

class CustomHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const CustomHeader({
    super.key,
    required this.title,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Theme.of(context).textTheme.bodyMedium?.color,
            onPressed: () {
               if (onBack != null) {
                 onBack!();
               } else if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
          ),
          Text(
            title,
            style: TextStyles.title.copyWith(fontSize: 18, color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
          IconButton(
            icon: const Icon(Icons.menu),
            color: Theme.of(context).textTheme.bodyMedium?.color,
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
