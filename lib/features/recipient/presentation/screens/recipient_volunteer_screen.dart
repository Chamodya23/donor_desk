import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import 'create_volunteer_request_screen.dart';
import 'my_volunteer_requests_screen.dart';
import '../../../volunteer/presentation/bloc/volunteer_request_bloc.dart';
import '../../../../core/repositories/volunteer_request_repository.dart';
import '../../../../core/repositories/volunteer_application_repository.dart';
import '../../../../core/services/volunteer_request_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/language_toggle_button.dart';

class RecipientVolunteerScreen extends StatefulWidget {
  const RecipientVolunteerScreen({super.key});

  @override
  State<RecipientVolunteerScreen> createState() =>
      _RecipientVolunteerScreenState();
}

class _RecipientVolunteerScreenState extends State<RecipientVolunteerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(AppLocalizations.of(context)!.requestVolunteers),
        actions: const [LanguageToggleButton(isCompact: true)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryGreen, AppColors.primaryGreenDark],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.white,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!.requestVolunteers,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  Text(
                    AppLocalizations.of(context)!.requestVolunteersToHelp,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // How it works section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSizes.paddingL),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'How it works',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSizes.paddingL),
                          Row(
                            children: [
                              _buildStepItem('1', 'Create request'),
                              const SizedBox(width: AppSizes.paddingL),
                              _buildStepItem('2', 'Review applications'),
                              const SizedBox(width: AppSizes.paddingL),
                              _buildStepItem('3', 'Select volunteers'),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSizes.paddingXL),

                    // Quick Actions
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingM),

                    // Quick Access Cards
                    _buildQuickAccessCard(
                      title: 'Create Volunteer Request',
                      description:
                          'Request volunteers for teaching, mentoring, or workshops',
                      icon: Icons.add_circle_outline,
                      color: AppColors.primaryGreen,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => BlocProvider(
                              create: (context) => VolunteerRequestBloc(
                                volunteerRequestService:
                                    VolunteerRequestService(
                                      volunteerRequestRepository:
                                          VolunteerRequestRepository(),
                                      volunteerApplicationRepository:
                                          VolunteerApplicationRepository(),
                                    ),
                              ),
                              child: const CreateVolunteerRequestScreen(),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    _buildQuickAccessCard(
                      title: 'My Volunteer Requests',
                      description: 'View and manage your volunteer requests',
                      icon: Icons.list_alt,
                      color: AppColors.primaryBlue,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => BlocProvider(
                              create: (context) => VolunteerRequestBloc(
                                volunteerRequestService:
                                    VolunteerRequestService(
                                      volunteerRequestRepository:
                                          VolunteerRequestRepository(),
                                      volunteerApplicationRepository:
                                          VolunteerApplicationRepository(),
                                    ),
                              ),
                              child: const MyVolunteerRequestsScreen(),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: AppSizes.paddingXL),

                    // Volunteer Types
                    const Text(
                      'Types of Volunteers You Can Request',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingM),

                    _buildVolunteerTypeCard(
                      title: 'Teaching Volunteers',
                      description:
                          'Request volunteers to help with teaching subjects like Mathematics, Science, English, etc.',
                      icon: Icons.school,
                      color: AppColors.primaryBlue,
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    _buildVolunteerTypeCard(
                      title: 'Mentoring Volunteers',
                      description:
                          'Request volunteers to provide one-on-one or group mentoring sessions for students.',
                      icon: Icons.psychology,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    _buildVolunteerTypeCard(
                      title: 'Workshop Volunteers',
                      description:
                          'Request volunteers to conduct workshops on specific topics or skills.',
                      icon: Icons.work,
                      color: AppColors.primaryOrange,
                    ),

                    const SizedBox(height: AppSizes.paddingXL),

                    // Benefits Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSizes.paddingL),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryGreen,
                            AppColors.primaryGreenDark,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Benefits of Requesting Volunteers',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSizes.paddingM),
                          _buildBenefitItem(
                            'Expert Knowledge',
                            'Access to skilled volunteers with relevant expertise',
                          ),
                          _buildBenefitItem(
                            'Flexible Scheduling',
                            'Work with volunteers to find suitable time slots',
                          ),
                          _buildBenefitItem(
                            'Cost Effective',
                            'Get quality support without additional costs',
                          ),
                          _buildBenefitItem(
                            'Community Building',
                            'Connect with like-minded individuals in your community',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepItem(String number, String text) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        boxShadow: [
          BoxShadow(
            color: AppColors.textSecondary.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textSecondary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVolunteerTypeCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        boxShadow: [
          BoxShadow(
            color: AppColors.textSecondary.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: AppColors.white, size: 16),
          const SizedBox(width: AppSizes.paddingS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
