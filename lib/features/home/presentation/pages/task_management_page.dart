import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/transfer_task.dart';
import '../providers/transfer_repository_provider.dart';
import '../widgets/transfer_list_item.dart';
import '../widgets/custom_header.dart';
import '../widgets/home_bottom_nav_bar.dart';
import '../../../../shared/styles/text_styles.dart';

class TaskManagementPage extends ConsumerStatefulWidget {
  const TaskManagementPage({super.key});

  @override
  ConsumerState<TaskManagementPage> createState() => _TaskManagementPageState();
}

class _TaskManagementPageState extends ConsumerState<TaskManagementPage> {
  String _selectedFilter = 'Todos'; //default
  final Set<String> _selectedIds = {};

  String _formatSize(int bytes) {
    if (bytes <= 0) return "0 B";
    double mb = bytes / (1024 * 1024);
    if (mb < 1) return "${(bytes / 1024).toStringAsFixed(1)} KB";
    if (mb >= 1024) return "${(mb / 1024).toStringAsFixed(2)} GB";
    return "${mb.toStringAsFixed(1)} MB";
  }

  bool _areAllPausedDownloads(List<TransferTask> selectedTasks) {
    if (selectedTasks.isEmpty) return false;
    return selectedTasks.every((t) => t.type == TransferType.download && t.status == TransferStatus.paused);
  }

  bool _areAllActiveDownloads(List<TransferTask> selectedTasks) {
    if (selectedTasks.isEmpty) return false;
    return selectedTasks.every((t) => t.type == TransferType.download && (t.status == TransferStatus.inProgress || t.status == TransferStatus.queued));
  }

  bool _hasUploads(List<TransferTask> selectedTasks) {
    return selectedTasks.any((t) => t.type == TransferType.upload);
  }

  void _handlePauseResume(List<TransferTask> selectedTasks) {
    if (_hasUploads(selectedTasks)) return; 

    if (_areAllPausedDownloads(selectedTasks)) {
      // Resume all
      final repository = ref.read(transferRepositoryProvider);
      for (final task in selectedTasks) {
        repository.resume(task.id);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reanudando ${selectedTasks.length} descargas...')),
      );
    } else if (_areAllActiveDownloads(selectedTasks)) {
      // Pause all
      final repository = ref.read(transferRepositoryProvider);
      for (final task in selectedTasks) {
        repository.pause(task.id);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pausando ${selectedTasks.length} descargas...')),
      );
    }
     setState(() => _selectedIds.clear());
  }

  void _deleteSelected() {
    final repository = ref.read(transferRepositoryProvider);
    for (final id in _selectedIds) {
      repository.delete(id);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Borrando ${_selectedIds.length} tareas...')),
    );
    setState(() => _selectedIds.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(title: 'Task Management'),
            
            // Filters Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('Todos'),
                    const SizedBox(width: 8),
                    _buildFilterChip('En cola'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Completado'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Fallido'),
                  ],
                ),
              ),
            ),
            
            Expanded(
              child: StreamBuilder<List<TransferTask>>(
                stream: ref.watch(transferRepositoryProvider).tasksStream,
                initialData: ref.watch(transferRepositoryProvider).tasks,
                builder: (context, snapshot) {
                  final tasks = snapshot.data ?? [];
                  final selectedTasks = tasks.where((t) => _selectedIds.contains(t.id)).toList();
                  
                  // Logic for button state
                  bool isPauseResumeEnabled = false;
                  bool isResumeMode = false;
                  
                  if (selectedTasks.isNotEmpty && !_hasUploads(selectedTasks)) {
                     if (_areAllPausedDownloads(selectedTasks)) {
                       isPauseResumeEnabled = true;
                       isResumeMode = true;
                     } else if (_areAllActiveDownloads(selectedTasks)) {
                       isPauseResumeEnabled = true;
                       isResumeMode = false;
                     }
                  }

                  // Delete is enabled if anything is selected
                  bool isDeleteEnabled = _selectedIds.isNotEmpty;

                  return Column(
                    children: [
                       // Actions Row (Move inside stream builder to access tasks for logic)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            _buildActionButton(
                              isResumeMode ? Icons.play_arrow : Icons.pause, 
                              isResumeMode ? 'Reanudar' : 'Pausar', 
                              isPauseResumeEnabled ? 1.0 : 0.5, 
                              onTap: isPauseResumeEnabled ? () => _handlePauseResume(selectedTasks) : null
                            ), 
                            const SizedBox(width: 8),
                            _buildActionButton(
                              Icons.delete_outline, 
                              'Borrar', 
                              isDeleteEnabled ? 1.0 : 0.5, 
                              onTap: isDeleteEnabled ? _deleteSelected : null
                            ), 
                          ],
                        ),
                      ),
                      
                      Expanded(
                        child: tasks.isEmpty ? Center(
                          child: Text(
                            'No active tasks', 
                            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5)),
                          ),
                        ) : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {

                             final filteredTasks = tasks.where((task) {
                                if (_selectedFilter == 'Todos') return true;
                                if (_selectedFilter == 'En cola') return task.status == TransferStatus.queued;
                                if (_selectedFilter == 'Completado') return task.status == TransferStatus.completed;
                                if (_selectedFilter == 'Fallido') return task.status == TransferStatus.failed;
                                return true;
                             }).toList();
                             
                             if (index >= filteredTasks.length) return const SizedBox();
                             
                            final task = filteredTasks[index];
                            final totalStr = _formatSize(task.totalBytes);
                            final currentStr = _formatSize(task.transferredBytes);
                            final progressText = '$currentStr / $totalStr';
                            
                            return TransferListItem(
                              title: task.title,
                              progressText: progressText,
                              speedText: '${(task.speed / 1024 / 1024).toStringAsFixed(1)} MB/s', 
                              progress: task.progress,
                              status: task.status,
                              fileType: task.fileType,
                              type: task.type,
                              isSelected: _selectedIds.contains(task.id),
                              onTap: () {
                                setState(() {
                                  if (_selectedIds.contains(task.id)) {
                                    _selectedIds.remove(task.id);
                                  } else {
                                    _selectedIds.add(task.id);
                                  }
                                });
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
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

  Widget _buildActionButton(IconData icon, String label, double opacity, {VoidCallback? onTap}) {
    final color = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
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
      ),
    );
  }
}
