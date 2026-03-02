import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/config/app_config.dart';

class FileActionsApiService {
  static const String baseUrl = AppConfig.actionsApiBaseUrl;

  Future<bool> copyFile(String sourceKey, String destinationKey, String userId) async { //*
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/copy'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'sourceKey': sourceKey,
          'destinationKey': destinationKey,
          'userId': userId, //*
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error copying file: $e');
    }
  }

  Future<bool> deleteFile(String key, String userId) async { //*
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/delete?key=$key&userId=$userId'), //*
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error deleting file: $e');
    }
  }

  Future<bool> deleteFiles(List<String> keys, String userId) async { //*
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/delete-batch'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'keys': keys,
          'userId': userId, //*
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error deleting files: $e');
    }
  }

  Future<bool> moveFile(String sourceKey, String destinationKey, String userId) async { //*
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/move'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'sourceKey': sourceKey,
          'destinationKey': destinationKey,
          'userId': userId, //*
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Error moving file: $e');
    }
  }
}
