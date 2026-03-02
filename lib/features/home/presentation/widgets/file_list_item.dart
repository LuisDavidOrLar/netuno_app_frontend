import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../shared/styles/app_colors.dart';
import 'file_options_bottom_sheet.dart';
import '../../../../shared/utils/date_formatter.dart';
import '../../domain/models/file_metadata.dart';

class FileListItem extends StatelessWidget {
  final IconData icon;
  final FileMetadata file;
  final bool isSelected;
  final VoidCallback onToggleSelection;
  final VoidCallback onTap;

  const FileListItem({
    super.key,
    required this.icon,
    required this.file,
    this.isSelected = false,
    required this.onToggleSelection,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Checkbox
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: isSelected,
              onChanged: (_) => onToggleSelection(),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              side: BorderSide(color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5) ?? Colors.grey, width: 1.5),
              activeColor: AppColors.primary,
            ),
          ),
          const SizedBox(width: 16),
          
          // Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor, // Or inputBackground?
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
          const SizedBox(width: 16),
          
          // Info
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  Text(
                    file.isFolder ? 'Carpeta' : DateFormatter.format(file.lastModified),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.blueIcon,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // More Options
          IconButton(
            icon: const Icon(Icons.more_vert),
             onPressed: () {
               showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (context) => FileOptionsBottomSheet(file: file),
              );
            },
            color: Theme.of(context).iconTheme.color ?? Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ],
      ),
    );
  }
}
