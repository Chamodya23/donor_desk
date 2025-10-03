import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/widgets/image_upload_widget.dart';
import '../../../../core/models/volunteer_request_model.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../volunteer/presentation/bloc/volunteer_request_bloc.dart';
import '../../../volunteer/presentation/bloc/volunteer_request_event.dart';
import '../../../volunteer/presentation/bloc/volunteer_request_state.dart';
import '../../../../l10n/app_localizations.dart';
import 'recipient_dashboard.dart';

class CreateVolunteerRequestScreen extends StatefulWidget {
  const CreateVolunteerRequestScreen({super.key});

  @override
  State<CreateVolunteerRequestScreen> createState() =>
      _CreateVolunteerRequestScreenState();
}

class _CreateVolunteerRequestScreenState
    extends State<CreateVolunteerRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _locationController = TextEditingController();
  final _districtController = TextEditingController();
  final _durationController = TextEditingController();
  final _maxVolunteersController = TextEditingController();
  final _additionalRequirementsController = TextEditingController();
  final _skillsController = TextEditingController();

  List<String> _imageUrls = [];

  VolunteerRequestType _selectedType = VolunteerRequestType.teaching;
  VolunteerRequestUrgency _selectedUrgency = VolunteerRequestUrgency.medium;
  DateTime _preferredStartDate = DateTime.now().add(const Duration(days: 7));
  DateTime _preferredEndDate = DateTime.now().add(const Duration(days: 30));
  List<String> _requiredSkills = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _contactNumberController.dispose();
    _locationController.dispose();
    _districtController.dispose();
    _durationController.dispose();
    _maxVolunteersController.dispose();
    _additionalRequirementsController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VolunteerRequestBloc, VolunteerRequestState>(
      listener: (context, state) {
        if (state is VolunteerRequestCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(
                  context,
                )!.volunteerRequestCreatedSuccessfully,
              ),
              backgroundColor: AppColors.primaryGreen,
              duration: const Duration(seconds: 3),
            ),
          );
          // Clear the form after successful submission
          _clearForm();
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
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.textPrimary,
                size: 20,
              ),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const RecipientDashboard(),
                ),
              ),
            ),
          ),
          title: Text(
            AppLocalizations.of(context)!.requestVolunteers,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            if (authState is! AuthAuthenticated) {
              return Center(
                child: Text(
                  AppLocalizations.of(
                    context,
                  )!.pleaseLogInToCreateVolunteerRequest,
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),

                    // Header Section
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.hopeGreen.withValues(alpha: 0.1),
                            AppColors.hopeGreen.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.hopeGreen.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.hopeGreen.withValues(
                                    alpha: 0.15,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.volunteer_activism_rounded,
                                  size: 24,
                                  color: AppColors.hopeGreen,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.requestVolunteers,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.hopeGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.requestVolunteersDescription,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Request Type Section
                    _buildModernCard(
                      title: AppLocalizations.of(context)!.requestType,
                      icon: Icons.category_outlined,
                      child: _buildRequestTypeSelection(),
                    ),

                    const SizedBox(height: 24),

                    // Basic Information Section
                    _buildModernCard(
                      title: AppLocalizations.of(context)!.basicInformation,
                      icon: Icons.info_outline,
                      child: Column(
                        children: [
                          // Title
                          _buildModernTextField(
                            controller: _titleController,
                            label: AppLocalizations.of(context)!.requestTitle,
                            hint: AppLocalizations.of(
                              context,
                            )!.requestTitleHint,
                            icon: Icons.title,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(
                                  context,
                                )!.pleaseEnterRequestTitle;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Description
                          _buildModernTextField(
                            controller: _descriptionController,
                            label: AppLocalizations.of(context)!.description,
                            hint: AppLocalizations.of(context)!.descriptionHint,
                            icon: Icons.description_outlined,
                            maxLines: 4,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppLocalizations.of(
                                  context,
                                )!.pleaseEnterDescription;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Contact Number
                          _buildModernTextField(
                            controller: _contactNumberController,
                            label: 'Contact Number',
                            hint: 'Enter your contact number',
                            icon: Icons.phone,
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your contact number';
                              }
                              if (value.length < 10) {
                                return 'Please enter a valid contact number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Urgency & Location Section
                    _buildModernCard(
                      title: 'Request Details',
                      icon: Icons.settings_outlined,
                      child: Column(
                        children: [
                          // Urgency
                          _buildModernDropdown<VolunteerRequestUrgency>(
                            value: _selectedUrgency,
                            label: AppLocalizations.of(context)!.urgency,
                            icon: Icons.priority_high,
                            items: VolunteerRequestUrgency.values.map((
                              urgency,
                            ) {
                              return DropdownMenuItem(
                                value: urgency,
                                child: Text(urgency.displayName),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedUrgency = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          // Location
                          _buildModernTextField(
                            controller: _locationController,
                            label: 'Location',
                            hint: 'e.g., Colombo, Western Province',
                            icon: Icons.location_on,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter location';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // District
                          _buildModernTextField(
                            controller: _districtController,
                            label: 'District',
                            hint: 'e.g., Colombo',
                            icon: Icons.map,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter district';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Schedule Section
                    _buildModernCard(
                      title: 'Schedule',
                      icon: Icons.schedule_outlined,
                      child: Column(
                        children: [
                          // Preferred Start Date
                          _buildDatePicker(
                            label: 'Preferred Start Date',
                            value: _preferredStartDate,
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _preferredStartDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365),
                                ),
                              );
                              if (date != null) {
                                setState(() {
                                  _preferredStartDate = date;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 20),

                          // Preferred End Date
                          _buildDatePicker(
                            label: 'Preferred End Date',
                            value: _preferredEndDate,
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _preferredEndDate,
                                firstDate: _preferredStartDate,
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365),
                                ),
                              );
                              if (date != null) {
                                setState(() {
                                  _preferredEndDate = date;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 20),

                          // Duration Hours
                          _buildModernTextField(
                            controller: _durationController,
                            label: 'Total Hours Needed',
                            hint: 'e.g., 20',
                            icon: Icons.access_time,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter duration in hours';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Please enter a valid number';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Requirements Section
                    _buildModernCard(
                      title: 'Requirements',
                      icon: Icons.checklist_outlined,
                      child: Column(
                        children: [
                          // Max Volunteers
                          _buildModernTextField(
                            controller: _maxVolunteersController,
                            label: 'Maximum Volunteers Needed',
                            hint: 'e.g., 3',
                            icon: Icons.people,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter maximum volunteers';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Please enter a valid number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Required Skills
                          _buildModernTextField(
                            controller: _skillsController,
                            label: 'Required Skills (comma separated)',
                            hint: 'e.g., Mathematics, Teaching, Communication',
                            icon: Icons.psychology,
                            onChanged: (value) {
                              setState(() {
                                _requiredSkills = value
                                    .split(',')
                                    .map((skill) => skill.trim())
                                    .where((skill) => skill.isNotEmpty)
                                    .toList();
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          // Additional Requirements
                          _buildModernTextField(
                            controller: _additionalRequirementsController,
                            label: 'Additional Requirements',
                            hint:
                                'Any specific requirements or qualifications...',
                            icon: Icons.add_task,
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Upload Photos Section
                    _buildModernCard(
                      title: 'Upload Photos',
                      icon: Icons.camera_alt_outlined,
                      child: ImageUploadWidget(
                        initialImageUrls: _imageUrls,
                        onImagesChanged: (urls) {
                          setState(() {
                            _imageUrls = urls;
                          });
                        },
                        maxImages: 5,
                        label:
                            'Add photos to your volunteer request (Optional)',
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Submit Button
                    BlocBuilder<VolunteerRequestBloc, VolunteerRequestState>(
                      builder: (context, state) {
                        return Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.hopeGreen,
                                AppColors.primaryGreenLight,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.hopeGreen.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: state is VolunteerRequestLoading
                                ? null
                                : _handleSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: state is VolunteerRequestLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: AppColors.pureWhite,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: AppColors.pureWhite.withValues(
                                            alpha: 0.2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.send_rounded,
                                          color: AppColors.pureWhite,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'Submit Request',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.pureWhite,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Disclaimer
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.trustBlue.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.trustBlue.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.trustBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.info_outline,
                              color: AppColors.trustBlue,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Your volunteer request will be reviewed before being published to volunteers.',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildModernCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.hopeGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: AppColors.hopeGreen),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.hopeGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.hopeGreen, size: 20),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppColors.borderGrey.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppColors.borderGrey.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.hopeGreen, width: 2),
          ),
          filled: true,
          fillColor: AppColors.pureWhite,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
        ),
        validator: validator,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildModernDropdown<T>({
    required T value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.borderGrey.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: DropdownButtonFormField<T>(
          value: value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            labelText: label,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.hopeGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.hopeGreen, size: 20),
            ),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.borderGrey.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.hopeGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.calendar_today,
                color: AppColors.hopeGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${value.day}/${value.month}/${value.year}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: AppColors.textSecondary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestTypeSelection() {
    return Column(
      children: VolunteerRequestType.values.map((type) {
        final isSelected = _selectedType == type;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.hopeGreen.withValues(alpha: 0.05)
                : AppColors.unselectedGrey.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? AppColors.hopeGreen.withValues(alpha: 0.3)
                  : AppColors.borderGrey.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.hopeGreen.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  _selectedType = type;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.hopeGreen.withValues(alpha: 0.15)
                            : AppColors.hopeGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        type.icon,
                        color: isSelected
                            ? AppColors.hopeGreen
                            : AppColors.hopeGreen.withValues(alpha: 0.7),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type.displayName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.hopeGreen
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            type.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.hopeGreen
                              : AppColors.borderGrey,
                          width: 2,
                        ),
                        color: isSelected
                            ? AppColors.hopeGreen
                            : Colors.transparent,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              color: AppColors.pureWhite,
                              size: 12,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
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

    final request = VolunteerRequestModel(
      id: '', // Will be set by Firestore
      recipientId: authState.user.id,
      recipientName: authState.user.name,
      recipientEmail: authState.user.email,
      recipientPhone: _contactNumberController.text.trim().isNotEmpty
          ? _contactNumberController.text.trim()
          : (authState.user.phoneNumber ?? ''),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _selectedType,
      urgency: _selectedUrgency,
      location: _locationController.text.trim(),
      district: _districtController.text.trim(),
      preferredStartDate: _preferredStartDate,
      preferredEndDate: _preferredEndDate,
      durationHours: int.parse(_durationController.text.trim()),
      maxVolunteers: int.parse(_maxVolunteersController.text.trim()),
      requiredSkills: _requiredSkills,
      imageUrls: _imageUrls,
      additionalRequirements: _additionalRequirementsController.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    context.read<VolunteerRequestBloc>().add(
      CreateVolunteerRequestRequested(request: request),
    );
  }

  void _clearForm() {
    _titleController.clear();
    _descriptionController.clear();
    _locationController.clear();
    _districtController.clear();
    _durationController.clear();
    _maxVolunteersController.clear();
    _contactNumberController.clear();
    _additionalRequirementsController.clear();
    _skillsController.clear();

    setState(() {
      _selectedType = VolunteerRequestType.teaching;
      _selectedUrgency = VolunteerRequestUrgency.medium;
      _preferredStartDate = DateTime.now().add(const Duration(days: 7));
      _preferredEndDate = DateTime.now().add(const Duration(days: 30));
      _requiredSkills.clear();
      _imageUrls.clear();
    });

    _formKey.currentState?.reset();
  }
}
