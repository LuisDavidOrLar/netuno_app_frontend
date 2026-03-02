import 'dart:async';
import 'dart:io';
import 'package:mime/mime.dart';
import '../../domain/models/transfer_task.dart';
import '../../domain/repositories/transfer_repository.dart';
import '../services/file_api_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:background_downloader/background_downloader.dart';
import '../../../../core/config/app_config.dart';

class TransferRepositoryImpl implements TransferRepository {
  final Map<String, TransferTask> _tasks = {};
  final StreamController<List<TransferTask>> _tasksController = StreamController.broadcast();

  TransferRepositoryImpl() {
    _init();
  }

  void _init() {
    // Listen to background downloader updates
    FileDownloader().updates.listen((update) {
      if (update is TaskStatusUpdate) {
        _handleStatusUpdate(update);
      } else if (update is TaskProgressUpdate) {
        _handleProgressUpdate(update);
      }
    });
  }

  @override
  Stream<List<TransferTask>> get tasksStream => _tasksController.stream;
  
  @override
  List<TransferTask> get tasks => _tasks.values.toList();

  String _generateId() => 'task_${DateTime.now().millisecondsSinceEpoch}';

  void _notify() => _tasksController.add(_tasks.values.toList());

  void _handleStatusUpdate(TaskStatusUpdate update) {
    final task = _tasks[update.task.taskId];
    if (task == null) return;

    switch (update.status) {
      case TaskStatus.enqueued:
        task.status = TransferStatus.queued;
        break;
      case TaskStatus.running:
        task.status = TransferStatus.inProgress;
        break;
      case TaskStatus.complete:
        task.status = TransferStatus.completed;
        // Ensure progress reflects 100%
        if (task.totalBytes > 0) {
          task.transferredBytes = task.totalBytes;
        }
        
        // If it is a download, move to public Downloads folder
        if (update.task is DownloadTask) {
          FileDownloader().moveToSharedStorage(update.task as DownloadTask, SharedStorage.downloads);
        }
        break;
      case TaskStatus.notFound:
      case TaskStatus.failed:
        task.status = TransferStatus.failed;
        break;
      case TaskStatus.canceled:
        break;
      case TaskStatus.paused:
        task.status = TransferStatus.paused;
        break;
      case TaskStatus.waitingToRetry:
        task.status = TransferStatus.queued;
        break;
    }
    _notify();
  }

  void _handleProgressUpdate(TaskProgressUpdate update) {
    final task = _tasks[update.task.taskId];
    if (task == null) return;

    if (update.hasExpectedFileSize) {
       task.totalBytes = update.expectedFileSize.toInt();
       task.transferredBytes = (update.progress * task.totalBytes).toInt();
    }
    
    // Speed calculation
    final now = DateTime.now();
    if (task.lastUpdatedTime == null) {
       task.lastUpdatedTime = now;
       task.lastTransferredBytes = task.transferredBytes;
    } else {
       final diff = now.difference(task.lastUpdatedTime!).inMilliseconds;
       if (diff >= 500) { // Update every 500ms
          final deltaBytes = task.transferredBytes - task.lastTransferredBytes;
          if (deltaBytes > 0) {
             task.speed = deltaBytes / (diff / 1000);
          }
          task.lastUpdatedTime = now;
          task.lastTransferredBytes = task.transferredBytes;
       }
    }
    
    _notify();
  }

  @override
  void enqueueUpload(File file, String prefix, String userId) { //*
    print('Enqueueing upload with prefix: "$prefix" user: "$userId"'); //*
    final id = _generateId();
    final fileName = file.path.split(Platform.pathSeparator).last;
    final task = TransferTask(
      id: id,
      title: fileName,
      type: TransferType.upload,
      fileType: fileName.split('.').last.toLowerCase(),
    );

    _tasks[id] = task;
    _notify();
    _initiateUpload(task, file, prefix, userId); //*
  }

  @override
  void enqueueDownload(String url, String fileName) {
    final id = _generateId();
    final task = TransferTask(
      id: id,
      title: fileName,
      type: TransferType.download,
      fileType: fileName.split('.').last.toLowerCase(),
      sourceUrl: url,
    );

    _tasks[id] = task;
    _notify();
    
    final downloadTask = DownloadTask(
      taskId: id,
      url: url,
      filename: fileName,
      updates: Updates.statusAndProgress,
      allowPause: true,
      baseDirectory: BaseDirectory.applicationDocuments,
    );
    
    FileDownloader().enqueue(downloadTask);
  }

  Future<void> _initiateUpload(TransferTask task, File file, String prefix, String userId) async { //*
    try {
      task.status = TransferStatus.inProgress;
      _notify();

      task.totalBytes = await file.length();
      
      // Determine content type using mime package for accurate detection
      final fileName = file.path.split(Platform.pathSeparator).last;
      String? contentType = lookupMimeType(fileName);
      
      // Fallback to octet-stream if mime type cannot be determined
      contentType ??= 'application/octet-stream';

      final fullPath = '$prefix$fileName'; 

      final uploadUrl = await FileApiService().getUploadUrl(fullPath, contentType, userId); //*

      final uploadTask = UploadTask(
        taskId: task.id,
        url: uploadUrl,
        filename: fileName,
        baseDirectory: BaseDirectory.temporary, 
        httpRequestMethod: 'PUT',
        headers: {
          'Content-Type': contentType,
        },
        post: 'binary',
        updates: Updates.statusAndProgress,
      );

      final tempDir = await getTemporaryDirectory();
      final destination = File('${tempDir.path}/$fileName');
      if (file.path != destination.path) {
        await file.copy(destination.path);
      }

      await FileDownloader().enqueue(uploadTask);
    } catch (e) {
      print('Upload initiation failed: $e');
      task.status = TransferStatus.failed;
      _notify();
    }
  }

  @override
  Future<void> pause(String taskId) async {
    final task = _tasks[taskId];
    if (task == null) return;

    if (task.type == TransferType.upload) {
        await FileDownloader().cancelTasksWithIds([taskId]);
        task.status = TransferStatus.paused;
    } else {
      // Download pause logic
      if (task.sourceUrl != null) {
          final downloadTask = DownloadTask(
              taskId: taskId,
              url: task.sourceUrl!,
              filename: task.title,
              baseDirectory: BaseDirectory.applicationDocuments,
              updates: Updates.statusAndProgress,
              allowPause: true,
          );
          await FileDownloader().pause(downloadTask);
      }
    }
    _notify();
  }

  @override
  Future<void> resume(String taskId) async {
    final task = _tasks[taskId];
    if (task == null) return;

    if (task.type == TransferType.download && task.sourceUrl != null) {
        final downloadTask = DownloadTask(
            taskId: taskId,
            url: task.sourceUrl!,
            filename: task.title,
            baseDirectory: BaseDirectory.applicationDocuments,
            updates: Updates.statusAndProgress,
            allowPause: true,
        );
        await FileDownloader().resume(downloadTask);
    }
    // Note: Upload resume requires re-initiating which needs original file and prefix
  }

  @override
  Future<void> delete(String taskId) async {
     await FileDownloader().cancelTasksWithIds([taskId]);
     _tasks.remove(taskId);
     _notify();
  }
}
