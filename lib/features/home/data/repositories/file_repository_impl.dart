import 'dart:io';
import '../../domain/repositories/file_repository.dart';
import '../../domain/models/file_metadata.dart';
import '../services/file_api_service.dart';
import '../../../../core/config/app_config.dart';

class FileRepositoryImpl implements FileRepository {
  final FileApiService _apiService;

  FileRepositoryImpl({FileApiService? apiService}) 
      : _apiService = apiService ?? FileApiService();

  @override
  Future<List<FileMetadata>> getFiles(String relativePrefix, String userId) async { //*
    // final fullPrefix = _applyBasePrefix(relativePrefix); //*
    return await _apiService.listFiles(relativePrefix, userId); //*
  }

  @override
  Future<void> createFolder(String relativePath, String userId) async { //*
    // final fullPath = _applyBasePrefix(relativePath); //*
    return await _apiService.createFolder(relativePath, userId); //*
  }

  @override
  Future<String?> getDownloadUrl(String key, String userId) async { //*
    // key already includes base prefix from listing
    return await _apiService.generateDownloadUrl(key, userId); //*
  }

  @override
  Future<int> getStorageUsage(String relativePrefix, String userId) async { //*
    // final fullPrefix = _applyBasePrefix(relativePrefix); //*
    return await _apiService.getStorageUsage(relativePrefix, userId); //*
  }

  @override
  Future<void> deleteFile(String key, String userId) async { //*
    return await _apiService.deleteFile(key, userId); //*
  }
}

