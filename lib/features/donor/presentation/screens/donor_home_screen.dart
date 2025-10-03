import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../config/app_themes.dart';
import '../widgets/impact_stats_card.dart';
import '../../../authentication/presentation/screens/role_selection_screen.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../advertisements/presentation/screens/create_advertisement_screen.dart';
import '../../../donor/presentation/screens/donor_requests_screen.dart';
import '../../../donor/presentation/screens/donor_volunteer_screen.dart';
import '../../../smart_matching/presentation/screens/smart_matching_suggestions_screen.dart';
import '../../../../shared/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../smart_matching/presentation/widgets/smart_matching_button.dart';
import '../../../donations/presentation/bloc/donation_completion_bloc.dart';
import '../../../donations/presentation/bloc/donation_completion_event.dart';
import '../../../donations/presentation/bloc/donation_completion_state.dart';

class DonorHomeScreen extends StatefulWidget {
  const DonorHomeScreen({super.key});

  @override
  State<DonorHomeScreen> createState() => _DonorHomeScreenState();
}

class _DonorHomeScreenState extends State<DonorHomeScreen> {
  @override
  void initState() {
    super.initState();
    _startRealTimeUpdates();
  }

  @override
  void dispose() {
    // Stop real-time updates when screen is disposed
    context.read<DonationCompletionBloc>().add(StopRealTimeUpdates());
    super.dispose();
  }

  void _startRealTimeUpdates() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      // Start real-time updates for donor
      context.read<DonationCompletionBloc>().add(
        StartRealTimeUpdates(userId: authState.user.id, isDonor: true),
      );
    }
  }

  void _navigateToCreateAdvertisement() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              CreateAdvertisementScreen(currentUser: authState.user),
        ),
      );
    }
  }

  void _navigateToBrowseRequests() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const DonorRequestsScreen()),
    );
  }

  void _navigateToVolunteerScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const DonorVolunteerScreen()),
    );
  }

  void _navigateToSmartMatching() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SmartMatchingSuggestionsScreen(
            userId: authState.user.id,
            isRecipient: false,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DonationCompletionBloc, DonationCompletionState>(
      listener: (context, completionState) {
        // Handle real-time updates for donors
        if (completionState is UserDonationsUpdated) {
          // Show notification when donations are updated
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Your donations have been updated!'),
              backgroundColor: AppColors.primaryBlue,
              duration: const Duration(seconds: 3),
            ),
          );
        } else if (completionState is RequestStatusUpdated) {
          // Show notification when request status changes (for donations made)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Request status updated: ${completionState.newStatus}',
              ),
              backgroundColor: AppColors.primaryBlue,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                children: [
                  // Header Section
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(
                      ResponsiveUtils.getResponsivePadding(
                        context,
                        mobile: AppSizes.paddingM,
                        tablet: AppSizes.paddingL,
                        desktop: AppSizes.paddingXL,
                      ),
                    ),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: BlocBuilder<AuthBloc, AuthState>(
                                builder: (context, authState) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        authState is AuthAuthenticated
                                            ? AppLocalizations.of(
                                                context,
                                              )!.helloDonorWithName(
                                                authState.user.name,
                                              )
                                            : AppLocalizations.of(
                                                context,
                                              )!.helloDonor,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onPrimary,
                                          fontSize:
                                              ResponsiveUtils.getResponsiveFontSize(
                                                context,
                                                mobile: 20.0,
                                                tablet: 24.0,
                                                desktop: 28.0,
                                              ),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(
                                        height:
                                            ResponsiveUtils.getResponsivePadding(
                                              context,
                                              mobile: 2.0,
                                              tablet: 4.0,
                                              desktop: 6.0,
                                            ),
                                      ),
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.makeDifferenceToday,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onPrimary,
                                          fontSize:
                                              ResponsiveUtils.getResponsiveFontSize(
                                                context,
                                                mobile: 12.0,
                                                tablet: 14.0,
                                                desktop: 16.0,
                                              ),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            Row(
                              children: [
                                // Theme Toggle
                                const ThemeToggleButton(isCompact: true),
                                const SizedBox(width: AppSizes.paddingS),
                                // Back Button
                                Container(
                                  margin: const EdgeInsets.only(
                                    right: AppSizes.paddingS,
                                  ),
                                  child: IconButton(
                                    onPressed: () {
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const RoleSelectionScreen(),
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      Icons.arrow_back,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                      size: 24,
                                    ),
                                    style: IconButton.styleFrom(
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .onPrimary
                                          .withValues(alpha: 0.2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                // Menu Button
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.menu_book,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    size: 24,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(
                          height: ResponsiveUtils.getResponsivePadding(
                            context,
                            mobile: AppSizes.paddingM,
                            tablet: AppSizes.paddingL,
                            desktop: AppSizes.paddingXL,
                          ),
                        ),
                        // Search Bar
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingM,
                              tablet: AppSizes.paddingL,
                              desktop: AppSizes.paddingXL,
                            ),
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusM,
                            ),
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(
                                context,
                              )!.searchForNeeds,
                              border: InputBorder.none,
                              icon: Icon(
                                Icons.search,
                                color: AppColors.textSecondary,
                                size: ResponsiveUtils.getResponsiveWidth(
                                  context,
                                  mobile: 20.0,
                                  tablet: 22.0,
                                  desktop: 24.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Main Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(
                        ResponsiveUtils.getResponsivePadding(
                          context,
                          mobile: AppSizes.paddingM,
                          tablet: AppSizes.paddingL,
                          desktop: AppSizes.paddingXL,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Quick Actions Section
                          Text(
                            AppLocalizations.of(context)!.quickActions,
                            style: TextStyle(
                              fontSize: ResponsiveUtils.getResponsiveFontSize(
                                context,
                                mobile: 16.0,
                                tablet: 18.0,
                                desktop: 20.0,
                              ),
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          SizedBox(
                            height: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingM,
                              tablet: AppSizes.paddingL,
                              desktop: AppSizes.paddingXL,
                            ),
                          ),

                          // Modern Quick Actions - Vertical Stack
                          _buildModernQuickActions(context),

                          SizedBox(
                            height: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingXL,
                              tablet: AppSizes.paddingXXL,
                              desktop: AppSizes.paddingXXL,
                            ),
                          ),

                          // Recent Activity Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.recentActivity,
                                style: TextStyle(
                                  fontSize:
                                      ResponsiveUtils.getResponsiveFontSize(
                                        context,
                                        mobile: 16.0,
                                        tablet: 18.0,
                                        desktop: 20.0,
                                      ),
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  // Navigate to requests page
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.viewAll,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize:
                                        ResponsiveUtils.getResponsiveFontSize(
                                          context,
                                          mobile: 12.0,
                                          tablet: 14.0,
                                          desktop: 16.0,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingM,
                              tablet: AppSizes.paddingL,
                              desktop: AppSizes.paddingXL,
                            ),
                          ),

                          // Activity Cards
                          _buildActivityCard(
                            context,
                            icon: Icons.favorite,
                            title: 'Recent Donation',
                            subtitle: 'School supplies to Ananda College',
                            time: '2 hours ago',
                            color: AppColors.primaryBlue,
                          ),
                          SizedBox(
                            height: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingM,
                              tablet: AppSizes.paddingL,
                              desktop: AppSizes.paddingXL,
                            ),
                          ),
                          _buildActivityCard(
                            context,
                            icon: Icons.volunteer_activism,
                            title: 'Volunteer Application',
                            subtitle: 'Teaching assistance at Jaffna College',
                            time: '1 day ago',
                            color: AppColors.primaryGreen,
                          ),
                          SizedBox(
                            height: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingM,
                              tablet: AppSizes.paddingL,
                              desktop: AppSizes.paddingXL,
                            ),
                          ),
                          _buildActivityCard(
                            context,
                            icon: Icons.auto_awesome,
                            title: 'Smart Match Found',
                            subtitle: 'Perfect match for your donation',
                            time: '3 days ago',
                            color: AppColors.purple,
                          ),

                          SizedBox(
                            height: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingXL,
                              tablet: AppSizes.paddingXXL,
                              desktop: AppSizes.paddingXXL,
                            ),
                          ),

                          // Your Impact Section
                          const ImpactStatsCard(),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        floatingActionButton: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            if (authState is AuthAuthenticated) {
              return SmartMatchingFloatingActionButton(
                userId: authState.user.id,
                isRecipient: false,
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildActivityCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingS),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernQuickActions(BuildContext context) {
    return Column(
      children: [
        // Donate Now Card
        _buildModernActionCard(
          context,
          title: AppLocalizations.of(context)!.donateNow,
          icon: Icons.favorite,
          color: AppColors.primaryBlue,
          onTap: _navigateToBrowseRequests,
        ),
        SizedBox(
          height: ResponsiveUtils.getResponsivePadding(
            context,
            mobile: AppSizes.paddingM,
            tablet: AppSizes.paddingL,
            desktop: AppSizes.paddingXL,
          ),
        ),

        // Create Ad Card
        _buildModernActionCard(
          context,
          title: AppLocalizations.of(context)!.createAd,
          icon: Icons.campaign,
          color: AppColors.primaryOrange,
          onTap: _navigateToCreateAdvertisement,
        ),
        SizedBox(
          height: ResponsiveUtils.getResponsivePadding(
            context,
            mobile: AppSizes.paddingM,
            tablet: AppSizes.paddingL,
            desktop: AppSizes.paddingXL,
          ),
        ),

        // Volunteer Card
        _buildModernActionCard(
          context,
          title: AppLocalizations.of(context)!.volunteer,
          icon: Icons.volunteer_activism,
          color: AppColors.primaryGreen,
          onTap: _navigateToVolunteerScreen,
        ),
        SizedBox(
          height: ResponsiveUtils.getResponsivePadding(
            context,
            mobile: AppSizes.paddingM,
            tablet: AppSizes.paddingL,
            desktop: AppSizes.paddingXL,
          ),
        ),

        // Smart Matching Card
        _buildModernActionCard(
          context,
          title: AppLocalizations.of(context)!.smartMatchingSuggestions,
          icon: Icons.auto_awesome,
          color: AppColors.purple,
          onTap: _navigateToSmartMatching,
        ),
      ],
    );
  }

  Widget _buildModernActionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: ResponsiveUtils.getResponsiveHeight(
          context,
          mobile: 80.0,
          tablet: 90.0,
          desktop: 100.0,
        ),
        padding: EdgeInsets.all(
          ResponsiveUtils.getResponsivePadding(
            context,
            mobile: AppSizes.paddingM,
            tablet: AppSizes.paddingL,
            desktop: AppSizes.paddingXL,
          ),
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.getResponsiveWidth(
              context,
              mobile: AppSizes.radiusM,
              tablet: AppSizes.radiusL,
              desktop: AppSizes.radiusXL,
            ),
          ),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: ResponsiveUtils.getResponsiveWidth(
                context,
                mobile: 50.0,
                tablet: 60.0,
                desktop: 70.0,
              ),
              height: ResponsiveUtils.getResponsiveWidth(
                context,
                mobile: 50.0,
                tablet: 60.0,
                desktop: 70.0,
              ),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(
                  ResponsiveUtils.getResponsiveWidth(
                    context,
                    mobile: 12.0,
                    tablet: 16.0,
                    desktop: 20.0,
                  ),
                ),
              ),
              child: Icon(
                icon,
                color: AppColors.white,
                size: ResponsiveUtils.getResponsiveWidth(
                  context,
                  mobile: 24.0,
                  tablet: 28.0,
                  desktop: 32.0,
                ),
              ),
            ),
            SizedBox(
              width: ResponsiveUtils.getResponsivePadding(
                context,
                mobile: AppSizes.paddingM,
                tablet: AppSizes.paddingL,
                desktop: AppSizes.paddingXL,
              ),
            ),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: ResponsiveUtils.getResponsiveFontSize(
                    context,
                    mobile: 16.0,
                    tablet: 18.0,
                    desktop: 20.0,
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color.withValues(alpha: 0.7),
              size: ResponsiveUtils.getResponsiveWidth(
                context,
                mobile: 16.0,
                tablet: 18.0,
                desktop: 20.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
