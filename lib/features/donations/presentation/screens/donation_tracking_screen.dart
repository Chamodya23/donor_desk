import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';
import '../../../donor/presentation/screens/donor_dashboard.dart';
import '../bloc/simplified_donation_bloc.dart';
import '../bloc/simplified_donation_event.dart';
import '../bloc/simplified_donation_state.dart';

class DonationTrackingScreen extends StatefulWidget {
  final DonationModel donation;

  const DonationTrackingScreen({super.key, required this.donation});

  @override
  State<DonationTrackingScreen> createState() => _DonationTrackingScreenState();
}

class _DonationTrackingScreenState extends State<DonationTrackingScreen> {
  final TextEditingController _trackingController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _trackingController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SimplifiedDonationBloc, SimplifiedDonationState>(
      listener: (context, state) {
        if (state is SimplifiedDonationDeliveryStarted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Delivery started successfully!'),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
          Navigator.of(context).pop();
        } else if (state is SimplifiedDonationDelivered) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Marked as delivered successfully!'),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
          Navigator.of(context).pop();
        } else if (state is SimplifiedDonationCompleted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Donation process completed!'),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
          // Navigate to donor dashboard
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const DonorDashboard()),
            (route) => false,
          );
        } else if (state is SimplifiedDonationFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Track Donation',
            style: TextStyle(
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
              // Donation Info Card
              _buildDonationInfoCard(),

              const SizedBox(height: AppSizes.paddingXL),

              // Status Progress
              _buildStatusProgress(),

              const SizedBox(height: AppSizes.paddingXL),

              // Action Buttons based on status
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDonationInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryGreen.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                color: AppColors.primaryGreen,
                size: 24,
              ),
              const SizedBox(width: AppSizes.paddingS),
              const Text(
                'Donation Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingM),
          _buildInfoRow('Item', widget.donation.itemName),
          _buildInfoRow('Quantity', '${widget.donation.quantity}'),
          _buildInfoRow('Recipient', widget.donation.recipientName),
          _buildInfoRow(
            'Delivery Method',
            widget.donation.deliveryMethod.displayName,
          ),
          _buildInfoRow('Status', widget.donation.status.displayName),
          if (widget.donation.trackingNumber != null)
            _buildInfoRow('Tracking Number', widget.donation.trackingNumber!),
          _buildInfoRow('Created', _formatDate(widget.donation.createdAt)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusProgress() {
    final statuses = [
      DonationStatus.confirmed,
      DonationStatus.inTransit,
      DonationStatus.delivered,
      DonationStatus.completed,
    ];

    final currentIndex = statuses.indexOf(widget.donation.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Progress',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        ...statuses.asMap().entries.map((entry) {
          final index = entry.key;
          final status = entry.value;
          final isCompleted = index <= currentIndex;
          final isCurrent = index == currentIndex;

          return Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? AppColors.primaryGreen
                      : AppColors.borderGrey,
                ),
                child: isCompleted
                    ? const Icon(Icons.check, color: AppColors.white, size: 16)
                    : null,
              ),
              const SizedBox(width: AppSizes.paddingM),
              Expanded(
                child: Text(
                  status.displayName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                    color: isCompleted
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildActionButtons() {
    switch (widget.donation.status) {
      case DonationStatus.confirmed:
        return _buildStartDeliveryButton();
      case DonationStatus.inTransit:
        return _buildMarkDeliveredButton();
      case DonationStatus.delivered:
        return _buildCompleteButton();
      case DonationStatus.completed:
        return _buildCompletedMessage();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStartDeliveryButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Start Delivery',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSizes.paddingS),
        TextField(
          controller: _trackingController,
          decoration: InputDecoration(
            labelText: 'Tracking Number (Optional)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primaryGreen),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              context.read<SimplifiedDonationBloc>().add(
                StartDeliveryRequested(
                  donationId: widget.donation.id,
                  trackingNumber: _trackingController.text.trim().isEmpty
                      ? null
                      : _trackingController.text.trim(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Start Delivery',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMarkDeliveredButton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mark as Delivered',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSizes.paddingS),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Delivery Notes (Optional)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primaryGreen),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              context.read<SimplifiedDonationBloc>().add(
                MarkAsDeliveredRequested(
                  donationId: widget.donation.id,
                  deliveryNotes: _notesController.text.trim().isEmpty
                      ? null
                      : _notesController.text.trim(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Mark as Delivered',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompleteButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: () {
          context.read<SimplifiedDonationBloc>().add(
            CompleteDonationProcessRequested(donationId: widget.donation.id),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.hopeGreen,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Complete Donation Process',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildCompletedMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.hopeGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.hopeGreen.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: AppColors.hopeGreen, size: 24),
          const SizedBox(width: AppSizes.paddingM),
          const Expanded(
            child: Text(
              'Donation process completed successfully!',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
