import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/transfer_task.dart';
import 'transfer_repository_provider.dart';

final transferEventsProvider = StreamProvider<List<TransferTask>>((ref) {
  final repository = ref.watch(transferRepositoryProvider);
  return repository.tasksStream;
});
