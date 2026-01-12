import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';

import 'home_view.dart';
import 'my_files_view.dart';
import 'settings_view.dart';
import '../widgets/home_bottom_nav_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // We recreate views here to pass callbacks. 
    // Optimization: Could use indexed stack or keep state, but since these are stateless/stateful, 
    // keeping them in build is fine for this scale.
    final List<Widget> views = [
      const HomeView(),
      const Center(child: Text('Favoritos')), // Placeholder
      const Center(child: Text('Add')),       // Placeholder
      MyFilesView(onBack: () => setState(() => _currentIndex = 0)), // Go to Home
      SettingsView(onBack: () => setState(() => _currentIndex = 0)), // Go to Home
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: views[_currentIndex],
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) async {
          if (index == 2) {
             FilePickerResult? result = await FilePicker.platform.pickFiles();
             if (result != null) {
               // Handle file selection
               // print(result.files.single.name);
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
