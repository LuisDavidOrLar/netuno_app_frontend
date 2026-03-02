import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/home_search_bar.dart';
import '../widgets/custom_header.dart';
import '../widgets/file_action_buttons.dart';
import '../widgets/file_list_item.dart';
import '../../domain/models/file_metadata.dart';
import '../providers/file_list_provider.dart';
import '../providers/current_path_provider.dart';

class MyFilesView extends ConsumerStatefulWidget {
  final VoidCallback? onBack; 
  
  const MyFilesView({
    super.key, 
    this.onBack,
  });

  @override
  ConsumerState<MyFilesView> createState() => _MyFilesViewState();
}

class _MyFilesViewState extends ConsumerState<MyFilesView> {
  final Set<String> _selectedKeys = {};

  void _navigateToFolder(String folderName) {
    ref.read(currentPathProvider.notifier).navigateDown(folderName);
    setState(() {
      _selectedKeys.clear();
    });
  }

  void _navigateUp() {
    ref.read(currentPathProvider.notifier).navigateUp();
    setState(() {
      _selectedKeys.clear();
    });
  }

  IconData _getIconForFileType(String fileType) {
    switch (fileType) {
      case 'folder':
        return Icons.folder;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'compressed':
        return Icons.folder_zip;
      case 'image':
        return Icons.image;
      case 'video':
        return Icons.play_circle;
      case 'document':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPath = ref.watch(currentPathProvider);
    final filesState = ref.watch(fileListProvider);

    return Column(
      children: [
        CustomHeader(
          title: currentPath.isEmpty ? 'Mis archivos' : currentPath, 
          onBack: currentPath.isEmpty ? widget.onBack : _navigateUp,
        ),
        const HomeSearchBar(),
        FileActionButtons(
          selectedKeys: _selectedKeys,
        ),
        Expanded(
          child: filesState.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: $error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.refresh(fileListProvider),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
            data: (files) {
              if (files.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No hay archivos'),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: files.length,
                itemBuilder: (context, index) {
                  final file = files[index];
                  return FileListItem(
                    icon: _getIconForFileType(file.fileType),
                    file: file,
                    isSelected: _selectedKeys.contains(file.key),
                    onToggleSelection: () {
                      setState(() {
                        if (_selectedKeys.contains(file.key)) {
                          _selectedKeys.remove(file.key);
                        } else {
                          _selectedKeys.add(file.key);
                        }
                      });
                    },
                    onTap: () {
                      if (file.isFolder) {
                        _navigateToFolder(file.name);
                      } else {
                         ScaffoldMessenger.of(context).showSnackBar(
                           SnackBar(content: Text('Selected file: ${file.name}')),
                         );
                      }
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
