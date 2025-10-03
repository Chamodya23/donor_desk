import 'package:flutter/material.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/widgets/courier_service_integration.dart';
import 'simplified_donation_confirm_screen.dart';

class DonationDeliveryScreen extends StatefulWidget {
  final String requestId;
  final String recipientId;
  final String recipientName;
  final String itemName;
  final int quantity;

  const DonationDeliveryScreen({
    super.key,
    required this.requestId,
    required this.recipientId,
    required this.recipientName,
    required this.itemName,
    required this.quantity,
  });

  @override
  State<DonationDeliveryScreen> createState() => _DonationDeliveryScreenState();
}

class _DonationDeliveryScreenState extends State<DonationDeliveryScreen> {
  DeliveryMethod selectedMethod = DeliveryMethod.courierService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                'Step 2 of 3',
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
              widthFactor: 0.67,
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
                          'Need ${widget.quantity} ${widget.itemName.toLowerCase()} for students from low-income families.',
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

                  // Delivery Method Selection
                  const Text(
                    'Delivery Method',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: AppSizes.paddingM),

                  // Self Delivery Option
                  _buildDeliveryMethodCard(
                    method: DeliveryMethod.selfDelivery,
                    title: 'Self Delivery',
                    description: 'I\'ll deliver the items myself',
                    icon: Icons.directions_walk,
                    isSelected: selectedMethod == DeliveryMethod.selfDelivery,
                    onTap: () {
                      setState(() {
                        selectedMethod = DeliveryMethod.selfDelivery;
                      });
                    },
                  ),

                  const SizedBox(height: AppSizes.paddingM),

                  // Courier Service Option
                  _buildDeliveryMethodCard(
                    method: DeliveryMethod.courierService,
                    title: 'Courier Service',
                    description:
                        'Use a partner delivery service (PickMe, etc.)',
                    icon: Icons.local_shipping_outlined,
                    isSelected: selectedMethod == DeliveryMethod.courierService,
                    onTap: () {
                      setState(() {
                        selectedMethod = DeliveryMethod.courierService;
                      });
                    },
                  ),

                  const SizedBox(height: AppSizes.paddingM),

                  // NGO Partner Option
                  _buildDeliveryMethodCard(
                    method: DeliveryMethod.ngoPartner,
                    title: 'NGO Partner',
                    description: 'Our NGO partners will handle delivery',
                    icon: Icons.people_outline,
                    isSelected: selectedMethod == DeliveryMethod.ngoPartner,
                    onTap: () {
                      setState(() {
                        selectedMethod = DeliveryMethod.ngoPartner;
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
            child: SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: ElevatedButton(
                onPressed: _handleContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryMethodCard({
    required DeliveryMethod method,
    required String title,
    required String description,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSizes.paddingL),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.selectedBlue : AppColors.unselectedGrey,
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.borderGrey,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? AppColors.primaryBlue : AppColors.iconGrey,
            ),
            const SizedBox(width: AppSizes.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primaryBlue,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  void _handleContinue() async {
    if (selectedMethod == DeliveryMethod.courierService) {
      // Show courier service selection dialog
      final bool courierSelected =
          await showDialog<bool>(
            context: context,
            builder: (context) => CourierServiceSelectionDialog(
              pickupAddress:
                  'Your Address', // This should come from user profile
              deliveryAddress:
                  'Recipient Address', // This should come from request
              itemDescription: '${widget.quantity} ${widget.itemName}',
              recipientName: widget.recipientName,
              recipientPhone:
                  'Recipient Phone', // This should come from request
            ),
          ) ??
          false;

      if (!courierSelected) {
        // User cancelled courier service selection
        return;
      }
    }

    // Proceed to simplified confirmation screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SimplifiedDonationConfirmScreen(
          requestId: widget.requestId,
          recipientId: widget.recipientId,
          recipientName: widget.recipientName,
          itemName: widget.itemName,
          quantity: widget.quantity,
          amount: 0.0, // This should be passed from previous screen
          deliveryMethod: selectedMethod,
        ),
      ),
    );
  }
}
