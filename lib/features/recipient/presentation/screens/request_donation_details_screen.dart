import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../donations/presentation/bloc/donation_bloc.dart';
import '../../../donations/presentation/bloc/donation_event.dart';
import '../../../donations/presentation/bloc/donation_state.dart';

class RequestDonationDetailsScreen extends StatefulWidget {
  final RequestModel request;

  const RequestDonationDetailsScreen({super.key, required this.request});

  @override
  State<RequestDonationDetailsScreen> createState() =>
      _RequestDonationDetailsScreenState();
}

class _RequestDonationDetailsScreenState
    extends State<RequestDonationDetailsScreen> {
  @override
  void initState() {
    super.initState();
    _loadDonationsForRequest();
  }

  void _loadDonationsForRequest() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<DonationBloc>().add(
        LoadDonationsForRequestRequested(
          requestId: widget.request.id,
          recipientId: authState.user.id,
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
          'Donation Details',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Request Summary Card
            _buildRequestSummaryCard(),

            const SizedBox(height: AppSizes.paddingL),

            // Donations List
            BlocBuilder<DonationBloc, DonationState>(
              builder: (context, donationState) {
                if (donationState is DonationLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryGreen,
                    ),
                  );
                }

                if (donationState is DonationsLoaded) {
                  final requestDonations = donationState.donations
                      .where(
                        (donation) => donation.requestId == widget.request.id,
                      )
                      .toList();

                  if (requestDonations.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 64,
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          const SizedBox(height: AppSizes.paddingM),
                          const Text(
                            'No donations received yet for this request',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Donations Received (${requestDonations.length})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingM),
                      ...requestDonations.map(
                        (donation) => _buildDonationCard(donation),
                      ),
                    ],
                  );
                }

                return const Center(
                  child: Text(
                    'No donations found',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestSummaryCard() {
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
            children: [
              Expanded(
                child: Text(
                  widget.request.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingS,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  border: Border.all(color: AppColors.primaryGreen),
                ),
                child: Text(
                  'Approved',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingM),

          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  'Category',
                  widget.request.category.displayName,
                  Icons.category,
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  'Quantity',
                  '${widget.request.quantity} items',
                  Icons.inventory,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingM),

          _buildDetailItem(
            'Location',
            widget.request.location,
            Icons.location_on,
          ),

          const SizedBox(height: AppSizes.paddingM),

          _buildDetailItem(
            'Created',
            _formatDate(widget.request.createdAt),
            Icons.calendar_today,
          ),
        ],
      ),
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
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
          // Header with donor info and status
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
                    const SizedBox(height: 4),
                    Text(
                      'From: Anonymous Donor', // TODO: Get donor name
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildDonationStatusChip(donation.status),
            ],
          ),

          const SizedBox(height: AppSizes.paddingM),

          // Donation details
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  'Type',
                  donation.donationType.displayName,
                  Icons.category,
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  donation.donationType == DonationType.items
                      ? 'Quantity'
                      : 'Amount',
                  donation.donationType == DonationType.items
                      ? '${donation.quantity} items'
                      : 'Rs. ${donation.amount.toStringAsFixed(2)}',
                  donation.donationType == DonationType.items
                      ? Icons.inventory
                      : Icons.attach_money,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingM),

          // Delivery method
          _buildDetailItem(
            'Delivery',
            donation.deliveryMethod.displayName,
            Icons.local_shipping,
          ),

          const SizedBox(height: AppSizes.paddingM),

          // Date
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Donated on ${_formatDate(donation.createdAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          if (donation.notes != null && donation.notes!.isNotEmpty) ...[
            const SizedBox(height: AppSizes.paddingM),
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                color: AppColors.backgroundGrey,
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Donor Notes:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    donation.notes!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Action buttons based on status
          if (donation.status == DonationStatus.pending) ...[
            const SizedBox(height: AppSizes.paddingM),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _acceptDonation(donation.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingS),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _rejectDonation(donation.id),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.errorRed,
                      side: const BorderSide(color: AppColors.errorRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],

          if (donation.status == DonationStatus.confirmed) ...[
            const SizedBox(height: AppSizes.paddingM),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _markAsReceived(donation.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                ),
                child: const Text('Mark as Received'),
              ),
            ),
          ],

          if (donation.status == DonationStatus.delivered) ...[
            const SizedBox(height: AppSizes.paddingM),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _completeDonation(donation.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                ),
                child: const Text('Complete Donation'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDonationStatusChip(DonationStatus status) {
    Color color;
    String text;

    switch (status) {
      case DonationStatus.pending:
        color = AppColors.warningOrange;
        text = 'Pending';
        break;
      case DonationStatus.confirmed:
        color = AppColors.primaryBlue;
        text = 'Confirmed';
        break;
      case DonationStatus.inTransit:
        color = AppColors.purple;
        text = 'In Transit';
        break;
      case DonationStatus.delivered:
        color = AppColors.primaryGreen;
        text = 'Delivered';
        break;
      case DonationStatus.completed:
        color = AppColors.primaryGreen;
        text = 'Completed';
        break;
      case DonationStatus.cancelled:
        color = AppColors.errorRed;
        text = 'Cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _acceptDonation(String donationId) {
    context.read<DonationBloc>().add(
      UpdateDonationStatusRequested(
        donationId: donationId,
        status: DonationStatus.confirmed,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation accepted successfully!'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  void _rejectDonation(String donationId) {
    context.read<DonationBloc>().add(
      UpdateDonationStatusRequested(
        donationId: donationId,
        status: DonationStatus.cancelled,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation rejected'),
        backgroundColor: AppColors.errorRed,
      ),
    );
  }

  void _markAsReceived(String donationId) {
    context.read<DonationBloc>().add(
      UpdateDonationStatusRequested(
        donationId: donationId,
        status: DonationStatus.delivered,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation marked as received!'),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
  }

  void _completeDonation(String donationId) {
    context.read<DonationBloc>().add(
      UpdateDonationStatusRequested(
        donationId: donationId,
        status: DonationStatus.completed,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation completed successfully!'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
