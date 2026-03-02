import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/file_metadata.dart';
import '../../../../core/config/app_config.dart';

class FileApiService {
  static const String baseUrl = AppConfig.apiBaseUrl;

  Future<List<FileMetadata>> listFiles(String prefix, String userId) async { //*
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/list?prefix=$prefix&userId=$userId'), //*
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        
        final List<FileMetadata> combinedList = [];

        // Process folders
        if (data['folders'] != null) {
          final List<dynamic> folders = data['folders'];
          combinedList.addAll(folders.map((folderName) {
            // Remove trailing slash for display if backend still sends it
            final displayName = folderName.endsWith('/') 
                ? folderName.substring(0, folderName.length - 1) 
                : folderName;
                
            return FileMetadata(
              key: prefix + folderName, // Keep original for key/navigation
              name: displayName,
              isFolder: true,
              fileType: 'folder',
              size: null,
              lastModified: null,
            );
          }));
        }

        // Process files
        if (data['files'] != null) {
          final List<dynamic> files = data['files'];
          combinedList.addAll(files.map((json) => FileMetadata.fromJson(json)));
        }

        return combinedList;
      } else {
        throw Exception('Failed to load files: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching files: $e');
    }
  }

  Future<void> createFolder(String folderPath, String userId) async { //*
    try {
      // Ensure trailing slash for folder representation
      if (!folderPath.endsWith('/')) {
        folderPath += '/';
      }

      final response = await http.post(
        Uri.parse('$baseUrl/folder?folderPath=$folderPath&userId=$userId'), //*
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to create folder: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating folder: $e');
    }
  }
  Future<String> getUploadUrl(String fullPath, String contentType, String userId) async { //*
    try {
      final signedUrlResponse = await http.post(
        Uri.parse('$baseUrl/signed-url'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'fileName': fullPath,
          'contentType': contentType,
          'userId': userId, //*
        }),
      );

      if (signedUrlResponse.statusCode != 200) {
        throw Exception('Failed to get signed URL: ${signedUrlResponse.statusCode}');
      }

      final signedData = json.decode(signedUrlResponse.body);
      return signedData['uploadUrl'];
    } catch (e) {
      throw Exception('Error getting upload URL: $e');
    }
  }

  Future<String?> generateDownloadUrl(String key, String userId) async { //*
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/download?fileName=$key&userId=$userId'), //*
      );
      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception('Failed to generate download URL: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error generating download URL: $e');
    }
  }

  Future<int> getStorageUsage(String prefix, String userId) async { //*
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/storage-usage?prefix=$prefix&userId=$userId'), //*
      );
      if (response.statusCode == 200) {
        return int.parse(response.body);
      } else {
        throw Exception('Failed to get storage usage: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting storage usage: $e');
    }
  }
  Future<void> deleteFile(String key, String userId) async { //*
    try {
      print(' Requesting delete for: $key');
      
      final signedUrlResponse = await http.post(
        Uri.parse('$baseUrl/signed-url'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'fileName': key,
          'method': 'DELETE', 
          'contentType': '',
          'userId': userId, //* 
        }),
      );

      if (signedUrlResponse.statusCode != 200) {
        throw Exception('Failed to get signed URL for delete: ${signedUrlResponse.statusCode}');
      }
      
      final Map<String, dynamic> signedData = json.decode(signedUrlResponse.body);
      final String deleteUrl = signedData['uploadUrl']; 
      
      final response = await http.delete(Uri.parse(deleteUrl));
      
      if (response.statusCode < 200 || response.statusCode > 299) {
         throw Exception('Direct delete failed: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}