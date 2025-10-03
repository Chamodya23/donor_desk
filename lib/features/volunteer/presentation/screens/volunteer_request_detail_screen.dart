import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/volunteer_request_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../shared/enums/user_type.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../../../features/authentication/presentation/bloc/auth_state.dart';
import '../../../../features/messaging/presentation/bloc/message_bloc.dart';
import '../../../../features/messaging/presentation/widgets/contact_dialog.dart';
import '../../../../features/messaging/domain/services/message_service.dart';
import '../../../../features/messaging/data/repositories/message_repository.dart';
import 'apply_to_volunteer_request_screen.dart';

class VolunteerRequestDetailScreen extends StatefulWidget {
  final VolunteerRequestModel request;

  const VolunteerRequestDetailScreen({super.key, required this.request});

  @override
  State<VolunteerRequestDetailScreen> createState() =>
      _VolunteerRequestDetailScreenState();
}

class _VolunteerRequestDetailScreenState
    extends State<VolunteerRequestDetailScreen> {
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
        title: const Text(
          'Request Details',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.textPrimary),
            onPressed: _shareRequest,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(AppSizes.paddingL),
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusL),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Type
                  Row(
                    children: [
                      Icon(
                        widget.request.type.icon,
                        color: AppColors.primaryBlue,
                        size: 28,
                      ),
                      const SizedBox(width: AppSizes.paddingM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.request.title,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.request.type.displayName,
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
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: widget.request.urgency.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppSizes.radiusS),
                        ),
                        child: Text(
                          widget.request.urgency.displayName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: widget.request.urgency.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.paddingM),

                  // Description
                  Text(
                    widget.request.description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingL),

                  // Quick Info
                  Row(
                    children: [
                      _buildInfoChip(
                        Icons.location_on,
                        widget.request.location,
                      ),
                      const SizedBox(width: AppSizes.paddingM),
                      _buildInfoChip(
                        Icons.access_time,
                        '${widget.request.durationHours}h',
                      ),
                      const SizedBox(width: AppSizes.paddingM),
                      _buildInfoChip(
                        Icons.people,
                        '${widget.request.appliedVolunteerIds.length}/${widget.request.maxVolunteers}',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Details Section
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusL),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Request Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingM),

                  // Schedule
                  _buildDetailRow(
                    'Schedule',
                    '${_formatDate(widget.request.preferredStartDate)} - ${_formatDate(widget.request.preferredEndDate)}',
                    Icons.calendar_today,
                  ),
                  const SizedBox(height: AppSizes.paddingM),

                  // Location
                  _buildDetailRow(
                    'Location',
                    '${widget.request.location}, ${widget.request.district}',
                    Icons.location_on,
                  ),
                  const SizedBox(height: AppSizes.paddingM),

                  // Duration
                  _buildDetailRow(
                    'Duration',
                    '${widget.request.durationHours} hours total',
                    Icons.access_time,
                  ),
                  const SizedBox(height: AppSizes.paddingM),

                  // Volunteers Needed
                  _buildDetailRow(
                    'Volunteers Needed',
                    '${widget.request.maxVolunteers} volunteers',
                    Icons.people,
                  ),
                  const SizedBox(height: AppSizes.paddingM),

                  // Posted Date
                  _buildDetailRow(
                    'Posted',
                    _formatDate(widget.request.createdAt),
                    Icons.schedule,
                  ),
                ],
              ),
            ),

            // Skills Section
            if (widget.request.requiredSkills.isNotEmpty) ...[
              const SizedBox(height: AppSizes.paddingL),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingL,
                ),
                padding: const EdgeInsets.all(AppSizes.paddingL),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Required Skills',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    Wrap(
                      spacing: AppSizes.paddingS,
                      runSpacing: AppSizes.paddingS,
                      children: widget.request.requiredSkills.map((skill) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.paddingM,
                            vertical: AppSizes.paddingS,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightBlueCard,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusS,
                            ),
                            border: Border.all(
                              color: AppColors.primaryBlue.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            skill,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],

            // Additional Requirements
            if (widget.request.additionalRequirements.isNotEmpty) ...[
              const SizedBox(height: AppSizes.paddingL),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingL,
                ),
                padding: const EdgeInsets.all(AppSizes.paddingL),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Additional Requirements',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    Text(
                      widget.request.additionalRequirements,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Contact Information
            const SizedBox(height: AppSizes.paddingL),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusL),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Contact Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingM),
                  _buildDetailRow(
                    'Organization',
                    widget.request.recipientName,
                    Icons.business,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _buildDetailRow(
                    'Email',
                    widget.request.recipientEmail,
                    Icons.email,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _buildDetailRow(
                    'Phone',
                    widget.request.recipientPhone,
                    Icons.phone,
                  ),
                ],
              ),
            ),

            // Action Buttons
            const SizedBox(height: AppSizes.paddingXL),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingL,
              ),
              child: Column(
                children: [
                  // Apply Button
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeight,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ApplyToVolunteerRequestScreen(
                              request: widget.request,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Apply to Volunteer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingM),

                  // Contact Button
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonHeight,
                    child: BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, authState) {
                        if (authState is AuthAuthenticated) {
                          return ElevatedButton.icon(
                            onPressed: () =>
                                _showContactDialog(context, authState.user),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.pureWhite,
                              foregroundColor: AppColors.trustBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusM,
                                ),
                                side: const BorderSide(
                                  color: AppColors.trustBlue,
                                  width: 2,
                                ),
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.message_outlined, size: 20),
                            label: const Text(
                              'Contact Recipient',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.paddingXL),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightBlueCard,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryBlue),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: AppSizes.paddingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _shareRequest() {
    // TODO: Implement sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.sharingFunctionalityComingSoon,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showContactDialog(BuildContext context, UserModel currentUser) {
    // Create recipient user from volunteer request data
    final recipientUser = UserModel(
      id: widget.request.recipientId,
      name: widget.request.recipientName,
      email: widget.request.recipientEmail,
      phoneNumber: widget.request.recipientPhone,
      userType: UserType.recipient,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    showDialog(
      context: context,
      builder: (context) => BlocProvider(
        create: (context) => MessageBloc(
          messageService: MessageService(
            messageRepository: MessageRepositoryImpl(),
          ),
        ),
        child: ContactDialog(
          volunteerRequest: widget.request,
          currentUser: currentUser,
          recipientUser: recipientUser,
        ),
      ),
    );
  }
}
