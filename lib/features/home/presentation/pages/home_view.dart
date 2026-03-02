import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import '../widgets/home_header.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/recent_file_item.dart';
import '../../domain/models/file_metadata.dart';
import '../providers/recent_files_provider.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  IconData _getIconForFileType(String fileType) {
    switch (fileType) {
      case 'pdf': return Icons.picture_as_pdf;
      case 'image': return Icons.image;
      case 'video': return Icons.play_circle;
      case 'document': return Icons.description;
      case 'compressed': return Icons.folder_zip;
      default: return Icons.insert_drive_file;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentFilesState = ref.watch(recentFilesProvider);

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
          recentFilesState.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Error al cargar archivos: $err'),
            ),
            data: (files) {
              if (files.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: Text('No hay archivos recientes', style: TextStyle(color: Colors.grey)),
                  ),
                );
              }
              return Column(
                children: files.map((file) => RecentFileItem(
                  icon: _getIconForFileType(file.fileType),
                  file: file,
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
