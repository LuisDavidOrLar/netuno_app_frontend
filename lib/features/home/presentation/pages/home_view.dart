import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import '../widgets/home_header.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/recent_file_item.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeHeader(),
          const HomeSearchBar(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Archivos recientes',
              style: TextStyles.subTitle.copyWith(color: AppColors.darkText),
            ),
          ),
          const SizedBox(height: 8),
          const RecentFileItem(
            icon: Icons.description,
            title: 'Informe de ventas',
            type: 'Documento',
          ),
          const RecentFileItem(
            icon: Icons.image,
            title: 'Foto de vacaciones',
            type: 'Imagen',
          ),
          const RecentFileItem(
            icon: Icons.play_circle,
            title: 'Video de la reunión',
            type: 'Video',
          ),
           const RecentFileItem(
            icon: Icons.image,
            title: 'Foto de vacaciones',
            type: 'Imagen',
          ),
        ],
      ),
    );
  }
}
