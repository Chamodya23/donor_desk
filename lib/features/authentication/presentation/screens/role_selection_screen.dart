import 'package:flutter/material.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../shared/enums/user_type.dart';
import '../../../donor/presentation/screens/donor_dashboard.dart';
import '../../../recipient/presentation/screens/recipient_dashboard.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.gradientBlueTop, AppColors.gradientBlueBottom],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header Section
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingXL),
                  child: Column(
                    children: [
                      // App Logo/Icon
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          size: 48,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingXL),

                      // Title
                      Text(
                        'Choose Your Role',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSizes.paddingM),

                      // Subtitle
                      Text(
                        'Select how you want to make a difference',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Role Selection Cards
                Container(
                  margin: const EdgeInsets.all(AppSizes.paddingL),
                  padding: const EdgeInsets.all(AppSizes.paddingXL),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Donor Card
                      _buildModernRoleCard(
                        context: context,
                        userType: UserType.donor,
                        title: 'Donor',
                        description:
                            'I want to donate items or money to help others',
                        icon: Icons.favorite_rounded,
                        primaryColor: AppColors.primaryBlue,
                        gradientColors: const [
                          AppColors.primaryBlue,
                          AppColors.primaryBlueDark,
                        ],
                        features: [
                          'Donate books, uniforms & ICT tools',
                          'Track your impact',
                          'Direct connection with recipients',
                        ],
                      ),

                      const SizedBox(height: AppSizes.paddingXL),

                      // Recipient Card
                      _buildModernRoleCard(
                        context: context,
                        userType: UserType.recipient,
                        title: 'Recipient',
                        description:
                            'I need help and want to request donations',
                        icon: Icons.handshake_rounded,
                        primaryColor: AppColors.primaryGreen,
                        gradientColors: const [
                          AppColors.primaryGreen,
                          AppColors.primaryGreenDark,
                        ],
                        features: [
                          'Create verified requests',
                          'Connect with generous donors',
                          'Track donation progress',
                        ],
                      ),
                    ],
                  ),
                ),

                // Bottom Spacing
                const SizedBox(height: AppSizes.paddingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernRoleCard({
    required BuildContext context,
    required UserType userType,
    required String title,
    required String description,
    required IconData icon,
    required Color primaryColor,
    required List<Color> gradientColors,
    required List<String> features,
  }) {
    return GestureDetector(
      onTap: () => _navigateToDashboard(context, userType),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primaryColor.withValues(alpha: 0.05),
              primaryColor.withValues(alpha: 0.02),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _navigateToDashboard(context, userType),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingXL),
              child: Column(
                children: [
                  // Header with Icon and Title
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: gradientColors),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(icon, color: AppColors.white, size: 28),
                      ),
                      const SizedBox(width: AppSizes.paddingL),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              description,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: primaryColor.withValues(alpha: 0.6),
                        size: 20,
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSizes.paddingL),

                  // Features List
                  Column(
                    children: features
                        .map(
                          (feature) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    feature,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: AppSizes.paddingL),

                  // Action Button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: gradientColors),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Continue as $title',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: AppColors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToDashboard(BuildContext context, UserType userType) {
    if (userType == UserType.donor) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const DonorDashboard()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const RecipientDashboard()),
      );
    }
  }
}
