import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/volunteer_model.dart';
import '../bloc/volunteer_bloc.dart';
import '../bloc/volunteer_event.dart';
import '../bloc/volunteer_state.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import 'volunteer_complete_screen.dart';

class VolunteerApplicationScreen extends StatefulWidget {
  const VolunteerApplicationScreen({super.key});

  @override
  State<VolunteerApplicationScreen> createState() =>
      _VolunteerApplicationScreenState();
}

class _VolunteerApplicationScreenState
    extends State<VolunteerApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _areaController = TextEditingController();
  final _additionalInfoController = TextEditingController();

  VolunteerType _selectedVolunteerType = VolunteerType.teachingMentorship;
  final Set<Availability> _selectedAvailability = {};

  @override
  void initState() {
    super.initState();
    // Pre-fill with user data if available
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _fullNameController.text = authState.user.name;
      _emailController.text = authState.user.email;
      _phoneController.text = authState.user.phoneNumber ?? '';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _areaController.dispose();
    _additionalInfoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VolunteerBloc, VolunteerState>(
      listener: (context, state) {
        if (state is VolunteerApplicationCreated) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => VolunteerCompleteScreen(
                applicationId: state.applicationId,
                volunteerType: _selectedVolunteerType,
              ),
            ),
          );
        } else if (state is VolunteerFailure) {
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
            'Become a Volunteer',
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
              // Header Section
              const Text(
                'Become a Volunteer',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSizes.paddingS),
              const Text(
                'Share your time and skills to support education in Sri Lanka.',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSizes.paddingXL),

              // Volunteer Role Descriptions
              _buildVolunteerRoleCards(),
              const SizedBox(height: AppSizes.paddingXL),

              // Volunteer Application Form
              const Text(
                'Volunteer Application',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSizes.paddingL),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Full Name
                    TextFormField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        hintText: 'Enter your full name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingM),

                    // Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'Enter your email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        ).hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingM),

                    // Phone Number
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'Enter your phone number',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingM),

                    // Area/District
                    TextFormField(
                      controller: _areaController,
                      decoration: const InputDecoration(
                        labelText: 'Area/District',
                        hintText: 'e.g., Colombo, Kandy, Galle',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your area/district';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.paddingL),

                    // Volunteer Type Selection
                    const Text(
                      'Volunteer Type',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    _buildVolunteerTypeSelection(),
                    const SizedBox(height: AppSizes.paddingL),

                    // Availability Selection
                    const Text(
                      'Availability',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingM),
                    _buildAvailabilitySelection(),
                    const SizedBox(height: AppSizes.paddingL),

                    // Additional Information
                    TextFormField(
                      controller: _additionalInfoController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Additional Information',
                        hintText:
                            'Tell us about your skills and why you want to volunteer...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingXL),

                    // Submission Info
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: AppColors.primaryBlue,
                          size: 20,
                        ),
                        const SizedBox(width: AppSizes.paddingS),
                        const Expanded(
                          child: Text(
                            'We\'ll contact you to schedule an orientation session.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.paddingXL),

                    // Submit Button
                    BlocBuilder<VolunteerBloc, VolunteerState>(
                      builder: (context, state) {
                        return SizedBox(
                          width: double.infinity,
                          height: AppSizes.buttonHeight,
                          child: ElevatedButton(
                            onPressed: state is VolunteerLoading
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
                            child: state is VolunteerLoading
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVolunteerRoleCards() {
    return Column(
      children: VolunteerType.values.map((type) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
          padding: const EdgeInsets.all(AppSizes.paddingL),
          decoration: BoxDecoration(
            color: AppColors.lightBlueCard,
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Row(
            children: [
              Icon(type.icon, size: 24, color: AppColors.primaryBlue),
              const SizedBox(width: AppSizes.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.paddingS),
                    Text(
                      type.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildVolunteerTypeSelection() {
    return Column(
      children: VolunteerType.values.map((type) {
        return RadioListTile<VolunteerType>(
          title: Text(type.displayName),
          value: type,
          groupValue: _selectedVolunteerType,
          onChanged: (VolunteerType? value) {
            setState(() {
              _selectedVolunteerType = value!;
            });
          },
          activeColor: AppColors.primaryBlue,
          contentPadding: EdgeInsets.zero,
        );
      }).toList(),
    );
  }

  Widget _buildAvailabilitySelection() {
    return Column(
      children: Availability.values.map((availability) {
        return CheckboxListTile(
          title: Text(availability.displayName),
          value: _selectedAvailability.contains(availability),
          onChanged: (bool? value) {
            setState(() {
              if (value == true) {
                _selectedAvailability.add(availability);
              } else {
                _selectedAvailability.remove(availability);
              }
            });
          },
          activeColor: AppColors.primaryBlue,
          contentPadding: EdgeInsets.zero,
        );
      }).toList(),
    );
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedAvailability.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one availability option'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get current user ID from auth bloc
    final authBloc = context.read<AuthBloc>();
    final currentUser = authBloc.state;

    if (currentUser is AuthAuthenticated) {
      final volunteer = VolunteerModel(
        id: '', // Will be set by Firestore
        userId: currentUser.user.id,
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        areaDistrict: _areaController.text.trim(),
        volunteerType: _selectedVolunteerType,
        availability: _selectedAvailability.toList(),
        additionalInformation: _additionalInfoController.text.trim(),
        createdAt: DateTime.now(),
      );

      context.read<VolunteerBloc>().add(
        CreateVolunteerApplicationRequested(volunteer: volunteer),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to submit a volunteer application'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
