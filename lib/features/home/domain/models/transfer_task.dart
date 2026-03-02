enum TransferType { upload, download }

enum TransferStatus {
  queued,
  inProgress,
  paused,
  completed,
  failed,
}

class TransferTask {
  final String id;
  final String title;
  final TransferType type;
  final String fileType;
  final String? sourceUrl; // URL for downloads or key for uploads

  // ahora no son final para poder actualizarlos (progreso, total, etc.)
  int totalBytes;
  int transferredBytes;
  TransferStatus status;
  double speed; // bytes por segundo

  // For speed calculation
  DateTime? lastUpdatedTime;
  int lastTransferredBytes;

  TransferTask({
    required this.id,
    required this.title,
    required this.type,
    required this.fileType,
    this.sourceUrl,
    this.totalBytes = 0,
    this.transferredBytes = 0,
    this.status = TransferStatus.queued,
    this.speed = 0,
    this.lastTransferredBytes = 0,
  });

  double get progress {
    if (totalBytes == 0) return 0;
    return transferredBytes / totalBytes;
  }
}
