import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../shared/styles/app_colors.dart';
import 'profile_menu_bottom_sheet.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 48, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Notification/Menu (Placeholder using provided CSS logic)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(), // Spacer if needed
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
            'Hola,\nUsername',
            style: GoogleFonts.openSans(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
              height: 1.25,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Storage Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '0% almacenamiento utilizado',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textWhite,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Progress Bar
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.progressBackground,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                width: 10, // Approx 60% of 358
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.vectorBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Text(
            '0 GB de 100 GB',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.inputBackground,
            ),
          ),
        ],
      ),
    );
  }
}
