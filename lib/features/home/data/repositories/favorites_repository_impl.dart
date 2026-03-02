import '../../domain/repositories/favorites_repository.dart';
import '../services/favorites_api_service.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesApiService _apiService;

  FavoritesRepositoryImpl({FavoritesApiService? apiService})
      : _apiService = apiService ?? FavoritesApiService();

  @override
  Future<List<String>> addFavorite(String fileKey, String userId) async {
    return await _apiService.addFavorite(fileKey, userId);
  }

  @override
  Future<List<String>> getFavorites(String userId) async {
    return await _apiService.getFavorites(userId);
  }

  @override
  Future<List<String>> removeFavorite(String fileKey, String userId) async {
    return await _apiService.removeFavorite(fileKey, userId);
  }
}
