import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/file_list_provider.dart';
import '../providers/file_actions_provider.dart';
import '../providers/current_path_provider.dart';
import '../providers/clipboard_provider.dart';
import '../providers/favorites_provider.dart'; //*
import '../../domain/models/file_metadata.dart'; //*



class FileActionMoreBottomSheet extends ConsumerWidget {
  final Set<String> selectedKeys;
  const FileActionMoreBottomSheet({super.key, required this.selectedKeys});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesNotifier = ref.read(favoritesProvider.notifier); //* Capture safely
    final fileActionsNotifier = ref.read(fileActionsProvider.notifier); //* Capture safely
    final clipboardNotifier = ref.read(clipboardProvider.notifier); //* Capture safely

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16, top: 4),
              width: 58,
              height: 9,
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(80),
              ),
            ),
          ),
          
          // Title "Acciones"
           Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Text(
              'Acciones',
              style: TextStyles.title.copyWith(fontSize: 18, color: Theme.of(context).textTheme.bodyMedium?.color),
            ),
          ),

          _buildMenuItem(context, Icons.drive_file_move_outline, 'Mover', () {
            if (selectedKeys.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No hay archivos seleccionados')),
              );
              return;
            }

            clipboardNotifier.setMove(selectedKeys.toList()); //* Use captured
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Archivos preparados para mover. Ve a la carpeta destino y pulsa Pegar.')),
            );
          }),
          _buildMenuItem(context, Icons.drive_file_rename_outline, 'Renombrar', () {}),
          _buildMenuItem(context, Icons.star, 'Favorito', () async {
             if (selectedKeys.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No hay archivos seleccionados')),
              );
              return;
            }

            final messenger = ScaffoldMessenger.of(context);
            // Notifier already captured in build
            
            messenger.showSnackBar(const SnackBar(content: Text('Añadiendo a favoritos...')));

            try {
              for (final key in selectedKeys) {
                 final name = key.split('/').last;
                 await favoritesNotifier.addFavorite( //* Use captured notifier
                    FileMetadata(
                      key: key, 
                      name: name,
                      isFolder: false, 
                      fileType: 'other', 
                   )
                 ); 
              }
              messenger.showSnackBar(const SnackBar(content: Text('Archivos añadidos a favoritos')));
            } catch (e) {
              messenger.showSnackBar(SnackBar(content: Text('Error al añadir a favoritos: $e')));
            }
          }), 
          _buildMenuItem(context, Icons.share_outlined, 'Compartir', () {}),
          _buildMenuItem(context, Icons.delete_outline, 'Borrar', () async {
            if (selectedKeys.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No hay archivos seleccionados')),
              );
              return;
            }
            
            final messenger = ScaffoldMessenger.of(context);
            messenger.showSnackBar(const SnackBar(content: Text('Borrando seleccionados...')));
            
            try {
              // Use the new batch delete API and captured notifier
              await fileActionsNotifier.deleteFiles(selectedKeys.toList()); //* Use captured
              
              // Also remove from favorites if needed
              // Iterating to remove from favorites is slow but safe for now
              for (final key in selectedKeys) {
                  await favoritesNotifier.removeFavorite(key);
              }
              
              messenger.showSnackBar(const SnackBar(content: Text('Archivos borrados')));
            } catch (e) {
              messenger.showSnackBar(SnackBar(content: Text('Error al borrar: $e')));
            }
          }),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        
        Navigator.pop(context);
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
             Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: Theme.of(context).textTheme.bodyMedium?.color), 
              
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyles.inputText.copyWith(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
