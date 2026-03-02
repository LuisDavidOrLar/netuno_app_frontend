import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../shared/styles/app_colors.dart';
import 'favorite_file_options_bottom_sheet.dart';
import '../../../../shared/utils/date_formatter.dart';
import '../../domain/models/file_metadata.dart';

class FavoriteFileItem extends StatelessWidget {
  final IconData icon;
  final FileMetadata file;
  final VoidCallback onTap;

  const FavoriteFileItem({
    super.key,
    required this.icon,
    required this.file,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Star Icon (instead of Checkbox)
          SizedBox(
            width: 24,
            height: 24,
            child: Icon(
              Icons.star,
              color: Colors.amber,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          
          // Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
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
                  if (file.lastModified != null)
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
                builder: (context) => FavoriteFileOptionsBottomSheet(file: file),
              );
            },
            color: Theme.of(context).iconTheme.color ?? Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ],
      ),
    );
  }
}
