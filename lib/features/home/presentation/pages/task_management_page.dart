import 'package:flutter/material.dart';
import '../../../../shared/styles/app_colors.dart';
import '../../../../shared/styles/text_styles.dart';
import '../widgets/custom_header.dart';
import '../widgets/home_bottom_nav_bar.dart';

class TaskManagementPage extends StatefulWidget {
  const TaskManagementPage({super.key});

  @override
  State<TaskManagementPage> createState() => _TaskManagementPageState();
}

class _TaskManagementPageState extends State<TaskManagementPage> {
  String _selectedFilter = 'Todos'; // Default filter

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CustomHeader(title: 'Task Management'),
            
            // Filters Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildFilterChip('Todos'),
                  _buildFilterChip('En cola'),
                  _buildFilterChip('Completado'),
                  _buildFilterChip('Fallido'),
                ],
              ),
            ),
            
            // Actions Row (Pausar/Borrar)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildActionButton(Icons.pause, 'Pausar', 0.5), // Disabled look
                  const SizedBox(width: 8),
                  _buildActionButton(Icons.delete_outline, 'Borrar', 0.5), // Disabled look
                ],
              ),
            ),
            
            // Helper Text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Muestra las tareas en ejecución y las tareas en la cola que están esperando a ejecutarse. El sistema carga automáticamente las nuevas tareas en la cola siempre que haya espacio disponible. El número de tareas en ejecución está sujeto al número máximo de tareas simultáneas.',
                style: TextStyles.inputText.copyWith(fontSize: 12, height: 1.25, color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7)),
              ),
            ),
            
            const Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: 4, 
        onTap: (index) {
   
          Navigator.pop(context); 
 
        },
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final bool isSelected = _selectedFilter == label;
    final color = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent, 
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 1), 
        ),
        child: Text(
          label,
          style: TextStyles.inputText.copyWith(
            color: isSelected ? Theme.of(context).scaffoldBackgroundColor : color, 
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, double opacity) {
    final color = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;
    return Opacity(
      opacity: opacity,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyles.inputText.copyWith(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
