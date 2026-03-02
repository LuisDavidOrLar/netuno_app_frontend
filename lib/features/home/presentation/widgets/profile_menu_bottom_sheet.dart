import 'package:flutter/material.dart'; //*
import 'package:flutter_riverpod/flutter_riverpod.dart'; //*
import '../../../../shared/styles/app_colors.dart'; //*
import '../../../../shared/styles/text_styles.dart'; //*
import '../../../auth/presentation/providers/auth_providers.dart'; //*
import '../pages/task_management_page.dart';

class ProfileMenuBottomSheet extends ConsumerWidget { //*
  const ProfileMenuBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) { //*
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
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: 24, top: 4),
              width: 58,
              height: 9,
              decoration: BoxDecoration(
                color: AppColors.inputBackground, // #E8EDF5
                borderRadius: BorderRadius.circular(80),
              ),
            ),
          ),
          
          _buildMenuItem(context, Icons.grid_view, 'Parallel File system', () {}),
          _buildMenuItem(context, Icons.cloud_outlined, 'External bucket', () {}),
          _buildMenuItem(context, Icons.cloud_upload_outlined, 'Auto upload', () {}),
          _buildMenuItem(context, Icons.task_alt, 'Task management', () {
             Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TaskManagementPage()),
            );
          }),
          
          const Divider(height: 32, thickness: 1, color: AppColors.inputBackground),
          
          _buildMenuItem(context, Icons.logout, 'Cerrar sesión', () { //*
            ref.read(authProvider.notifier).logout(); //*
          }),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        // Close bottom sheet first then execute callback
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
