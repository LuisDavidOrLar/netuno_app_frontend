import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/file_metadata.dart';
import '../../domain/models/transfer_task.dart'; //*
import '../../data/repositories/file_repository_impl.dart';
import 'current_path_provider.dart';
import 'transfer_events_provider.dart';
import 'transfer_repository_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart'; //*

import 'dart:io';

final fileListProvider = AsyncNotifierProvider<FileListNotifier, List<FileMetadata>>(() {
  return FileListNotifier();
});

class FileListNotifier extends AsyncNotifier<List<FileMetadata>> {
  late final _repository = FileRepositoryImpl();

  @override
  Future<List<FileMetadata>> build() async {
    final authState = ref.watch(authProvider); //*
    final userId = authState.value?.id ?? ''; //*
    final currentPath = ref.watch(currentPathProvider);
    
    // Listen to transfer events to auto-refresh on completion
    ref.listen(transferEventsProvider, (previous, next) {
      next.whenData((tasks) {
        // Check if any upload task just completed
        final hasCompletedUpload = tasks.any((task) => 
          task.status == TransferStatus.completed && 
          task.type == TransferType.upload
        );
        
        if (hasCompletedUpload) {
           ref.invalidateSelf();
        }
      });
    });

    return _fetchFiles(currentPath, userId); //*
  }

  Future<List<FileMetadata>> _fetchFiles(String path, String userId) async { //*
    try {
      return await _repository.getFiles(path, userId); //*
    } catch (e) {
      throw e;
    }
  }

  Future<void> refresh() async {
    // Trigger a rebuild
    ref.invalidateSelf();
    await future; // Wait for it to complete
  }

  Future<void> createFolder(String folderName) async { //*
    final currentPath = ref.read(currentPathProvider);
    final userId = ref.read(authProvider).value?.id ?? ''; //*
    final fullPath = '$currentPath$folderName';
    
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repository.createFolder(fullPath, userId); //*
      return _fetchFiles(currentPath, userId); //*
    });
  }

  Future<void> uploadFile(File file, {String? path}) async {
    final String targetPath = path ?? ref.read(currentPathProvider);
    print('FileListNotifier: Uploading file. Target path: "$targetPath"');
    
    final repository = ref.read(transferRepositoryProvider);
    final userId = ref.read(authProvider).value?.id ?? ''; //*
    repository.enqueueUpload(file, targetPath, userId); //*

  }

  Future<void> deleteFile(String key) async {
      final userId = ref.read(authProvider).value?.id ?? ''; //*
      state = const AsyncValue.loading();
      state = await AsyncValue.guard(() async {
        await _repository.deleteFile(key, userId); //*
        return _fetchFiles(ref.read(currentPathProvider), userId); //*
      });
  }
}
