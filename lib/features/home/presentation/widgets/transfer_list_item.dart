import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../domain/models/transfer_task.dart';

class TransferListItem extends StatelessWidget {
  final String title;
  final String progressText;
  final String speedText;
  final double progress; // 0.0 to 1.0
  final TransferStatus status;
  final String fileType;
  final TransferType type;
  final bool isSelected;
  final VoidCallback onTap;

  const TransferListItem({
    super.key,
    required this.title,
    required this.progressText,
    required this.speedText,
    required this.progress,
    required this.status,
    required this.fileType,
    required this.type,
    this.isSelected = false,
    required this.onTap,
  });

  Color _getThemeColor() {
    switch (fileType) {
      case 'video':
      case 'mp4':
      case 'avi':
        return Colors.blue;
      case 'image':
      case 'jpg':
      case 'png':
      case 'jpeg':
        return Colors.purple;
      case 'document':
      case 'doc':
      case 'docx':
        return Colors.orange;
      case 'compressed':
      case 'zip':
      case 'rar':
      case 'tar':
      case 'gz':
        return Colors.green; // emerald
      default:
        return Colors.grey;
    }
  }

  IconData _getIcon() {
    switch (fileType) {
      case 'video':
        return Icons.play_circle;
      case 'image':
        return Icons.image;
      case 'document':
        return Icons.description;
      case 'compressed':
        return Icons.folder_zip;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'folder':
        return Icons.folder;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _getStatusText() {
    switch (status) {
      case TransferStatus.inProgress:
         return type == TransferType.upload ? 'SUBIENDO' : 'DESCARGANDO';
      case TransferStatus.paused:
        return 'PAUSADO';
      case TransferStatus.queued:
        return 'EN COLA';
      case TransferStatus.completed:
        return 'COMPLETADO';
      case TransferStatus.failed:
        return 'FALLIDO';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Status text color: Slate-400 equivalent for Queued/Paused, Primary for Loading
    Color statusColor;
    if (status == TransferStatus.queued || status == TransferStatus.paused) {
      statusColor = Colors.grey;
    } else {
      statusColor = AppColors.primary;
    }
    
    // Progress bar color
    Color progressBarColor;
    if (status == TransferStatus.paused || status == TransferStatus.queued) {
      progressBarColor = isDark ? Colors.grey.shade600 : Colors.grey.shade300;
    } else {
      progressBarColor = AppColors.primary;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
              ? (isDark ? AppColors.primary.withOpacity(0.1) : AppColors.primary.withOpacity(0.05))
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16), 
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isSelected 
                ? AppColors.primary 
                : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
            width: isSelected ? 2 : 1,
          ),
        ),
      child: Column(
        children: [
          // Top Row: Icon + Info
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor, // Mismo estilo que FileListItem
                  borderRadius: BorderRadius.circular(8), // Radius 8 como FileListItem
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withOpacity(0.1),
                  )
                ),
                child: Icon(
                  _getIcon(),
                  color: Theme.of(context).textTheme.bodyMedium?.color, // Color monocromatico del tema
                  size: 24, // Size standard
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          progressText,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          speedText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: status == TransferStatus.paused 
                                ? Colors.grey.shade400 
                                : AppColors.progress,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 8,
              width: double.infinity,
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9), // slate-100/800
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  color: progressBarColor,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Bottom Status Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getStatusText(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: Colors.grey, // text-slate-400
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
}
