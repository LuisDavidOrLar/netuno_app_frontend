import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/transfer_task.dart';
import '../../../auth/presentation/providers/auth_providers.dart'; //*
import '../../domain/repositories/file_actions_repository.dart';
import '../../data/repositories/file_actions_repository_impl.dart';
import 'file_list_provider.dart';
import '../../domain/models/clipboard_state.dart';

final fileActionsRepositoryProvider = Provider<FileActionsRepository>((ref) {
  return FileActionsRepositoryImpl();
});

class FileActionsNotifier extends AsyncNotifier<void> {
  late final FileActionsRepository _repository;

  @override
  Future<void> build() async {
    _repository = ref.watch(fileActionsRepositoryProvider);
    // userId will be read from state in methods since this is an AsyncNotifier
  }

  Future<void> copyFile(String sourceKey, String destinationKey) async {
    final userId = ref.read(authProvider).value?.id ?? ''; //*
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final success = await _repository.copyFile(sourceKey, destinationKey, userId); //*
      if (success) {
        ref.read(fileListProvider.notifier).refresh();
      } else {
        throw Exception('Failed to copy file');
      }
    });
  }

  Future<void> deleteFile(String key) async {
    final userId = ref.read(authProvider).value?.id ?? ''; //*
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final success = await _repository.deleteFile(key, userId); //*
      if (success) {
        ref.read(fileListProvider.notifier).refresh();
      } else {
        throw Exception('Failed to delete file');
      }
    });
  }

  Future<void> deleteFiles(List<String> keys) async {
    final userId = ref.read(authProvider).value?.id ?? ''; //*
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final success = await _repository.deleteFiles(keys, userId); //*
      if (success) {
        ref.read(fileListProvider.notifier).refresh();
      } else {
        throw Exception('Failed to delete files');
      }
    });
  }

  Future<void> moveFile(String sourceKey, String destinationKey) async {
    final userId = ref.read(authProvider).value?.id ?? ''; //*
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final success = await _repository.moveFile(sourceKey, destinationKey, userId); //*
      if (success) {
        ref.read(fileListProvider.notifier).refresh();
      } else {
        throw Exception('Failed to move file');
      }
    });
  }

  Future<void> pasteFiles(String destinationFolder, List<String> sourceKeys, ClipboardAction action) async {
    final userId = ref.read(authProvider).value?.id ?? ''; //*
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // Destination must include the userId prefix, same as source keys
      // currentPath is relative (e.g. "prueba/yj/"), but OBS keys start with "userId/"
      String folder = destinationFolder;
      if (folder.isNotEmpty && !folder.endsWith('/')) {
        folder = '$folder/';
      }
      // Prepend userId to match the full OBS key format //*
      final fullDestinationPrefix = userId.isNotEmpty ? '$userId/$folder' : folder;
      
      for (final key in sourceKeys) {
        final fileName = key.split('/').last;
        final destinationKey = '$fullDestinationPrefix$fileName';
        
        bool success;
        if (action == ClipboardAction.copy) {
          success = await _repository.copyFile(key, destinationKey, userId); //*
        } else {
          success = await _repository.moveFile(key, destinationKey, userId); //*
        }
        
        if (!success) {
          throw Exception('Failed to ${action == ClipboardAction.copy ? 'copy' : 'move'} $fileName');
        }
      }
      ref.read(fileListProvider.notifier).refresh();
    });
  }
}

final fileActionsProvider = AsyncNotifierProvider<FileActionsNotifier, void>(() {
  return FileActionsNotifier();
});
