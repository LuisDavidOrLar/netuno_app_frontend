abstract class FavoritesRepository {
  Future<List<String>> getFavorites(String userId);
  Future<List<String>> addFavorite(String fileKey, String userId);
  Future<List<String>> removeFavorite(String fileKey, String userId);
}
