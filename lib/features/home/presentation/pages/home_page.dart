import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/styles/app_colors.dart';

import 'home_view.dart';
import 'my_files_view.dart';
import 'settings_view.dart';
import 'favorites_view.dart'; //*
import '../widgets/home_bottom_nav_bar.dart';
import '../providers/file_list_provider.dart';
import '../providers/current_path_provider.dart';
import '../providers/clipboard_provider.dart';
import '../providers/file_actions_provider.dart';
import '../../domain/models/clipboard_state.dart';


class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> views = [
      const HomeView(),
      FavoritesView(
        onBack: () => setState(() => _currentIndex = 0),
      ), //* Pass callback to go back to Home
      const Center(child: Text('Add')),
      MyFilesView(
        onBack: () => setState(() => _currentIndex = 0),
      ), // Go to Home
      SettingsView(onBack: () => setState(() => _currentIndex = 0)), 
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: views[_currentIndex],
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) async {
          if (index == 2) {
            final clipboard = ref.read(clipboardProvider);
            
            if (clipboard.isActive) {
              // Paste logic
              try {
                final currentPath = ref.read(currentPathProvider);
                final messenger = ScaffoldMessenger.of(context);
                
                messenger.showSnackBar(
                  SnackBar(content: Text('${clipboard.action == ClipboardAction.copy ? 'Copiando' : 'Moviendo'} archivos...')),
                );
                
                await ref.read(fileActionsProvider.notifier).pasteFiles(
                  currentPath, 
                  clipboard.keys, 
                  clipboard.action!
                );
                
                ref.read(clipboardProvider.notifier).clear();
                messenger.showSnackBar(const SnackBar(content: Text('Operación completada con éxito')));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error al pegar: $e')),
                );
              }
            } else {
              // Original upload logic
              try {
                // Capture path BEFORE async gap
                final currentPath = ref.read(currentPathProvider);
                
                FilePickerResult? result = await FilePicker.platform.pickFiles();
                if (result != null) {
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Iniciando subida...')),
                  );
                  
                  File file = File(result.files.single.path!);
                  // Use provider with CAPTURED path
                  await ref.read(fileListProvider.notifier).uploadFile(file, path: currentPath);
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error al subir: $e')),
                );
              }
            }
          } else {
            setState(() {
              _currentIndex = index;
            });
          }
        },
      ),
    );
  }
}
