import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages the current folder path for navigation.
/// Example: "" (root), "folder1/", "folder1/subfolder/"
final currentPathProvider = NotifierProvider<CurrentPathNotifier, String>(() {
  return CurrentPathNotifier();
});

class CurrentPathNotifier extends Notifier<String> {
  @override
  String build() {
    print('CurrentPathNotifier built. Default state: ""');
    return ""; // Start at root
  }

  void navigateDown(String folderName) {
    state = "$state$folderName/";
    print('CurrentPathNotifier navigateDown. New state: "$state"');
  }

  void navigateUp() {
    print('CurrentPathNotifier navigateUp called. Current: "$state"');
    if (state.isEmpty) return;
    final parts = state.split('/');
    // "folder1/folder2/" -> ["folder1", "folder2", ""]
    if (parts.length > 1) {
      parts.removeLast(); // remove empty string
      parts.removeLast(); // remove last folder
      state = parts.isEmpty ? "" : "${parts.join('/')}/";
    }
    print('CurrentPathNotifier navigateUp. New state: "$state"');
  }

  void reset() {
     print('CurrentPathNotifier RESET called.');
    state = "";
  }
}
