import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';

import '../../domain/models/file_metadata.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/file_repository_impl.dart';
import '../providers/transfer_repository_provider.dart';
import '../providers/file_list_provider.dart';
import '../providers/file_actions_provider.dart';
import '../providers/current_path_provider.dart';
import '../providers/clipboard_provider.dart';
import '../providers/favorites_provider.dart'; //*
import '../../../auth/presentation/providers/auth_providers.dart'; //*



class FileOptionsBottomSheet extends ConsumerWidget {
  final FileMetadata file;
  const FileOptionsBottomSheet({super.key, required this.file});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clipboard = ref.watch(clipboardProvider);
    final isClipboardActive = clipboard.isActive;
    // Capture all notifiers at build-time to avoid unsafe ref usage after Navigator.pop //*
    final clipboardNotifier = ref.read(clipboardProvider.notifier);
    final fileActionsNotifier = ref.read(fileActionsProvider.notifier);
    final favoritesNotifier = ref.read(favoritesProvider.notifier);
    final transferRepository = ref.read(transferRepositoryProvider);
    final userId = ref.read(authProvider).value?.id ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              width: 58,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBackground, // #E8EDF5
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          // Options List
           _buildOptionItem(context, Icons.file_open_outlined, 'Abrir'),
           _buildOptionItem(context, Icons.info_outline, 'Propiedades'),
           _buildOptionItem(
             context, 
             Icons.star, 
             'Favorito', 
            onTap: () async {
               final messenger = ScaffoldMessenger.of(context);
               Navigator.pop(context);
               try {
                 await favoritesNotifier.addFavorite(file);
                 messenger.showSnackBar(
                   const SnackBar(content: Text('Añadido a favoritos')),
                 );
               } catch (e) {
                 messenger.showSnackBar(
                   SnackBar(content: Text('Error al añadir a favoritos: $e')),
                 );
               }
             }
           ),
           _buildOptionItem(context, Icons.download_outlined, 'Descargar', onTap: () async {
             final messenger = ScaffoldMessenger.of(context);
             Navigator.pop(context);
             messenger.showSnackBar(
               const SnackBar(content: Text('Iniciando descarga...')),
             );
             try {
                final url = await FileRepositoryImpl().getDownloadUrl(file.key, userId);
                if (url != null) {
                   transferRepository.enqueueDownload(url, file.name);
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
           _buildOptionItem(context, Icons.link, 'Copiar URL'),
            _buildOptionItem(context, Icons.drive_file_move_outline, 'Mover', onTap: isClipboardActive ? null : () {
             final messenger = ScaffoldMessenger.of(context);
             Navigator.pop(context);
             clipboardNotifier.setMove([file.key]); //* Use captured notifier
             messenger.showSnackBar(
               const SnackBar(content: Text('Archivo preparado para mover')),
             );
            }),
           _buildOptionItem(context, Icons.edit_outlined, 'Renombrar'),
           _buildOptionItem(context, Icons.restore, 'Restablecer'),
            _buildOptionItem(context, Icons.delete_outline, 'Borrar', onTap: () async {
             final messenger = ScaffoldMessenger.of(context);
             Navigator.pop(context);
             messenger.showSnackBar(const SnackBar(content: Text('Borrando archivo...')));
             try {
               await fileActionsNotifier.deleteFile(file.key); //* Use captured notifier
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
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1.0,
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
      ),
    );
  }
}
