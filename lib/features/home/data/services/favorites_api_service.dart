import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/config/app_config.dart';

class FavoritesApiService {
  static const String baseUrl = '${AppConfig.actionsApiBaseUrl}/favorites';

  Future<List<String>> getFavorites(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl?userId=$userId'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['favoriteFiles'] ?? []);
      } else {
        throw Exception('Failed to load favorites');
      }
    } catch (e) {
      throw Exception('Error getting favorites: $e');
    }
  }

  Future<List<String>> addFavorite(String fileKey, String userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/add'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userId,
          'fileKey': fileKey,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['favoriteFiles'] ?? []);
      } else {
        throw Exception('Failed to add favorite: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error adding favorite: $e');
    }
  }

  Future<List<String>> removeFavorite(String fileKey, String userId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/remove?userId=$userId&fileKey=$fileKey'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['favoriteFiles'] ?? []);
      } else {
        throw Exception('Failed to remove favorite');
      }
    } catch (e) {
      throw Exception('Error removing favorite: $e');
    }
  }
}
