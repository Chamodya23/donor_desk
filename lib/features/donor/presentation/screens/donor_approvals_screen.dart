import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../features/donations/presentation/bloc/donation_bloc.dart';
import '../../../../features/donations/presentation/bloc/donation_event.dart';
import '../../../../features/donations/presentation/bloc/donation_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/enums/donation_status.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';

class DonorApprovalsScreen extends StatefulWidget {
  const DonorApprovalsScreen({super.key});

  @override
  State<DonorApprovalsScreen> createState() => _DonorApprovalsScreenState();
}

class _DonorApprovalsScreenState extends State<DonorApprovalsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDonations();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadDonations() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<DonationBloc>().add(
        LoadDonationsAwaitingDonorAcceptanceRequested(
          donorId: authState.user.id,
        ),
      );
    }
  }

  void _acceptDonationApproval(String donationId) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<DonationBloc>().add(
        AcceptDonationApprovalRequested(
          donationId: donationId,
          donorId: authState.user.id,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(context)!.donationApprovals,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryBlue,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primaryBlue,
          tabs: [
            Tab(text: AppLocalizations.of(context)!.pendingAcceptance),
            Tab(text: AppLocalizations.of(context)!.completed),
            Tab(text: AppLocalizations.of(context)!.rejected),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingAcceptanceTab(),
          _buildCompletedTab(),
          _buildRejectedTab(),
        ],
      ),
    );
  }

  Widget _buildPendingAcceptanceTab() {
    return BlocBuilder<DonationBloc, DonationState>(
      builder: (context, state) {
        if (state is DonationLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryBlue),
          );
        }

        if (state is DonationFailure) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: AppColors.errorRed),
            ),
          );
        }

        if (state is DonationsLoaded) {
          final pendingDonations = state.donations
              .where((d) => d.status == DonationStatus.inTransit)
              .toList();

          if (pendingDonations.isEmpty) {
            return _buildEmptyState(
              icon: Icons.check_circle_outline,
              message: AppLocalizations.of(context)!.noPendingAcceptance,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            itemCount: pendingDonations.length,
            itemBuilder: (context, index) {
              final donation = pendingDonations[index];
              return _buildDonationAcceptanceCard(donation);
            },
          );
        }

        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        );
      },
    );
  }

  Widget _buildCompletedTab() {
    return BlocBuilder<DonationBloc, DonationState>(
      builder: (context, state) {
        if (state is DonationLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryBlue),
          );
        }

        if (state is DonationFailure) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: AppColors.errorRed),
            ),
          );
        }

        if (state is DonationsLoaded) {
          final completedDonations = state.donations
              .where((d) => d.status == DonationStatus.completed)
              .toList();

          if (completedDonations.isEmpty) {
            return _buildEmptyState(
              icon: Icons.inbox_outlined,
              message: AppLocalizations.of(context)!.noCompletedDonations,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            itemCount: completedDonations.length,
            itemBuilder: (context, index) {
              final donation = completedDonations[index];
              return _buildCompletedDonationCard(donation);
            },
          );
        }

        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        );
      },
    );
  }

  Widget _buildRejectedTab() {
    return BlocBuilder<DonationBloc, DonationState>(
      builder: (context, state) {
        if (state is DonationLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryBlue),
          );
        }

        if (state is DonationFailure) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: AppColors.errorRed),
            ),
          );
        }

        if (state is DonationsLoaded) {
          final rejectedDonations = state.donations
              .where((d) => d.status == DonationStatus.cancelled)
              .toList();

          if (rejectedDonations.isEmpty) {
            return _buildEmptyState(
              icon: Icons.cancel_outlined,
              message: 'No rejected donations',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            itemCount: rejectedDonations.length,
            itemBuilder: (context, index) {
              final donation = rejectedDonations[index];
              return _buildRejectedDonationCard(donation);
            },
          );
        }

        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        );
      },
    );
  }

  Widget _buildDonationAcceptanceCard(DonationModel donation) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donation.itemName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingS),
                      Text(
                        'Recipient: ${donation.recipientName}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingS),
                      Text(
                        'Quantity: ${donation.quantity}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (donation.donationType == DonationType.money)
                        Text(
                          'Amount: \$${donation.amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM,
                    vertical: AppSizes.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                  child: const Text(
                    'Approved by Recipient',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingM),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showAcceptDialog(donation.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.hopeGreen,
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Accept & Complete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedDonationCard(DonationModel donation) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donation.itemName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingS),
                      Text(
                        'Recipient: ${donation.recipientName}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingS),
                      Text(
                        'Quantity: ${donation.quantity}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (donation.completedAt != null)
                        Text(
                          'Completed: ${_formatDate(donation.completedAt!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM,
                    vertical: AppSizes.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.hopeGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                  child: const Text(
                    'Completed',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.hopeGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectedDonationCard(DonationModel donation) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donation.itemName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingS),
                      Text(
                        'Recipient: ${donation.recipientName}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingS),
                      Text(
                        'Quantity: ${donation.quantity}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM,
                    vertical: AppSizes.paddingS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                  child: const Text(
                    'Rejected',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.errorRed,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showAcceptDialog(String donationId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accept Donation Approval'),
        content: const Text(
          'Are you sure you want to accept this donation approval and mark it as completed? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _acceptDonationApproval(donationId);
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.hopeGreen,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Accept'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
