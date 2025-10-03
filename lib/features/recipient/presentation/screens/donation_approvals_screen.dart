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

class DonationApprovalsScreen extends StatefulWidget {
  const DonationApprovalsScreen({super.key});

  @override
  State<DonationApprovalsScreen> createState() =>
      _DonationApprovalsScreenState();
}

class _DonationApprovalsScreenState extends State<DonationApprovalsScreen>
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
        LoadDonationsAwaitingRecipientApprovalRequested(
          recipientId: authState.user.id,
        ),
      );
    }
  }

  void _approveDonation(String donationId) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<DonationBloc>().add(
        ApproveDonationRequested(
          donationId: donationId,
          recipientId: authState.user.id,
        ),
      );
    }
  }

  void _rejectDonation(String donationId, String reason) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<DonationBloc>().add(
        RejectDonationRequested(
          donationId: donationId,
          recipientId: authState.user.id,
          reason: reason,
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
            Tab(text: AppLocalizations.of(context)!.pendingApproval),
            Tab(text: AppLocalizations.of(context)!.completed),
            Tab(text: AppLocalizations.of(context)!.rejected),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingApprovalsTab(),
          _buildCompletedTab(),
          _buildRejectedTab(),
        ],
      ),
    );
  }

  Widget _buildPendingApprovalsTab() {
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
              .where((d) => d.status == DonationStatus.confirmed)
              .toList();

          if (pendingDonations.isEmpty) {
            return _buildEmptyState(
              icon: Icons.check_circle_outline,
              message: AppLocalizations.of(context)!.noPendingApprovals,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            itemCount: pendingDonations.length,
            itemBuilder: (context, index) {
              final donation = pendingDonations[index];
              return _buildDonationApprovalCard(donation);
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

  Widget _buildDonationApprovalCard(DonationModel donation) {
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
                    color: AppColors.warningYellow.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                  child: Text(
                    'Pending Approval',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.warningYellow,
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
                    onPressed: () => _showRejectDialog(donation.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.errorRed,
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingM),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _approveDonation(donation.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.hopeGreen,
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Approve'),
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

  void _showRejectDialog(String donationId) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Donation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please provide a reason for rejecting this donation:'),
            const SizedBox(height: AppSizes.paddingM),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                hintText: 'Reason for rejection...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isNotEmpty) {
                _rejectDonation(donationId, reasonController.text.trim());
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
