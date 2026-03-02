import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import '../../domain/models/file_metadata.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/file_repository_impl.dart';
import '../providers/transfer_repository_provider.dart';
import '../providers/file_actions_provider.dart';
import '../providers/favorites_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class FavoriteFileOptionsBottomSheet extends ConsumerWidget {
  final FileMetadata file;
  const FavoriteFileOptionsBottomSheet({super.key, required this.file});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              width: 58,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          // Options List
           _buildOptionItem(
             context, 
             Icons.star_border, 
             'Quitar de Favoritos', 
             onTap: () async {
               final messenger = ScaffoldMessenger.of(context);
               final favoritesNotifier = ref.read(favoritesProvider.notifier); //* Capture notifier
               Navigator.pop(context);
               try {
                 await favoritesNotifier.removeFavorite(file.key); //* Use captured
                 messenger.showSnackBar(
                   const SnackBar(content: Text('Eliminado de favoritos')),
                 );
               } catch (e) {
                 messenger.showSnackBar(
                   SnackBar(content: Text('Error al eliminar de favoritos: $e')),
                 );
               }
             }
           ),
           
           _buildOptionItem(
             context, 
             Icons.download_outlined, 
             'Descargar', 
             onTap: () async {
             final messenger = ScaffoldMessenger.of(context);
             final transferRepository = ref.read(transferRepositoryProvider); //* Capture repo
             final userId = ref.read(authProvider).value?.id ?? '';
             
             Navigator.pop(context);
             messenger.showSnackBar(
               const SnackBar(content: Text('Iniciando descarga...')),
             );

             try {
                final url = await FileRepositoryImpl().getDownloadUrl(file.key, userId);
                if (url != null) {
                   transferRepository.enqueueDownload(url, file.name); //* Use captured
                   messenger.showSnackBar(
                     const SnackBar(content: Text('Descarga añadida a gestor de tareas')),
                   );
                } else {
                   messenger.showSnackBar(
                     const SnackBar(content: Text('Error: No se pudo obtener URL de descarga')),
                   );
                }
             } catch (e) {
               messenger.showSnackBar(
                 SnackBar(content: Text('Error al iniciar descarga: $e')),
               );
             }
           }),
           
            _buildOptionItem(
              context, 
              Icons.delete_outline, 
              'Borrar', 
              onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final fileActionsNotifier = ref.read(fileActionsProvider.notifier); //* Capture actions
              final favoritesNotifier = ref.read(favoritesProvider.notifier); //* Capture favorites
              Navigator.pop(context);
              
              messenger.showSnackBar(const SnackBar(content: Text('Borrando archivo...')));
              
              try {
                await fileActionsNotifier.deleteFile(file.key); //* Use captured
                await favoritesNotifier.removeFavorite(file.key); //* Explicitly remove from favorites
                
                messenger.showSnackBar(const SnackBar(content: Text('Archivo borrado')));
              } catch (e) {
                messenger.showSnackBar(SnackBar(content: Text('Error al borrar: $e')));
              }
            }),
        ],
      ),
    );
  }

  Widget _buildOptionItem(BuildContext context, IconData icon, String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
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
            Text(
              label,
              style: TextStyles.inputText.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
