import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/file_metadata.dart';
import '../../domain/models/transfer_task.dart'; //*
import '../../data/repositories/file_repository_impl.dart';
import 'transfer_events_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart'; //*

final recentFilesProvider = AsyncNotifierProvider<RecentFilesNotifier, List<FileMetadata>>(() {
  return RecentFilesNotifier();
});

class RecentFilesNotifier extends AsyncNotifier<List<FileMetadata>> {
  late final _repository = FileRepositoryImpl();

  @override
  Future<List<FileMetadata>> build() async {
    final authState = ref.watch(authProvider); //*
    final userId = authState.value?.id ?? ''; //*
    // Refresh on transfer completion
    ref.listen(transferEventsProvider, (previous, next) {
      next.whenData((tasks) {
        final hasCompletedUpload = tasks.any((task) => 
          task.status == TransferStatus.completed && 
          task.type == TransferType.upload
        );
        if (hasCompletedUpload) {
          ref.invalidateSelf();
        }
      });
    });
 
    return _fetchRecentFiles(userId); //*
  }
 
  Future<List<FileMetadata>> _fetchRecentFiles(String userId) async { //*
    try {
      // Fetch files from the root base prefix (relative prefix "")
      final files = await _repository.getFiles("", userId); //*
      
      // Filter out folders and sort by last modified date (newest first)
      final onlyFiles = files.where((f) => !f.isFolder).toList();
      
      onlyFiles.sort((a, b) {
        if (a.lastModified == null) return 1;
        if (b.lastModified == null) return -1;
        return b.lastModified!.compareTo(a.lastModified!);
      });

      // Take only the first 4
      return onlyFiles.take(4).toList();
    } catch (e) {
      rethrow;
    }
  }
}
