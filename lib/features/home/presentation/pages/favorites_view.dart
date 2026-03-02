import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/favorites_provider.dart';
import '../widgets/favorite_file_item.dart'; 
import 'package:google_fonts/google_fonts.dart'; 
import '../widgets/custom_header.dart';

class FavoritesView extends ConsumerWidget {
  final VoidCallback? onBack; 

  const FavoritesView({super.key, this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return Column( 
      children: [
        CustomHeader( 
          title: 'Favoritos',
          onBack: onBack,
        ),
        Expanded(
          child: favoritesAsync.when(
            data: (favorites) {
              if (favorites.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star_border, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No tienes favoritos aún',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(top: 0, bottom: 80),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final file = favorites[index];
                  return FavoriteFileItem(
                    icon: _getFileIcon(file.fileType),
                    file: file,
                    onTap: () {

                    },
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
          ),
        ),
      ],
    );
  }

  IconData _getFileIcon(String fileType) {
    switch (fileType) {
      case 'folder':
        return Icons.folder;
      case 'pdf':
        return Icons.picture_as_pdf; 
      case 'image':
        return Icons.image;
      case 'video':
        return Icons.videocam;
      case 'audio':
        return Icons.audiotrack;
      case 'document':
        return Icons.description;
      case 'compressed':
        return Icons.folder_zip;
      default:
        return Icons.insert_drive_file;
    }
  }
}
