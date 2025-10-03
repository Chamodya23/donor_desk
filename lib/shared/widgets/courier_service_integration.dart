import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/app_localizations.dart';

class CourierServiceIntegration {
  static Future<bool> openPickMe({
    required String pickupAddress,
    required String deliveryAddress,
    required String itemDescription,
    required String recipientName,
    required String recipientPhone,
  }) async {
    try {
      // PickMe deep link format
      final Uri pickmeUri = Uri.parse(
        'pickme://delivery?'
        'pickup_address=${Uri.encodeComponent(pickupAddress)}&'
        'delivery_address=${Uri.encodeComponent(deliveryAddress)}&'
        'item_description=${Uri.encodeComponent(itemDescription)}&'
        'recipient_name=${Uri.encodeComponent(recipientName)}&'
        'recipient_phone=${Uri.encodeComponent(recipientPhone)}',
      );

      if (await canLaunchUrl(pickmeUri)) {
        await launchUrl(pickmeUri, mode: LaunchMode.externalApplication);
        return true;
      } else {
        // Fallback to PickMe website
        final Uri webUri = Uri.parse('https://play.google.com/store/apps/details?id=com.pickme.passenger');
        if (await canLaunchUrl(webUri)) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
          return true;
        }
        return false;
      }
    } catch (e) {
      print('Error opening PickMe: $e');
      return false;
    }
  }

  static Future<bool> openUberEats() async {
    try {
      final Uri uberUri = Uri.parse('ubereats://delivery');

      if (await canLaunchUrl(uberUri)) {
        await launchUrl(uberUri, mode: LaunchMode.externalApplication);
        return true;
      } else {
        // Fallback to Uber Eats website
        final Uri webUri = Uri.parse('https://www.ubereats.com');
        if (await canLaunchUrl(webUri)) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
          return true;
        }
        return false;
      }
    } catch (e) {
      print('Error opening Uber Eats: $e');
      return false;
    }
  }

  static Future<bool> openFoodPanda() async {
    try {
      final Uri foodpandaUri = Uri.parse('foodpanda://delivery');

      if (await canLaunchUrl(foodpandaUri)) {
        await launchUrl(foodpandaUri, mode: LaunchMode.externalApplication);
        return true;
      } else {
        // Fallback to Foodpanda website
        final Uri webUri = Uri.parse('https://www.foodpanda.lk');
        if (await canLaunchUrl(webUri)) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
          return true;
        }
        return false;
      }
    } catch (e) {
      print('Error opening Foodpanda: $e');
      return false;
    }
  }
}

class CourierServiceSelectionDialog extends StatefulWidget {
  final String pickupAddress;
  final String deliveryAddress;
  final String itemDescription;
  final String recipientName;
  final String recipientPhone;

  const CourierServiceSelectionDialog({
    super.key,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.itemDescription,
    required this.recipientName,
    required this.recipientPhone,
  });

  @override
  State<CourierServiceSelectionDialog> createState() =>
      _CourierServiceSelectionDialogState();
}

class _CourierServiceSelectionDialogState
    extends State<CourierServiceSelectionDialog> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.selectCourierService),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context)!.chooseCourierServiceMessage,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const CircularProgressIndicator()
          else
            Column(
              children: [
                _buildCourierOption(
                  title: 'PickMe',
                  description: AppLocalizations.of(context)!.pickmeDescription,
                  icon: Icons.local_shipping,
                  color: Colors.blue,
                  onTap: () => _openCourierService('pickme'),
                ),
                const SizedBox(height: 12),
                _buildCourierOption(
                  title: 'Uber Eats',
                  description: AppLocalizations.of(
                    context,
                  )!.uberEatsDescription,
                  icon: Icons.delivery_dining,
                  color: Colors.black,
                  onTap: () => _openCourierService('uber'),
                ),
                const SizedBox(height: 12),
                _buildCourierOption(
                  title: 'Foodpanda',
                  description: AppLocalizations.of(
                    context,
                  )!.foodpandaDescription,
                  icon: Icons.restaurant,
                  color: Colors.pink,
                  onTap: () => _openCourierService('foodpanda'),
                ),
              ],
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(false),
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(true),
          child: Text(AppLocalizations.of(context)!.skip),
        ),
      ],
    );
  }

  Widget _buildCourierOption({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _openCourierService(String service) async {
    setState(() => _isLoading = true);

    bool success = false;
    switch (service) {
      case 'pickme':
        success = await CourierServiceIntegration.openPickMe(
          pickupAddress: widget.pickupAddress,
          deliveryAddress: widget.deliveryAddress,
          itemDescription: widget.itemDescription,
          recipientName: widget.recipientName,
          recipientPhone: widget.recipientPhone,
        );
        break;
      case 'uber':
        success = await CourierServiceIntegration.openUberEats();
        break;
      case 'foodpanda':
        success = await CourierServiceIntegration.openFoodPanda();
        break;
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.courierServiceOpened),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.courierServiceError),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
