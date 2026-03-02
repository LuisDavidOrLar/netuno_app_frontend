import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/styles/app_colors.dart';
import 'profile_menu_bottom_sheet.dart';
import '../../data/repositories/file_repository_impl.dart';
import '../../domain/models/transfer_task.dart';
import '../providers/transfer_events_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart'; //*

class HomeHeader extends ConsumerStatefulWidget {
  const HomeHeader({super.key});

  @override
  ConsumerState<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<HomeHeader> {
  final _repository = FileRepositoryImpl();
  late Future<int> _storageFuture;
  final double _totalCapacityGB = 100.0;

  @override
  void initState() {
    super.initState();
    _refreshStorage();
  }

  void _refreshStorage() {
    final userId = ref.read(authProvider).value?.id ?? ''; //*
    setState(() {
      _storageFuture = _repository.getStorageUsage('', userId); //*
    });
  }

  String _formatSize(int bytes) {
    if (bytes <= 0) return "0 GB";
    double gb = bytes / (1024 * 1024 * 1024);
    if (gb < 0.1) return "0.1 GB";
    return "${gb.toStringAsFixed(1)} GB";
  }

  @override
  Widget build(BuildContext context) {
    // Listen to transfer events to refresh storage on upload completion
    ref.listen(transferEventsProvider, (previous, next) {
      next.whenData((tasks) {
        bool hasCompletedUpload = tasks.any((t) => t.status == TransferStatus.completed && t.type == TransferType.upload);
        if (hasCompletedUpload) {
          // Debouncing might be good but for now simple:
          _refreshStorage();
        }
      });
    });

    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 48, bottom: 24),
      child: FutureBuilder<int>(
        future: _storageFuture,
        builder: (context, snapshot) {
          int usedBytes = snapshot.data ?? 0;
          double usedGB = usedBytes / (1024 * 1024 * 1024);
          double percentage = (usedGB / _totalCapacityGB).clamp(0.0, 1.0);
          int percentageInt = (percentage * 100).round();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(),
                  IconButton(
                    icon: const Icon(Icons.menu),
                    color: Colors.white,
                    iconSize: 24,
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (context) => const ProfileMenuBottomSheet(),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              Text(
                'Hola,\n${ref.watch(authProvider).value?.username ?? 'Usuario'}', //*
                style: GoogleFonts.openSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textWhite,
                  height: 1.25,
                ),
              ),
              
              const SizedBox(height: 24),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$percentageInt% almacenamiento utilizado',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textWhite,
                    ),
                  ),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Progress Bar
              LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.progressBackground,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: constraints.maxWidth * percentage,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.vectorBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  );
                },
              ),
              
              const SizedBox(height: 12),
              
              Text(
                '${_formatSize(usedBytes)} de ${_totalCapacityGB.toInt()} GB',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.inputBackground,
                ),
              ), 
            ],
          );
        }
      ),
    );
  }
}
