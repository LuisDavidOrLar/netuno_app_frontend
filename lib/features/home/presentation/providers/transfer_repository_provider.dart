import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/transfer_repository.dart';
import '../../data/repositories/transfer_repository_impl.dart';

final transferRepositoryProvider = Provider<TransferRepository>((ref) {
  ref.keepAlive();
  return TransferRepositoryImpl();
});
