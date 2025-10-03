import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../shared/utils/responsive_utils.dart';
import '../../../../config/app_themes.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../requests/presentation/bloc/request_bloc.dart';
import '../../../requests/presentation/bloc/request_event.dart';
import '../../../requests/presentation/bloc/request_state.dart';
import '../../../donations/presentation/bloc/donation_bloc.dart';
import '../../../donations/presentation/bloc/donation_event.dart';
import '../../../donations/presentation/bloc/donation_state.dart';
import '../../../donations/presentation/bloc/donation_completion_bloc.dart';
import '../../../donations/presentation/bloc/donation_completion_event.dart';
import '../../../donations/presentation/bloc/donation_completion_state.dart';
import '../../../authentication/presentation/screens/role_selection_screen.dart';
import 'create_request_screen.dart';
import 'my_requests_screen.dart';
import 'recipient_volunteer_screen.dart';
import '../../../advertisements/presentation/widgets/advertisement_slider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/language_toggle_button.dart';
import '../../../../shared/widgets/theme_toggle_button.dart';
import '../../../smart_matching/presentation/widgets/smart_matching_button.dart';

class RecipientHomeScreen extends StatefulWidget {
  const RecipientHomeScreen({super.key});

  @override
  State<RecipientHomeScreen> createState() => _RecipientHomeScreenState();
}

class _RecipientHomeScreenState extends State<RecipientHomeScreen> {
  // Impact statistics
  int _totalRequests = 0;
  int _itemsReceived = 0;
  int _totalDonations = 0;
  int _completedDonations = 0;
  bool _isLoadingImpact = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadImpactStats();
  }

  @override
  void dispose() {
    // Stop real-time updates when screen is disposed
    context.read<DonationCompletionBloc>().add(StopRealTimeUpdates());
    super.dispose();
  }

  void _loadData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      // Load initial data
      context.read<RequestBloc>().add(
        LoadRecipientRequestsRequested(userId: authState.user.id),
      );
      context.read<DonationBloc>().add(
        LoadRecipientDonationsRequested(recipientId: authState.user.id),
      );

      // Start real-time updates for recipient
      context.read<DonationCompletionBloc>().add(
        StartRealTimeUpdates(userId: authState.user.id, isDonor: false),
      );
    }
  }

  Future<void> _loadImpactStats() async {
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        final userId = authState.user.id;

        // Load user's requests and donations
        context.read<RequestBloc>().add(
          LoadRecipientRequestsRequested(userId: userId),
        );
        context.read<DonationBloc>().add(
          LoadRecipientDonationsRequested(recipientId: userId),
        );

        // Wait for data to load
        await Future.delayed(const Duration(milliseconds: 500));

        // Calculate statistics from current state
        final requestState = context.read<RequestBloc>().state;
        final donationState = context.read<DonationBloc>().state;

        if (requestState is RequestsLoaded) {
          final userRequests = requestState.requests
              .where((request) => request.userId == userId)
              .toList();

          // Calculate total requests
          _totalRequests = userRequests.length;

          // Calculate items received from completed requests
          _itemsReceived = userRequests
              .where((request) => request.status == RequestStatus.completed)
              .fold(0, (sum, request) => sum + request.quantity);
        }

        if (donationState is DonationsLoaded) {
          final userDonations = donationState.donations
              .where((donation) => donation.recipientId == userId)
              .toList();

          // Calculate total donations
          _totalDonations = userDonations.length;

          // Calculate completed donations
          _completedDonations = userDonations
              .where((donation) => donation.status == DonationStatus.completed)
              .length;
        }

        setState(() {
          _isLoadingImpact = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingImpact = false;
      });
    }
  }

  void _updateImpactStats(List<RequestModel> requests) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final userId = authState.user.id;
      final userRequests = requests
          .where((request) => request.userId == userId)
          .toList();

      // Calculate total requests
      _totalRequests = userRequests.length;

      // Calculate items received from completed requests
      _itemsReceived = userRequests
          .where((request) => request.status == RequestStatus.completed)
          .fold(0, (sum, request) => sum + request.quantity);

      setState(() {
        _isLoadingImpact = false;
      });
    }
  }

  void _updateDonationStats(List<DonationModel> donations) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final userId = authState.user.id;
      final userDonations = donations
          .where((donation) => donation.recipientId == userId)
          .toList();

      // Calculate total donations
      _totalDonations = userDonations.length;

      // Calculate completed donations
      _completedDonations = userDonations
          .where((donation) => donation.status == DonationStatus.completed)
          .length;

      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RequestBloc, RequestState>(
      listener: (context, requestState) {
        if (requestState is RequestsLoaded) {
          _updateImpactStats(requestState.requests);
        }
      },
      child: BlocListener<DonationBloc, DonationState>(
        listener: (context, donationState) {
          if (donationState is DonationsLoaded) {
            _updateDonationStats(donationState.donations);
          }
        },
        child: BlocListener<DonationCompletionBloc, DonationCompletionState>(
          listener: (context, completionState) {
            // Handle real-time updates
            if (completionState is RequestStatusUpdated) {
              // Show notification when request status changes
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Request status updated: ${completionState.newStatus}',
                  ),
                  backgroundColor: AppColors.primaryGreen,
                  duration: const Duration(seconds: 3),
                ),
              );

              // Refresh request data
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context.read<RequestBloc>().add(
                  LoadRecipientRequestsRequested(userId: authState.user.id),
                );
              }
            } else if (completionState is CompletedDonationsUpdated) {
              // Show notification when new completed donations arrive
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('New completed donation received!'),
                  backgroundColor: AppColors.primaryGreen,
                  duration: const Duration(seconds: 3),
                ),
              );

              // Refresh donation data to update impact statistics
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context.read<DonationBloc>().add(
                  LoadRecipientDonationsRequested(
                    recipientId: authState.user.id,
                  ),
                );
              }
            }
          },
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              if (authState is! AuthAuthenticated) {
                return Center(
                  child: Text(
                    AppLocalizations.of(context)!.pleaseLogInToViewDashboard,
                  ),
                );
              }

              return Scaffold(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                appBar: AppBar(
                  backgroundColor: AppThemes.getPrimaryColorForUser(
                    context,
                    isDonor: false,
                  ),
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  elevation: 0,
                  centerTitle: true,
                  title: Text(
                    'DonorDesk',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  actions: const [
                    ThemeToggleButton(isCompact: true),
                    LanguageToggleButton(isCompact: true),
                  ],
                ),
                body: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Theme.of(context).scaffoldBackgroundColor,
                        Theme.of(
                          context,
                        ).scaffoldBackgroundColor.withValues(alpha: 0.95),
                      ],
                    ),
                  ),
                  child: SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          padding: EdgeInsets.only(
                            left: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingM,
                              tablet: AppSizes.paddingL,
                              desktop: AppSizes.paddingXL,
                            ),
                            right: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingM,
                              tablet: AppSizes.paddingL,
                              desktop: AppSizes.paddingXL,
                            ),
                            top: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingM,
                              tablet: AppSizes.paddingL,
                              desktop: AppSizes.paddingXL,
                            ),
                            bottom: ResponsiveUtils.getResponsivePadding(
                              context,
                              mobile: AppSizes.paddingL + 80, // Account for FAB
                              tablet: AppSizes.paddingXL + 80,
                              desktop: AppSizes.paddingXXL + 80,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Section
                              _buildHeader(authState.user.name),
                              SizedBox(
                                height: ResponsiveUtils.getResponsivePadding(
                                  context,
                                  mobile: AppSizes.paddingM,
                                  tablet: AppSizes.paddingL,
                                  desktop: AppSizes.paddingXL,
                                ),
                              ),

                              // Advertisement Slider
                              const AdvertisementSlider(),
                              SizedBox(
                                height: ResponsiveUtils.getResponsivePadding(
                                  context,
                                  mobile: AppSizes.paddingM,
                                  tablet: AppSizes.paddingL,
                                  desktop: AppSizes.paddingXL,
                                ),
                              ),
                              SizedBox(height: 10),

                              // Action Buttons
                              _buildActionButtons(),
                              SizedBox(
                                height: ResponsiveUtils.getResponsivePadding(
                                  context,
                                  mobile: AppSizes.paddingM,
                                  tablet: AppSizes.paddingL,
                                  desktop: AppSizes.paddingXL,
                                ),
                              ),

                              // Volunteer Section
                              _buildVolunteerSection(),
                              SizedBox(
                                height: ResponsiveUtils.getResponsivePadding(
                                  context,
                                  mobile: AppSizes.paddingM,
                                  tablet: AppSizes.paddingL,
                                  desktop: AppSizes.paddingXL,
                                ),
                              ),

                              // Donation Offers Section
                              _buildDonationOffersSection(),
                              SizedBox(
                                height: ResponsiveUtils.getResponsivePadding(
                                  context,
                                  mobile: AppSizes.paddingM,
                                  tablet: AppSizes.paddingL,
                                  desktop: AppSizes.paddingXL,
                                ),
                              ),

                              // Request Status Section
                              _buildRequestStatusSection(),
                              SizedBox(
                                height: ResponsiveUtils.getResponsivePadding(
                                  context,
                                  mobile: AppSizes.paddingM,
                                  tablet: AppSizes.paddingL,
                                  desktop: AppSizes.paddingXL,
                                ),
                              ),

                              // Notifications Section
                              _buildNotificationsSection(),
                              SizedBox(
                                height: ResponsiveUtils.getResponsivePadding(
                                  context,
                                  mobile: AppSizes.paddingM,
                                  tablet: AppSizes.paddingL,
                                  desktop: AppSizes.paddingXL,
                                ),
                              ),

                              // Impact Section
                              _buildImpactSection(),
                              SizedBox(
                                height: ResponsiveUtils.getResponsivePadding(
                                  context,
                                  mobile: AppSizes.paddingXL,
                                  tablet: AppSizes.paddingXXL,
                                  desktop: AppSizes.paddingXXL,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                floatingActionButton: Padding(
                  padding: EdgeInsets.only(
                    bottom: ResponsiveUtils.getResponsivePadding(
                      context,
                      mobile: AppSizes.paddingM,
                      tablet: AppSizes.paddingL,
                      desktop: AppSizes.paddingXL,
                    ),
                  ),
                  child: SmartMatchingFloatingActionButton(
                    userId: authState.user.id,
                    isRecipient: true,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String userName) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive padding
        final padding = ResponsiveUtils.getResponsivePadding(
          context,
          mobile: AppSizes.paddingM,
          tablet: AppSizes.paddingL,
          desktop: AppSizes.paddingXL,
        );

        // Responsive avatar size
        final avatarSize = ResponsiveUtils.getResponsiveWidth(
          context,
          mobile: 60.0,
          tablet: 70.0,
          desktop: 80.0,
        );

        return Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryGreen.withValues(alpha: 0.1),
                AppColors.primaryGreenDark.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
            border: Border.all(
              color: AppColors.primaryGreen.withValues(alpha: 0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGreen.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppThemes.getPrimaryGradient(
                      context,
                      isDonor: false,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                    style: TextStyle(
                      fontSize: ResponsiveUtils.getResponsiveFontSize(
                        context,
                        mobile: 24.0,
                        tablet: 28.0,
                        desktop: 32.0,
                      ),
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getResponsiveFontSize(
                          context,
                          mobile: 14.0,
                          tablet: 16.0,
                          desktop: 18.0,
                        ),
                        color: AppColors.textSecondary.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(
                      height: ResponsiveUtils.getResponsivePadding(
                        context,
                        mobile: 2.0,
                        tablet: 4.0,
                        desktop: 6.0,
                      ),
                    ),
                    Text(
                      userName,
                      style: TextStyle(
                        fontSize: ResponsiveUtils.getResponsiveFontSize(
                          context,
                          mobile: 24.0,
                          tablet: 28.0,
                          desktop: 32.0,
                        ),
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingM,
                        vertical: AppSizes.paddingS,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                        border: Border.all(
                          color: AppColors.primaryGreen.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.school_rounded,
                            size: 16,
                            color: AppColors.primaryGreen,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Educational Institution',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primaryGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(
                    color: AppColors.primaryGreen.withValues(alpha: 0.2),
                  ),
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const RoleSelectionScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.primaryGreen,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive padding
        final padding = ResponsiveUtils.getResponsivePadding(
          context,
          mobile: AppSizes.paddingM,
          tablet: AppSizes.paddingL,
          desktop: AppSizes.paddingXL,
        );

        return Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: ResponsiveUtils.getResponsiveFontSize(
                    context,
                    mobile: 16.0,
                    tablet: 18.0,
                    desktop: 20.0,
                  ),
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(
                height: ResponsiveUtils.getResponsivePadding(
                  context,
                  mobile: AppSizes.paddingS,
                  tablet: AppSizes.paddingM,
                  desktop: AppSizes.paddingL,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildModernActionButton(
                      icon: Icons.add_circle_rounded,
                      title: AppLocalizations.of(context)!.newRequest,
                      subtitle: 'Create new request',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const CreateRequestScreen(),
                          ),
                        );
                      },
                      isPrimary: true,
                    ),
                  ),
                  SizedBox(
                    width: ResponsiveUtils.getResponsivePadding(
                      context,
                      mobile: AppSizes.paddingS,
                      tablet: AppSizes.paddingM,
                      desktop: AppSizes.paddingL,
                    ),
                  ),
                  Expanded(
                    child: _buildModernActionButton(
                      icon: Icons.list_alt_rounded,
                      title: AppLocalizations.of(context)!.myRequests,
                      subtitle: 'View all requests',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const MyRequestsScreen(),
                          ),
                        );
                      },
                      isPrimary: false,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusM),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppThemes.getPrimaryGradient(context, isDonor: false),
                )
              : null,
          color: isPrimary ? null : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: isPrimary
              ? null
              : Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                ),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: AppColors.primaryGreen.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Theme.of(
                      context,
                    ).shadowColor.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isPrimary ? AppColors.white : AppColors.primaryGreen,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isPrimary
                    ? AppColors.white
                    : Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isPrimary
                    ? AppColors.white.withValues(alpha: 0.8)
                    : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationOffersSection() {
    return BlocBuilder<DonationBloc, DonationState>(
      builder: (context, donationState) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.paddingL),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Donation Offers',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to all donation offers
                    },
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingM),
              if (donationState is DonationsLoaded) ...[
                ...donationState.donations
                    .take(3)
                    .map((offer) => _buildDonationOfferCard(offer)),
              ] else if (donationState is DonationLoading) ...[
                const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
                  ),
                ),
              ] else ...[
                const Center(
                  child: Text(
                    'No donation offers yet',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDonationOfferCard(DonationModel donation) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(
                  context,
                )!.anonymousDonor, // TODO: Get donor name from user details
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                '${AppLocalizations.of(context)!.quantity}: ${donation.quantity}',
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            donation.itemName,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Accept donation offer
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                    ),
                    elevation: 0,
                  ),
                  child: Text(AppLocalizations.of(context)!.accept),
                ),
              ),
              const SizedBox(width: AppSizes.paddingS),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // Decline donation offer
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.errorRed,
                    side: const BorderSide(color: AppColors.errorRed),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                    ),
                  ),
                  child: Text(AppLocalizations.of(context)!.decline),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequestStatusSection() {
    return BlocConsumer<RequestBloc, RequestState>(
      listener: (context, requestState) {
        // Handle real-time updates from DonationCompletionBloc
        if (requestState is RequestsLoaded) {
          // Refresh data when requests are updated
          final authState = context.read<AuthBloc>().state;
          if (authState is AuthAuthenticated) {
            context.read<RequestBloc>().add(
              LoadRecipientRequestsRequested(userId: authState.user.id),
            );
          }
        }
      },
      builder: (context, requestState) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.paddingL),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Request Status',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  // Real-time indicator
                  BlocBuilder<DonationCompletionBloc, DonationCompletionState>(
                    builder: (context, completionState) {
                      if (completionState is RealTimeUpdatesStarted) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryGreen,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Live',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingM),
              if (requestState is RequestsLoaded) ...[
                ...requestState.requests
                    .take(2)
                    .map((request) => _buildRequestStatusCard(request)),
              ] else if (requestState is RequestLoading) ...[
                const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
                  ),
                ),
              ] else ...[
                const Center(
                  child: Text(
                    'No requests yet',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestStatusCard(dynamic request) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            request.title ?? 'Unknown Request',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingS,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: request.status == RequestStatus.approved
                      ? AppColors.primaryGreen
                      : AppColors.warningOrange,
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  _getStatusDisplayName(request.status),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (request.status == RequestStatus.approved) ...[
            const SizedBox(height: 8),
            Text(
              '${request.donorCount ?? 0} donors contributing',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: (request.receivedQuantity ?? 0) / (request.quantity ?? 1),
              backgroundColor: AppColors.backgroundGrey,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${((request.receivedQuantity ?? 0) / (request.quantity ?? 1) * 100).round()}% fulfilled',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            const Text(
              'Your request is awaiting verification. We\'ll notify you when it\'s approved.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotificationsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingS),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: const Icon(
                  Icons.notifications_rounded,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Text(
                'Recent Notifications',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  '2 New',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingL),
          _buildModernNotificationItem(
            'Your request has been approved',
            'Primary School Textbooks request is now visible to donors',
            '2 hours ago',
            Icons.check_circle_rounded,
            AppColors.primaryGreen,
          ),
          const SizedBox(height: AppSizes.paddingM),
          _buildModernNotificationItem(
            'New donor contribution',
            'A donor has pledged 15 textbooks to your request',
            '1 day ago',
            Icons.favorite_rounded,
            AppColors.primaryBlue,
          ),
        ],
      ),
    );
  }

  Widget _buildModernNotificationItem(
    String title,
    String description,
    String time,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingS),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
            ),
            child: Icon(icon, color: iconColor, size: 20),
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
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImpactSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive padding
        final padding = ResponsiveUtils.getResponsivePadding(
          context,
          mobile: AppSizes.paddingM,
          tablet: AppSizes.paddingL,
          desktop: AppSizes.paddingXL,
        );

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryGreen, AppColors.primaryGreenDark],
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGreen.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSizes.paddingS),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                    ),
                    child: const Icon(
                      Icons.trending_up_rounded,
                      color: AppColors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingM),
                  const Text(
                    'Your Impact',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingL),
              if (_isLoadingImpact)
                const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: _buildModernImpactItem(
                        _totalDonations.toString(),
                        'Total Donations',
                        Icons.favorite_rounded,
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingM),
                    Expanded(
                      child: _buildModernImpactItem(
                        _completedDonations.toString(),
                        'Completed',
                        Icons.check_circle_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.paddingM),
                Row(
                  children: [
                    Expanded(
                      child: _buildModernImpactItem(
                        _totalRequests.toString(),
                        'Total Requests',
                        Icons.request_page_rounded,
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingM),
                    Expanded(
                      child: _buildModernImpactItem(
                        _itemsReceived.toString(),
                        'Items Received',
                        Icons.inventory_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernImpactItem(String value, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.white, size: 28),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getStatusDisplayName(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return 'PENDING';
      case RequestStatus.approved:
        return 'APPROVED';
      case RequestStatus.rejected:
        return 'REJECTED';
      case RequestStatus.completed:
        return 'COMPLETED';
      case RequestStatus.cancelled:
        return 'CANCELLED';
    }
  }

  Widget _buildVolunteerSection() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingS),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Text(
                AppLocalizations.of(context)!.volunteerServices,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  'Available',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingL),
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
              border: Border.all(
                color: AppColors.primaryBlue.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_rounded,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
                const SizedBox(width: AppSizes.paddingM),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.requestVolunteersForTeaching,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.paddingL),
          Row(
            children: [
              Expanded(
                child: _buildModernVolunteerCard(
                  title: AppLocalizations.of(context)!.createRequest,
                  description: AppLocalizations.of(context)!.requestVolunteers,
                  icon: Icons.add_circle_rounded,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const RecipientVolunteerScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Expanded(
                child: _buildModernVolunteerCard(
                  title: AppLocalizations.of(context)!.myRequests,
                  description: AppLocalizations.of(context)!.manageRequests,
                  icon: Icons.manage_accounts_rounded,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const RecipientVolunteerScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernVolunteerCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusM),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(
            color: AppColors.primaryBlue.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Icon(icon, size: 28, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
