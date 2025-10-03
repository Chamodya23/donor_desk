import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/volunteer_request_model.dart';
import '../../../../core/models/volunteer_application_model.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../bloc/volunteer_request_bloc.dart';
import '../bloc/volunteer_request_event.dart';
import '../bloc/volunteer_request_state.dart';
import '../../../../l10n/app_localizations.dart';

class ApplyToVolunteerRequestScreen extends StatefulWidget {
  final VolunteerRequestModel request;

  const ApplyToVolunteerRequestScreen({super.key, required this.request});

  @override
  State<ApplyToVolunteerRequestScreen> createState() =>
      _ApplyToVolunteerRequestScreenState();
}

class _ApplyToVolunteerRequestScreenState
    extends State<ApplyToVolunteerRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motivationController = TextEditingController();
  final _experienceController = TextEditingController();
  final _skillsController = TextEditingController();

  List<String> _volunteerSkills = [];

  @override
  void dispose() {
    _motivationController.dispose();
    _experienceController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VolunteerRequestBloc, VolunteerRequestState>(
      listener: (context, state) {
        if (state is VolunteerApplicationCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.applicationSubmittedSuccessfully,
              ),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
          Navigator.of(context).pop();
        } else if (state is VolunteerRequestFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundGrey,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Apply to Volunteer',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            if (authState is! AuthAuthenticated) {
              return const Center(
                child: Text(
                  'Please log in to apply for volunteer opportunities',
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Request Summary
                    _buildRequestSummary(),
                    const SizedBox(height: AppSizes.paddingXL),

                    // Application Form
                    const Text(
                      'Application Form',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    const Text(
                      'Tell us why you\'re interested in this volunteer opportunity and what you can contribute.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingL),

                    // Motivation
                    TextFormField(
                      controller: _motivationController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText:
                            'Why do you want to volunteer for this opportunity?',
                        hintText: 'Share your motivation and interest...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please share your motivation';
                        }
                        if (value.length < 50) {
                          return 'Please provide at least 50 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingL),

                    // Relevant Experience
                    TextFormField(
                      controller: _experienceController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Relevant Experience',
                        hintText:
                            'Describe your relevant experience and background...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please describe your relevant experience';
                        }
                        if (value.length < 30) {
                          return 'Please provide at least 30 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingL),

                    // Skills
                    TextFormField(
                      controller: _skillsController,
                      decoration: const InputDecoration(
                        labelText: 'Your Skills (comma separated)',
                        hintText: 'e.g., Teaching, Communication, Mathematics',
                        border: OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.psychology),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _volunteerSkills = value
                              .split(',')
                              .map((skill) => skill.trim())
                              .where((skill) => skill.isNotEmpty)
                              .toList();
                        });
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingM),

                    // Skills Preview
                    if (_volunteerSkills.isNotEmpty) ...[
                      const Text(
                        'Your Skills:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingS),
                      Wrap(
                        spacing: AppSizes.paddingS,
                        runSpacing: AppSizes.paddingS,
                        children: _volunteerSkills.map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.paddingS,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightBlueCard,
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusS,
                              ),
                            ),
                            child: Text(
                              skill,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSizes.paddingL),
                    ],

                    // Terms and Conditions
                    Container(
                      padding: const EdgeInsets.all(AppSizes.paddingM),
                      decoration: BoxDecoration(
                        color: AppColors.lightBlueCard,
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                        border: Border.all(color: AppColors.borderGrey),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Important Information',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSizes.paddingS),
                          const Text(
                            '• Your application will be reviewed by the organization\n'
                            '• You will be contacted if selected for this opportunity\n'
                            '• You can withdraw your application at any time\n'
                            '• Please ensure you can commit to the required time',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingXL),

                    // Submit Button
                    BlocBuilder<VolunteerRequestBloc, VolunteerRequestState>(
                      builder: (context, state) {
                        return SizedBox(
                          width: double.infinity,
                          height: AppSizes.buttonHeight,
                          child: ElevatedButton(
                            onPressed: state is VolunteerRequestLoading
                                ? null
                                : _handleSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusM,
                                ),
                              ),
                              elevation: 0,
                            ),
                            child: state is VolunteerRequestLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: AppColors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Submit Application',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingM),

                    // Cancel Button
                    SizedBox(
                      width: double.infinity,
                      height: AppSizes.buttonHeight,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.borderGrey),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusM,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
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
            );
          },
        ),
      ),
    );
  }

  Widget _buildRequestSummary() {
    return Container(
      width: double.infinity,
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
          Row(
            children: [
              Icon(
                widget.request.type.icon,
                color: AppColors.primaryBlue,
                size: 24,
              ),
              const SizedBox(width: AppSizes.paddingM),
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
                  color: widget.request.urgency.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  widget.request.urgency.displayName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: widget.request.urgency.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            widget.request.description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSizes.paddingM),
          Row(
            children: [
              Icon(Icons.location_on, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                widget.request.location,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${widget.request.durationHours}h',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              Icon(Icons.people, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${widget.request.appliedVolunteerIds.length}/${widget.request.maxVolunteers}',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      return;
    }

    final application = VolunteerApplicationModel(
      id: '', // Will be set by Firestore
      volunteerRequestId: widget.request.id,
      volunteerId: authState.user.id,
      volunteerName: authState.user.name,
      volunteerEmail: authState.user.email,
      volunteerPhone: authState.user.phoneNumber ?? '',
      volunteerArea: 'Not specified',
      volunteerSkills: _volunteerSkills,
      motivation: _motivationController.text.trim(),
      relevantExperience: _experienceController.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    context.read<VolunteerRequestBloc>().add(
      ApplyToVolunteerRequestRequested(application: application),
    );
  }
}
