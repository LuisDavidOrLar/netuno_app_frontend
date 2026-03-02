import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/models/file_metadata.dart';
import 'package:mime/mime.dart'; // Add mime package dependency if not already there, or use logic similar to file_repository

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepositoryImpl();
});

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, List<FileMetadata>>(() {
  return FavoritesNotifier();
});

class FavoritesNotifier extends AsyncNotifier<List<FileMetadata>> {
  @override
  Future<List<FileMetadata>> build() async {
    final repository = ref.watch(favoritesRepositoryProvider);
    final userId = ref.watch(authProvider).value?.id;
    if (userId == null) {
      return [];
    }
    return _fetchFavorites(userId);
  }

  Future<List<FileMetadata>> _fetchFavorites(String userId) async {
    final repository = ref.read(favoritesRepositoryProvider); //* Use ref.read
    final keys = await repository.getFavorites(userId);
    return keys.map((key) {
      final name = key.split('/').last;
      return FileMetadata(
        key: key,
        name: name,
        isFolder: false, // Assuming favorites are files
        fileType: _getFileType(name),
        size: null, // Size not available from simple key list
        lastModified: null, // Date not available
      );
    }).toList();
  }

  Future<void> addFavorite(FileMetadata file) async {
    final userId = ref.read(authProvider).value?.id;
    if (userId == null) return;

    state = const AsyncValue.loading();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(favoritesRepositoryProvider); //*
      final updatedKeys = await repository.addFavorite(file.key, userId);
      // We could just re-fetch or optimistically update. 
      // Since addFavorite returns list of strings, we need to map again.
      // But we have the file metadata passed in, so we might want to use it?
      // For consistency with backend truth, let's map the returned keys.
      // But we lose the detailed metadata of the *other* files if we just map keys.
      // Actually, we should probably keep the existing metadata if key matches.
      
      // Better approach:
      // 1. Get current state (List<FileMetadata>)
      // 2. Add the new file to it if not present
      // 3. Or re-fetch. But re-fetch only gives keys.
      // 4. Ideally, backend `addFavorite` returns the updated list.
      
      // Since we only get keys back, if we want to show metadata, we might lose it on refresh if we don't have it cached or fetched.
      // But for MVP, since we accept "minimal metadata" for favorites view, maybe it's fine.
      // However, if we add from "My Files" (where we have full metadata) to Favorites, 
      // we would like Favorites view to ideally show that metadata if possible.
      // But if we refresh favorites view later, we only get keys.
      // So consistent behavior is: Favorites View shows minimal metadata (name/type).
      
      // If we want detailed metadata, we'd need backend change. 
      // Let's stick to minimal metadata for now as per plan context.
      
      return updatedKeys.map((key) {
         final name = key.split('/').last;
         return FileMetadata(
            key: key,
            name: name,
            isFolder: false,
            fileType: _getFileType(name),
         );
      }).toList();
    });
  }

  Future<void> removeFavorite(String fileKey) async {
    final userId = ref.read(authProvider).value?.id;
    if (userId == null) return;

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(favoritesRepositoryProvider); //*
      final updatedKeys = await repository.removeFavorite(fileKey, userId);
      return updatedKeys.map((key) {
         final name = key.split('/').last;
         return FileMetadata(
            key: key,
            name: name,
            isFolder: false,
            fileType: _getFileType(name),
         );
      }).toList();
    });
  }
  
  String _getFileType(String fileName) {
     final mimeType = lookupMimeType(fileName);
     if (mimeType != null) {
       if (mimeType.startsWith('image/')) return 'image';
       if (mimeType.startsWith('video/')) return 'video';
       if (mimeType.startsWith('audio/')) return 'audio';
       if (mimeType == 'application/pdf') return 'pdf';
       if (mimeType.contains('word') || mimeType.contains('document')) return 'document';
       if (mimeType.contains('zip') || mimeType.contains('compressed') || mimeType.contains('tar')) return 'compressed';
     }
     return 'other';
  }
  
  bool isFavorite(String fileKey) {
    return state.value?.any((f) => f.key == fileKey) ?? false;
  }
}
