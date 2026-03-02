import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../shared/styles/app_colors.dart';
import 'file_action_more_bottom_sheet.dart';
import '../../data/repositories/file_repository_impl.dart';
import '../providers/transfer_repository_provider.dart';
import '../providers/file_list_provider.dart';
import '../providers/current_path_provider.dart';
import '../providers/file_actions_provider.dart';
import '../providers/clipboard_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart'; //*


class FileActionButtons extends ConsumerWidget {
  final Set<String> selectedKeys;

  const FileActionButtons({
    super.key, 
    this.selectedKeys = const {},
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clipboard = ref.watch(clipboardProvider);
    final isClipboardActive = clipboard.isActive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              Icons.upload_file, 
              true, 
              onTap: isClipboardActive ? null : () async {
                try {
                  // Capture path BEFORE async gap
                  final currentPath = ref.read(currentPathProvider);
                  
                  FilePickerResult? result = await FilePicker.platform.pickFiles();
                  if (result != null) {
                    File file = File(result.files.single.path!);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Starting upload in background...')),
                    );
                    
                    // Use provider method with CAPTURED path
                    await ref.read(fileListProvider.notifier).uploadFile(file, path: currentPath);
                  }
                } catch (e) {
                   ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Upload selection failed: $e')),
                    );
                }
              }
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              Icons.create_new_folder, 
              false,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    final TextEditingController controller = TextEditingController();
                    return AlertDialog(
                      title: const Text('New Folder'),
                      content: TextField(
                        controller: controller,
                        decoration: const InputDecoration(hintText: 'Folder Name'),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () async {
                            final folderName = controller.text;
                            if (folderName.isNotEmpty) {
                              final messenger = ScaffoldMessenger.of(context);
                              try {
                                Navigator.pop(context); 
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Creating folder...')),
                                );
                                
                                await ref.read(fileListProvider.notifier).createFolder(folderName);
                                
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Folder created!')),
                                );
                              } catch (e) {
                                messenger.showSnackBar(
                                  SnackBar(content: Text('Error creating folder: $e')),
                                );
                              }
                            }
                          },
                          child: const Text('Create'),
                        ),
                      ],
                    );
                  }
                );
              }
            )
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              Icons.download, 
              false,
              onTap: isClipboardActive ? null : () async {
                if (selectedKeys.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select a file to download')),
                  );
                  return;
                }
                
                final key = selectedKeys.first;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Generando URL de descarga...')),
                );
                
                try {
                  final userId = ref.read(authProvider).value?.id ?? ''; //*
                  final url = await FileRepositoryImpl().getDownloadUrl(key, userId); //*
                  if (url != null) {
                     final fileName = key.split('/').last;
                     final repository = ref.read(transferRepositoryProvider);
                     repository.enqueueDownload(url, fileName);
                     
                     ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Descarga iniciada en Task Management')),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            )
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              Icons.copy, 
              false,
              onTap: isClipboardActive ? null : () {
                if (selectedKeys.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No hay archivos seleccionados')),
                  );
                  return;
                }
                
                ref.read(clipboardProvider.notifier).setCopy(selectedKeys.toList());
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Archivos copiados al portapapeles. Ve a la carpeta destino y pulsa Pegar.')),
                );
              }
            )
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              Icons.more_horiz, 
              false, 
              onTap: isClipboardActive ? null : () {
                 showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (context) => FileActionMoreBottomSheet(selectedKeys: selectedKeys),
                );
              }
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, bool isPrimary, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.background, 
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1.0,
          child: Icon(
            icon,
            color: isPrimary ? AppColors.primary : AppColors.vectorBorder, 
            size: 20,
          ),
        ),
      ),
    );
  }
}
