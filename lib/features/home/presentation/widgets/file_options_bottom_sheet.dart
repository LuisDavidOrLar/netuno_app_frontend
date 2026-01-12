import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';

class FileOptionsBottomSheet extends StatelessWidget {
  const FileOptionsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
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
              margin: const EdgeInsets.only(bottom: 8),
              width: 58,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBackground, // #E8EDF5
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          // Options List
           _buildOptionItem(context, Icons.file_open_outlined, 'Abrir'),
           _buildOptionItem(context, Icons.info_outline, 'Propiedades'),
           _buildOptionItem(context, Icons.share_outlined, 'Compartir'),
           _buildOptionItem(context, Icons.download_outlined, 'Descargar'),
           _buildOptionItem(context, Icons.link, 'Copiar URL'),
           _buildOptionItem(context, Icons.drive_file_move_outline, 'Mover'),
           _buildOptionItem(context, Icons.edit_outlined, 'Renombrar'),
           _buildOptionItem(context, Icons.restore, 'Restablecer'),
           _buildOptionItem(context, Icons.delete_outline, 'Borrar'),
        ],
      ),
    );
  }

  Widget _buildOptionItem(BuildContext context, IconData icon, String label) {
    return InkWell(
      onTap: () {},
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
            Text(
              label,
              style: TextStyles.inputText.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
