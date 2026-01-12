import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../shared/styles/app_colors.dart';
import 'file_action_more_bottom_sheet.dart';

class FileActionButtons extends StatelessWidget {
  const FileActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              Icons.upload_file, 
              true, 
              onTap: () async {
                FilePickerResult? result = await FilePicker.platform.pickFiles();
                if (result != null) {
                  // File picked
                  // print(result.files.single.name);
                }
              }
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: _buildActionButton(Icons.create_new_folder, false)),
          const SizedBox(width: 8),
          Expanded(child: _buildActionButton(Icons.download, false)),
          const SizedBox(width: 8),
          Expanded(child: _buildActionButton(Icons.copy, false)),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              Icons.more_horiz, 
              false, 
              onTap: () {
                 showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (context) => const FileActionMoreBottomSheet(),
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
          color: AppColors.background, // Dark Blue #121327
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          color: isPrimary ? AppColors.primary : AppColors.vectorBorder, 
          size: 20,
        ),
      ),
    );
  }
}
