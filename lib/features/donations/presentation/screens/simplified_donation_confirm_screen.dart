import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../shared/widgets/success_dialog.dart';
import '../../../../core/models/donation_model.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../donor/presentation/screens/donor_dashboard.dart';
import '../bloc/simplified_donation_bloc.dart';
import '../bloc/simplified_donation_event.dart';
import '../bloc/simplified_donation_state.dart';

class SimplifiedDonationConfirmScreen extends StatefulWidget {
  final String requestId;
  final String recipientId;
  final String recipientName;
  final String itemName;
  final int quantity;
  final double amount;
  final DeliveryMethod deliveryMethod;

  const SimplifiedDonationConfirmScreen({
    super.key,
    required this.requestId,
    required this.recipientId,
    required this.recipientName,
    required this.itemName,
    required this.quantity,
    required this.amount,
    required this.deliveryMethod,
  });

  @override
  State<SimplifiedDonationConfirmScreen> createState() =>
      _SimplifiedDonationConfirmScreenState();
}

class _SimplifiedDonationConfirmScreenState
    extends State<SimplifiedDonationConfirmScreen> {
  final TextEditingController _notesController = TextEditingController();
  bool _isConfirming = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SimplifiedDonationBloc, SimplifiedDonationState>(
      listener: (context, state) {
        if (state is SimplifiedDonationCreated) {
          // Show success dialog
          SuccessDialog.show(
            context: context,
            title: 'Donation Confirmed!',
            message:
                'Thank you for your generous donation. Your contribution will make a real difference in someone\'s life.',
            confirmButtonText: 'Continue to Home',
            onConfirm: () {
              // Close the dialog and navigate to donor dashboard (home page)
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const DonorDashboard()),
                (route) => false,
              );
            },
          );
        } else if (state is SimplifiedDonationFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.errorRed,
            ),
          );
          setState(() {
            _isConfirming = false;
          });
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
            'Confirm Donation',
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
              // Donation Summary Card
              Container(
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
                          Icons.check_circle_outline,
                          color: AppColors.primaryGreen,
                          size: 24,
                        ),
                        const SizedBox(width: AppSizes.paddingS),
                        const Text(
                          'Donation Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    _buildSummaryRow('Item', widget.itemName),
                    _buildSummaryRow('Quantity', '${widget.quantity}'),
                    _buildSummaryRow(
                      'Amount',
                      'Rs. ${widget.amount.toStringAsFixed(2)}',
                    ),
                    _buildSummaryRow('Recipient', widget.recipientName),
                    _buildSummaryRow(
                      'Delivery Method',
                      widget.deliveryMethod.displayName,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSizes.paddingXL),

              // Notes Section
              const Text(
                'Additional Notes (Optional)',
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
                  hintText: 'Add any additional notes for the recipient...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.borderGrey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primaryGreen),
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.paddingXL),

              // Important Notice
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: AppColors.warningYellow.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.warningYellow.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.warningYellow,
                      size: 20,
                    ),
                    const SizedBox(width: AppSizes.paddingS),
                    Expanded(
                      child: Text(
                        'By confirming, you agree to deliver the items as specified. The recipient will be notified immediately.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSizes.paddingXL),

              // Confirm Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isConfirming ? null : _confirmDonation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isConfirming
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Confirm Donation',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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

  void _confirmDonation() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      setState(() {
        _isConfirming = true;
      });

      context.read<SimplifiedDonationBloc>().add(
        CreateAndConfirmDonationRequested(
          donorId: authState.user.id,
          requestId: widget.requestId,
          recipientId: widget.recipientId,
          recipientName: widget.recipientName,
          itemName: widget.itemName,
          quantity: widget.quantity,
          amount: widget.amount,
          deliveryMethod: widget.deliveryMethod,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        ),
      );
    }
  }
}
