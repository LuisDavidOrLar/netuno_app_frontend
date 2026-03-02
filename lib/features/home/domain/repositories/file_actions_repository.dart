abstract class FileActionsRepository {
  Future<bool> copyFile(String sourceKey, String destinationKey, String userId); //*
  Future<bool> deleteFile(String key, String userId); //*
  Future<bool> deleteFiles(List<String> keys, String userId); //*
  Future<bool> moveFile(String sourceKey, String destinationKey, String userId); //*
}
