import 'package:flutter/material.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

class DonorBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const DonorBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.textSecondary,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 12,
        ),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home), 
            label: AppLocalizations.of(context)!.home
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.search), 
            label: AppLocalizations.of(context)!.requests
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.volunteer_activism),
            label: AppLocalizations.of(context)!.volunteer,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person), 
            label: AppLocalizations.of(context)!.profile
          ),
        ],
      ),
    );
  }
}
