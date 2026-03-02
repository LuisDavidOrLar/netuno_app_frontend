import 'dart:io';
import '../models/transfer_task.dart';

abstract class TransferRepository {
  Stream<List<TransferTask>> get tasksStream;
  List<TransferTask> get tasks;
  
  void enqueueUpload(File file, String prefix, String userId); //*
  void enqueueDownload(String url, String fileName);
  Future<void> pause(String taskId);
  Future<void> resume(String taskId);
  Future<void> delete(String taskId);
}
