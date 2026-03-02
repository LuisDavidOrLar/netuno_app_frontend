import '../models/file_metadata.dart';

import 'dart:io';

abstract class FileRepository {
  Future<List<FileMetadata>> getFiles(String prefix, String userId); //*
  Future<void> createFolder(String folderPath, String userId); //*
  Future<String?> getDownloadUrl(String key, String userId); //*
  Future<int> getStorageUsage(String prefix, String userId); //*
  Future<void> deleteFile(String key, String userId); //*
}
