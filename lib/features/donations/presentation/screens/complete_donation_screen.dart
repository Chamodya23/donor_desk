import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../config/app_themes.dart';
import '../../../../shared/widgets/success_dialog.dart';
import '../bloc/donation_completion_bloc.dart';
import '../bloc/donation_completion_event.dart';
import '../bloc/donation_completion_state.dart';

class CompleteDonationScreen extends StatefulWidget {
  final DonationModel donation;

  const CompleteDonationScreen({super.key, required this.donation});

  @override
  State<CompleteDonationScreen> createState() => _CompleteDonationScreenState();
}

class _CompleteDonationScreenState extends State<CompleteDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _trackingController = TextEditingController();
  final List<String> _deliveryPhotos = [];

  @override
  void dispose() {
    _notesController.dispose();
    _trackingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.completeDonation),
        backgroundColor: AppThemes.getPrimaryColorForUser(
          context,
          isDonor: true,
        ),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: BlocListener<DonationCompletionBloc, DonationCompletionState>(
        listener: (context, state) {
          if (state is DonationCompletionSuccess) {
            // Show success dialog
            SuccessDialog.show(
              context: context,
              title: 'Donation Completed!',
              message:
                  'Thank you for completing your donation. Your contribution has been successfully delivered and will make a real difference.',
              confirmButtonText: 'Continue',
              onConfirm: () {
                // Close the dialog and return to previous screen
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(
                  context,
                ).pop(true); // Return to previous screen with success
              },
            );
          } else if (state is DonationCompletionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDonationInfoCard(),
                const SizedBox(height: 24),
                _buildCompletionForm(),
                const SizedBox(height: 24),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDonationInfoCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.donationDetails,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              AppLocalizations.of(context)!.itemName,
              widget.donation.itemName,
            ),
            _buildInfoRow(
              AppLocalizations.of(context)!.quantity,
              widget.donation.quantity.toString(),
            ),
            _buildInfoRow(
              AppLocalizations.of(context)!.amount,
              'Rs. ${widget.donation.amount.toStringAsFixed(2)}',
            ),
            _buildInfoRow(
              AppLocalizations.of(context)!.deliveryMethod,
              widget.donation.deliveryMethod.displayName,
            ),
            _buildInfoRow(
              AppLocalizations.of(context)!.recipient,
              widget.donation.recipientName,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionForm() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.completionDetails,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _trackingController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.trackingNumber,
                hintText: AppLocalizations.of(context)!.enterTrackingNumber,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.local_shipping),
              ),
              validator: (value) {
                if (widget.donation.deliveryMethod !=
                        DeliveryMethod.selfDelivery &&
                    (value == null || value.isEmpty)) {
                  return AppLocalizations.of(
                    context,
                  )!.pleaseEnterTrackingNumber;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.completionNotes,
                hintText: AppLocalizations.of(context)!.enterCompletionNotes,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.note),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.deliveryPhotos,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            _buildPhotoSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: _deliveryPhotos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate,
                    size: 32,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.addDeliveryPhotos,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _deliveryPhotos.length + 1,
              itemBuilder: (context, index) {
                if (index == _deliveryPhotos.length) {
                  return GestureDetector(
                    onTap: _addPhoto,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.add),
                    ),
                  );
                }
                return Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: NetworkImage(_deliveryPhotos[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removePhoto(index),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: BlocBuilder<DonationCompletionBloc, DonationCompletionState>(
            builder: (context, state) {
              return ElevatedButton(
                onPressed: state is DonationCompletionLoading
                    ? null
                    : _completeDonation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppThemes.getPrimaryColorForUser(
                    context,
                    isDonor: true,
                  ),
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: state is DonationCompletionLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(AppLocalizations.of(context)!.completeDonation),
              );
            },
          ),
        ),
      ],
    );
  }

  void _addPhoto() {
    // In a real implementation, this would open image picker
    // For now, we'll just add a placeholder
    setState(() {
      _deliveryPhotos.add('https://via.placeholder.com/150');
    });
  }

  void _removePhoto(int index) {
    setState(() {
      _deliveryPhotos.removeAt(index);
    });
  }

  void _completeDonation() {
    if (_formKey.currentState!.validate()) {
      context.read<DonationCompletionBloc>().add(
        CompleteDonation(
          donationId: widget.donation.id,
          completionNotes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
          trackingNumber: _trackingController.text.trim().isEmpty
              ? null
              : _trackingController.text.trim(),
          deliveryPhotos: _deliveryPhotos.isEmpty ? null : _deliveryPhotos,
        ),
      );

      // Trigger real-time updates after completing donation
      // This will notify both donor and recipient about the status change
      context.read<DonationCompletionBloc>().add(
        CheckAndUpdateRequestStatus(requestId: widget.donation.requestId),
      );
    }
  }
}
