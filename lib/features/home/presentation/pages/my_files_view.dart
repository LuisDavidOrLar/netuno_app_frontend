import 'package:flutter/material.dart';

import '../widgets/home_search_bar.dart';
import '../widgets/custom_header.dart';
import '../widgets/file_action_buttons.dart';
import '../widgets/file_list_item.dart';

class MyFilesView extends StatefulWidget {
  final VoidCallback? onBack;
  const MyFilesView({super.key, this.onBack});

  @override
  State<MyFilesView> createState() => _MyFilesViewState();
}

class _MyFilesViewState extends State<MyFilesView> {
  //Maqueta para selections
  final Set<int> _selectedIndices = {};

  final List<Map<String, dynamic>> _files = [
    {'icon': Icons.folder, 'title': 'Documentos', 'date': '20 de mayo de 2024'},
    {'icon': Icons.folder, 'title': 'Imágenes', 'date': '15 de mayo de 2024'},
    {'icon': Icons.folder, 'title': 'Videos', 'date': '10 de mayo de 2024'},
    {'icon': Icons.folder, 'title': 'Música', 'date': '5 de mayo de 2024'},
    {'icon': Icons.folder, 'title': 'Otros', 'date': '1 de mayo de 2024'},
    {'icon': Icons.description, 'title': 'Informe de ventas', 'date': 'Docmento'}, 
    {'icon': Icons.image, 'title': 'Foto de vacaciones', 'date': 'Imagen'},
    {'icon': Icons.play_circle, 'title': 'Video de la reunión', 'date': 'Video'},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomHeader(title: 'Mis archivos', onBack: widget.onBack),
        const HomeSearchBar(),
        const FileActionButtons(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 80), // Space for bottom nav
            itemCount: _files.length,
            itemBuilder: (context, index) {
              final file = _files[index];
              return FileListItem(
                icon: file['icon'] as IconData,
                title: file['title'] as String,
                date: file['date'] as String,
                isSelected: _selectedIndices.contains(index),
                onToggleSelection: () {
                  setState(() {
                    if (_selectedIndices.contains(index)) {
                      _selectedIndices.remove(index);
                    } else {
                      _selectedIndices.add(index);
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
