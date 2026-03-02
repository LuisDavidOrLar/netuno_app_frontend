import '../../domain/repositories/file_actions_repository.dart';
import '../services/file_actions_api_service.dart';
import '../../../../core/config/app_config.dart';

class FileActionsRepositoryImpl implements FileActionsRepository {
  final FileActionsApiService _apiService;

  FileActionsRepositoryImpl({FileActionsApiService? apiService})
      : _apiService = apiService ?? FileActionsApiService();
      
  @override
  Future<bool> copyFile(String sourceKey, String destinationKey, String userId) async { //*
    // final fullDestinationKey = _applyBasePrefix(destinationKey); //*
    return await _apiService.copyFile(sourceKey, destinationKey, userId); //*
  }

  @override
  Future<bool> deleteFile(String key, String userId) async { //*
    return await _apiService.deleteFile(key, userId); //*
  }

  @override
  Future<bool> deleteFiles(List<String> keys, String userId) async { //*
    return await _apiService.deleteFiles(keys, userId); //*
  }

  @override
  Future<bool> moveFile(String sourceKey, String destinationKey, String userId) async { //*
    // final fullDestinationKey = _applyBasePrefix(destinationKey); //*
    return await _apiService.moveFile(sourceKey, destinationKey, userId); //*
  }
}
