import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/clipboard_provider.dart';


class HomeBottomNavBar extends ConsumerWidget {
  final int currentIndex;
  final Function(int) onTap;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clipboard = ref.watch(clipboardProvider);

    return BottomNavigationBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Theme.of(context).textTheme.bodyMedium?.color,
      unselectedItemColor: AppColors.blueIcon,
      showUnselectedLabels: true,
      currentIndex: currentIndex,
      onTap: onTap,
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Inicio',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.star_border),
          label: 'Favoritos',
        ),
        BottomNavigationBarItem(
          icon: Icon(
            clipboard.isActive ? Icons.content_paste : Icons.add_circle, 
            color: Theme.of(context).textTheme.bodyMedium?.color, 
            size: 40
          ),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.folder_open),
          label: 'Archivos',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Opciones',
        ),
      ],
    );
  }
}
