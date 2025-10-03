import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/app_localizations.dart';

class ContactActionButtons extends StatelessWidget {
  final String? contactNumber;
  final String recipientName;

  const ContactActionButtons({
    super.key,
    required this.contactNumber,
    required this.recipientName,
  });

  @override
  Widget build(BuildContext context) {
    if (contactNumber == null || contactNumber!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Call Button
        IconButton(
          onPressed: () => _makePhoneCall(contactNumber!),
          icon: const Icon(Icons.phone),
          tooltip: AppLocalizations.of(context)!.call,
          style: IconButton.styleFrom(
            backgroundColor: Colors.green.withValues(alpha: 0.1),
            foregroundColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Message Button
        IconButton(
          onPressed: () => _sendMessage(contactNumber!),
          icon: const Icon(Icons.message),
          tooltip: AppLocalizations.of(context)!.message,
          style: IconButton.styleFrom(
            backgroundColor: Colors.blue.withValues(alpha: 0.1),
            foregroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);

    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        throw Exception('Could not launch phone app');
      }
    } catch (e) {
      // Handle error - could show a snackbar or dialog
      print('Error launching phone app: $e');
    }
  }

  Future<void> _sendMessage(String phoneNumber) async {
    // Remove any non-digit characters except + for international numbers
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // For WhatsApp (you can also use SMS)
    final Uri whatsappUri = Uri.parse('https://wa.me/$cleanNumber');

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to SMS
        final Uri smsUri = Uri(scheme: 'sms', path: phoneNumber);
        if (await canLaunchUrl(smsUri)) {
          await launchUrl(smsUri);
        } else {
          throw Exception('Could not launch messaging app');
        }
      }
    } catch (e) {
      // Handle error - could show a snackbar or dialog
      print('Error launching messaging app: $e');
    }
  }
}

class ContactInfoCard extends StatelessWidget {
  final String? contactNumber;
  final String recipientName;

  const ContactInfoCard({
    super.key,
    required this.contactNumber,
    required this.recipientName,
  });

  @override
  Widget build(BuildContext context) {
    if (contactNumber == null || contactNumber!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.contact_phone,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.contactInfo,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipientName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        contactNumber!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                ContactActionButtons(
                  contactNumber: contactNumber,
                  recipientName: recipientName,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
