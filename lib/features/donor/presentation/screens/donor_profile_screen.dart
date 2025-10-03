import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../config/app_themes.dart';
import '../../../../shared/enums/user_type.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_event.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../authentication/presentation/screens/welcome_screen.dart';
import '../../../donations/presentation/bloc/donation_bloc.dart';
import '../../../donations/presentation/bloc/donation_event.dart';
import '../../../donations/presentation/bloc/donation_state.dart';
import '../../../volunteer/presentation/bloc/volunteer_bloc.dart';
import '../../../volunteer/presentation/bloc/volunteer_event.dart';
import '../../../volunteer/presentation/bloc/volunteer_state.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import '../../../../shared/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/presentation/screens/terms_and_conditions_screen.dart';
import 'edit_profile_screen.dart';
import 'my_donations_screen.dart';
import '../../../profile/presentation/screens/privacy_security_screen.dart';
import '../../../location_matching/presentation/screens/location_management_screen.dart';

class DonorProfileScreen extends StatefulWidget {
  const DonorProfileScreen({super.key});

  @override
  State<DonorProfileScreen> createState() => _DonorProfileScreenState();
}

class _DonorProfileScreenState extends State<DonorProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Load user's donation and volunteer statistics
    _loadUserStats();
  }

  void _loadUserStats() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<DonationBloc>().add(
        LoadDonationStatsRequested(
          userId: authState.user.id,
          userType: authState.user.userType == UserType.donor
              ? 'donor'
              : 'recipient',
        ),
      );
      context.read<VolunteerBloc>().add(
        LoadVolunteerStatsRequested(userId: authState.user.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const WelcomeScreen()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            if (authState is AuthLoading) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppThemes.getPrimaryGradient(
                      context,
                      isDonor: true,
                    ),
                  ),
                ),
                child: Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.onPrimary,
                    strokeWidth: 3,
                  ),
                ),
              );
            }

            if (authState is AuthAuthenticated) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppThemes.getPrimaryGradient(
                      context,
                      isDonor: true,
                    ),
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      // Modern Header Section
                      Container(
                        padding: const EdgeInsets.all(AppSizes.paddingL),
                        child: Column(
                          children: [
                            // Header with back button and title
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: IconButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    icon: Icon(
                                      Icons.arrow_back_rounded,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                      size: 24,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSizes.paddingL),
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(context)!.myProfile,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ),
                                // Language Toggle
                                const LanguageToggleButton(isCompact: true),
                                const SizedBox(width: AppSizes.paddingS),
                                // Theme Toggle
                                const ThemeToggleButton(isCompact: true),
                                const SizedBox(width: AppSizes.paddingS),
                                // Edit Profile Button
                                Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: IconButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              EditProfileScreen(
                                                user: authState.user,
                                              ),
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      Icons.edit_rounded,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.paddingL),
                            // User info card in header
                            Container(
                              padding: const EdgeInsets.all(AppSizes.paddingL),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.black.withValues(
                                      alpha: 0.1,
                                    ),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  // Profile Image
                                  Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.primaryBlue,
                                          AppColors.primaryBlueDark,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(35),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryBlue
                                              .withValues(alpha: 0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child:
                                        authState.user.profileImageUrl != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              35,
                                            ),
                                            child: Image.network(
                                              authState.user.profileImageUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return const Icon(
                                                      Icons.person_rounded,
                                                      size: 35,
                                                      color: AppColors.white,
                                                    );
                                                  },
                                            ),
                                          )
                                        : const Icon(
                                            Icons.person_rounded,
                                            size: 35,
                                            color: AppColors.white,
                                          ),
                                  ),
                                  const SizedBox(width: AppSizes.paddingL),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          authState.user.name,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                            letterSpacing: -0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                AppColors.primaryBlue,
                                                AppColors.primaryBlueDark,
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            AppLocalizations.of(context)!.donor,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.memberSince(
                                            _formatDate(
                                              authState.user.createdAt,
                                            ),
                                          ),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Main Content
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(30),
                              topRight: Radius.circular(30),
                            ),
                          ),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSizes.paddingL),
                            child: Column(
                              children: [
                                const SizedBox(height: AppSizes.paddingL),

                                // Contact Information Card
                                _buildModernCard(
                                  title: AppLocalizations.of(
                                    context,
                                  )!.contactInformation,
                                  icon: Icons.contact_mail_rounded,
                                  child: Column(
                                    children: [
                                      _buildModernContactItem(
                                        Icons.email_rounded,
                                        AppLocalizations.of(context)!.email,
                                        authState.user.email,
                                        AppColors.primaryBlue,
                                      ),
                                      if (authState.user.phoneNumber !=
                                          null) ...[
                                        const SizedBox(
                                          height: AppSizes.paddingM,
                                        ),
                                        _buildModernContactItem(
                                          Icons.phone_rounded,
                                          AppLocalizations.of(context)!.phone,
                                          authState.user.phoneNumber!,
                                          AppColors.primaryGreen,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(height: AppSizes.paddingL),

                                // Your Impact Card
                                BlocBuilder<DonationBloc, DonationState>(
                                  builder: (context, donationState) {
                                    return BlocBuilder<
                                      VolunteerBloc,
                                      VolunteerState
                                    >(
                                      builder: (context, volunteerState) {
                                        int totalDonations = 0;
                                        int totalSchools = 0;
                                        int volunteerHours = 0;

                                        if (donationState
                                            is DonationStatsLoaded) {
                                          totalDonations =
                                              donationState
                                                  .stats['totalDonations'] ??
                                              0;
                                          totalSchools =
                                              donationState
                                                  .stats['uniqueRecipients'] ??
                                              0;
                                        }

                                        if (volunteerState
                                            is VolunteerStatsLoaded) {
                                          volunteerHours =
                                              volunteerState
                                                  .stats['activeApplications'] ??
                                              0;
                                        }

                                        return _buildModernCard(
                                          title: AppLocalizations.of(
                                            context,
                                          )!.yourImpact,
                                          icon: Icons.trending_up_rounded,
                                          child: Column(
                                            children: [
                                              const SizedBox(
                                                height: AppSizes.paddingM,
                                              ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child:
                                                        _buildModernImpactItem(
                                                          totalDonations
                                                              .toString(),
                                                          AppLocalizations.of(
                                                            context,
                                                          )!.totalDonations,
                                                          Icons
                                                              .favorite_rounded,
                                                          AppColors.primaryBlue,
                                                        ),
                                                  ),
                                                  const SizedBox(
                                                    width: AppSizes.paddingM,
                                                  ),
                                                  Expanded(
                                                    child:
                                                        _buildModernImpactItem(
                                                          totalSchools
                                                              .toString(),
                                                          AppLocalizations.of(
                                                            context,
                                                          )!.schoolsHelped,
                                                          Icons.school_rounded,
                                                          AppColors
                                                              .primaryGreen,
                                                        ),
                                                  ),
                                                  const SizedBox(
                                                    width: AppSizes.paddingM,
                                                  ),
                                                  Expanded(
                                                    child: _buildModernImpactItem(
                                                      volunteerHours.toString(),
                                                      AppLocalizations.of(
                                                        context,
                                                      )!.volunteerHours,
                                                      Icons
                                                          .volunteer_activism_rounded,
                                                      AppColors.purple,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),

                                const SizedBox(height: AppSizes.paddingL),

                                // Account Settings Card
                                _buildModernCard(
                                  title: AppLocalizations.of(
                                    context,
                                  )!.accountSettings,
                                  icon: Icons.settings_rounded,
                                  child: Column(
                                    children: [
                                      _buildModernSettingItem(
                                        AppLocalizations.of(
                                          context,
                                        )!.editProfile,
                                        Icons.edit_rounded,
                                        AppLocalizations.of(
                                          context,
                                        )!.updatePersonalInformation,
                                        AppColors.primaryBlue,
                                        () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  EditProfileScreen(
                                                    user: authState.user,
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                      _buildModernSettingItem(
                                        AppLocalizations.of(
                                          context,
                                        )!.myDonations,
                                        Icons.favorite_rounded,
                                        AppLocalizations.of(
                                          context,
                                        )!.viewDonationHistory,
                                        AppColors.primaryGreen,
                                        () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const MyDonationsScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                      _buildModernSettingItem(
                                        AppLocalizations.of(
                                          context,
                                        )!.volunteerApplications,
                                        Icons.volunteer_activism_rounded,
                                        AppLocalizations.of(
                                          context,
                                        )!.manageVolunteerActivities,
                                        AppColors.purple,
                                        () {
                                          // Navigate to volunteer applications
                                        },
                                      ),
                                      _buildModernSettingItem(
                                        AppLocalizations.of(
                                          context,
                                        )!.notifications,
                                        Icons.notifications_rounded,
                                        AppLocalizations.of(
                                          context,
                                        )!.configureNotificationPreferences,
                                        AppColors.primaryOrange,
                                        () {
                                          // Navigate to notification settings
                                        },
                                      ),
                                      _buildModernSettingItem(
                                        'Manage Locations',
                                        Icons.location_on_rounded,
                                        'Add and manage your locations for better matching',
                                        AppColors.primaryBlue,
                                        () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  LocationManagementScreen(
                                                    userId: authState.user.id,
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                      _buildModernSettingItem(
                                        AppLocalizations.of(
                                          context,
                                        )!.privacyAndSecurity,
                                        Icons.privacy_tip_rounded,
                                        AppLocalizations.of(
                                          context,
                                        )!.managePrivacySettings,
                                        AppColors.errorRed,
                                        () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const PrivacySecurityScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                      _buildModernSettingItem(
                                        AppLocalizations.of(
                                          context,
                                        )!.termsAndConditions,
                                        Icons.description_outlined,
                                        AppLocalizations.of(
                                          context,
                                        )!.termsAndConditionsDescription,
                                        AppColors.primaryBlue,
                                        () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const TermsAndConditionsScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: AppSizes.paddingXL),

                                // Logout Button
                                Container(
                                  width: double.infinity,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.errorRed,
                                        AppColors.errorRed,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.errorRed.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      _showLogoutDialog();
                                    },
                                    icon: const Icon(
                                      Icons.logout_rounded,
                                      color: AppColors.white,
                                      size: 20,
                                    ),
                                    label: Text(
                                      AppLocalizations.of(context)!.logout,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: AppSizes.paddingXL),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Fallback for unauthenticated state
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.gradientBlueTop,
                    AppColors.gradientBlueBottom,
                  ],
                ),
              ),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.pleaseLogInToViewProfile,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildModernCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: AppColors.borderGrey.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryBlue, AppColors.primaryBlueDark],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingL),
          child,
        ],
      ),
    );
  }

  Widget _buildModernContactItem(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernImpactItem(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildModernSettingItem(
    String title,
    IconData icon,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingS),
      decoration: BoxDecoration(
        color: AppColors.unselectedGrey.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderGrey.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 20, color: color),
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
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.textSecondary.withValues(alpha: 0.6),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.errorRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.errorRed,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Text(
                AppLocalizations.of(context)!.logout,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          content: Text(
            AppLocalizations.of(context)!.logoutConfirmation,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.errorRed, AppColors.errorRed],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.read<AuthBloc>().add(const AuthLogoutRequested());
                },
                child: Text(
                  AppLocalizations.of(context)!.logout,
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
