import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';
import '../bloc/donation_bloc.dart';
import '../bloc/donation_event.dart';
import '../bloc/donation_state.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import 'donation_complete_screen.dart';

class DonationMoneyScreen extends StatefulWidget {
  final String requestId;
  final String recipientId;
  final String recipientName;
  final String itemName;

  const DonationMoneyScreen({
    super.key,
    required this.requestId,
    required this.recipientId,
    required this.recipientName,
    required this.itemName,
  });

  @override
  State<DonationMoneyScreen> createState() => _DonationMoneyScreenState();
}

class _DonationMoneyScreenState extends State<DonationMoneyScreen> {
  double selectedAmount = 1000.0;
  final TextEditingController _customAmountController = TextEditingController();
  bool isCustomAmount = false;

  final List<double> presetAmounts = [1000.0, 2500.0, 5000.0];

  @override
  void initState() {
    super.initState();
    _customAmountController.text = selectedAmount.toString();
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DonationBloc, DonationState>(
      listener: (context, state) {
        if (state is DonationCreated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) =>
                  DonationCompleteScreen(donation: state.donation),
            ),
            (route) => route.isFirst,
          );
        } else if (state is DonationFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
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
            'Make a Donation',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.paddingM),
              child: Center(
                child: Text(
                  'Step 1 of 3',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Progress Bar
            Container(
              width: double.infinity,
              height: 4,
              color: AppColors.unselectedGrey,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.33,
                child: Container(color: AppColors.primaryBlue),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Request Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSizes.paddingL),
                      decoration: BoxDecoration(
                        color: AppColors.lightBlueCard,
                        borderRadius: BorderRadius.circular(AppSizes.radiusL),
                        border: Border.all(color: AppColors.borderGrey),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.itemName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSizes.paddingS),
                          Text(
                            widget.recipientName,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSizes.paddingM),
                          Text(
                            'Need ${widget.itemName.toLowerCase()} for students from low-income families.',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSizes.paddingXL),

                    // Donation Type Selection
                    const Text(
                      'How would you like to help?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: AppSizes.paddingM),

                    // Donate Money Option (Selected)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSizes.paddingL),
                      decoration: BoxDecoration(
                        color: AppColors.selectedBlue,
                        borderRadius: BorderRadius.circular(AppSizes.radiusL),
                        border: Border.all(
                          color: AppColors.primaryBlue,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.payments_outlined,
                            size: 24,
                            color: AppColors.primaryBlue,
                          ),
                          const SizedBox(width: AppSizes.paddingM),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Donate Money',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryBlue,
                                  ),
                                ),
                                const SizedBox(height: AppSizes.paddingS),
                                Text(
                                  'Contribute funds to purchase ${widget.itemName.toLowerCase()}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primaryBlue,
                            size: 24,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSizes.paddingXL),

                    // Amount Selection
                    const Text(
                      'Select an amount',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: AppSizes.paddingM),

                    // Preset Amount Buttons
                    Row(
                      children: presetAmounts.map((amount) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: AppSizes.paddingS,
                            ),
                            child: _buildAmountButton(amount),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppSizes.paddingM),

                    // Custom Amount Input
                    TextFormField(
                      controller: _customAmountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'LKR Custom amount',
                        prefixText: 'LKR ',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          borderSide: const BorderSide(
                            color: AppColors.borderGrey,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          borderSide: const BorderSide(
                            color: AppColors.borderGrey,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          borderSide: const BorderSide(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        filled: true,
                        fillColor: AppColors.unselectedGrey,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.paddingM,
                          vertical: AppSizes.paddingM,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          selectedAmount = double.tryParse(value) ?? 0.0;
                          isCustomAmount = true;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Continue Button
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: BlocBuilder<DonationBloc, DonationState>(
                builder: (context, state) {
                  return SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeight,
                    child: ElevatedButton(
                      onPressed: state is DonationLoading
                          ? null
                          : _handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                        ),
                        elevation: 0,
                      ),
                      child: state is DonationLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountButton(double amount) {
    final isSelected = selectedAmount == amount && !isCustomAmount;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedAmount = amount;
          isCustomAmount = false;
          _customAmountController.text = amount.toString();
        });
      },
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : AppColors.unselectedGrey,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.borderGrey,
          ),
        ),
        child: Center(
          child: Text(
            'LKR ${amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  void _handleContinue() {
    if (selectedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get current user ID from auth bloc
    final authBloc = context.read<AuthBloc>();
    final currentUser = authBloc.state;

    if (currentUser is AuthAuthenticated) {
      final donation = DonationModel(
        id: '', // Will be set by Firestore
        donorId: currentUser.user.id,
        requestId: widget.requestId,
        recipientId: widget.recipientId,
        recipientName: widget.recipientName,
        itemName: widget.itemName,
        donationType: DonationType.money,
        quantity: 1,
        amount: selectedAmount,
        deliveryMethod:
            DeliveryMethod.ngoPartner, // Default for money donations
        status: DonationStatus.pending,
        createdAt: DateTime.now(),
      );

      context.read<DonationBloc>().add(
        CreateDonationRequested(donation: donation),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to make a donation'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
