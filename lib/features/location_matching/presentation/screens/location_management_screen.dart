import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/models/location_model.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../bloc/location_matching_bloc.dart';
import '../bloc/location_matching_event.dart';
import '../bloc/location_matching_state.dart';
import '../widgets/location_picker_widget.dart';

class LocationManagementScreen extends StatefulWidget {
  final String userId;

  const LocationManagementScreen({super.key, required this.userId});

  @override
  State<LocationManagementScreen> createState() =>
      _LocationManagementScreenState();
}

class _LocationManagementScreenState extends State<LocationManagementScreen> {
  @override
  void initState() {
    super.initState();
    _loadUserLocations();
  }

  void _loadUserLocations() {
    context.read<LocationMatchingBloc>().add(
      GetUserLocations(userId: widget.userId),
    );
  }

  void _addNewLocation() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LocationPickerWidget(
          title: 'Add New Location',
          onLocationSelected: (location) {
            // Set the userId for the location
            final locationWithUserId = location.copyWith(userId: widget.userId);

            context.read<LocationMatchingBloc>().add(
              CreateLocation(location: locationWithUserId),
            );

            Navigator.of(context).pop();
            _loadUserLocations();
          },
        ),
      ),
    );
  }

  void _editLocation(LocationModel location) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LocationPickerWidget(
          title: 'Edit Location',
          initialLocation: location,
          onLocationSelected: (updatedLocation) {
            final locationWithUserId = updatedLocation.copyWith(
              userId: widget.userId,
            );

            context.read<LocationMatchingBloc>().add(
              UpdateLocation(location: locationWithUserId),
            );

            Navigator.of(context).pop();
            _loadUserLocations();
          },
        ),
      ),
    );
  }

  void _deleteLocation(String locationId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Location'),
        content: const Text('Are you sure you want to delete this location?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<LocationMatchingBloc>().add(
                DeleteLocation(locationId: locationId),
              );
              Navigator.of(context).pop();
              _loadUserLocations();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _setDefaultLocation(String locationId) {
    context.read<LocationMatchingBloc>().add(
      SetDefaultLocation(userId: widget.userId, locationId: locationId),
    );
    _loadUserLocations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Locations'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadUserLocations,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocConsumer<LocationMatchingBloc, LocationMatchingState>(
        listener: (context, state) {
          if (state is LocationMatchingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.message}'),
                backgroundColor: AppColors.errorRed,
              ),
            );
          } else if (state is LocationCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location added successfully!'),
                backgroundColor: AppColors.hopeGreen,
              ),
            );
          } else if (state is LocationUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location updated successfully!'),
                backgroundColor: AppColors.hopeGreen,
              ),
            );
          } else if (state is LocationDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location deleted successfully!'),
                backgroundColor: AppColors.hopeGreen,
              ),
            );
          } else if (state is DefaultLocationSet) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Default location updated!'),
                backgroundColor: AppColors.hopeGreen,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is LocationMatchingLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is LocationMatchingError) {
            return _buildErrorState(state.message);
          } else if (state is UserLocationsLoaded) {
            return _buildLocationsList(state.locations, state.defaultLocation);
          } else if (state is LocationDataRefreshed) {
            return _buildLocationsList(state.locations, state.defaultLocation);
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewLocation,
        icon: const Icon(Icons.add_location),
        label: const Text('Add Location'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: AppColors.errorRed),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            'Error loading locations',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.paddingM),
          ElevatedButton(
            onPressed: _loadUserLocations,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationsList(
    List<LocationModel> locations,
    LocationModel? defaultLocation,
  ) {
    if (locations.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        // Default Location Card
        if (defaultLocation != null) ...[
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            child: _buildLocationCard(defaultLocation, isDefault: true),
          ),
          const Divider(),
        ],

        // Other Locations
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            itemCount: locations
                .where((loc) => loc.id != defaultLocation?.id)
                .length,
            itemBuilder: (context, index) {
              final location = locations
                  .where((loc) => loc.id != defaultLocation?.id)
                  .toList()[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.paddingM),
                child: _buildLocationCard(location, isDefault: false),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            'No Locations Added',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            'Add your first location to enable location-based matching',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.paddingM),
          ElevatedButton.icon(
            onPressed: _addNewLocation,
            icon: const Icon(Icons.add_location),
            label: const Text('Add Location'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(LocationModel location, {required bool isDefault}) {
    return Card(
      elevation: isDefault ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        side: BorderSide(
          color: isDefault ? AppColors.primaryBlue : AppColors.borderGrey,
          width: isDefault ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  _getLocationTypeIcon(location.type),
                  color: isDefault
                      ? AppColors.primaryBlue
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: AppSizes.paddingS),
                Expanded(
                  child: Text(
                    location.type.displayName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDefault
                          ? AppColors.primaryBlue
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingS,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                    ),
                    child: const Text(
                      'DEFAULT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingS),

            // Address
            Text(
              location.address,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),

            // City, District, Province
            Text(
              '${location.city}, ${location.district}, ${location.province}',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),

            // Coordinates
            Text(
              '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontFamily: 'monospace',
              ),
            ),

            // Landmark
            if (location.landmark != null && location.landmark!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Near: ${location.landmark}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],

            const SizedBox(height: AppSizes.paddingM),

            // Action Buttons
            Row(
              children: [
                if (!isDefault)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _setDefaultLocation(location.id),
                      icon: const Icon(Icons.star_outline, size: 16),
                      label: const Text('Set Default'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryBlue,
                        side: const BorderSide(color: AppColors.primaryBlue),
                      ),
                    ),
                  ),
                if (!isDefault) const SizedBox(width: AppSizes.paddingS),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editLocation(location),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: const BorderSide(color: AppColors.primaryGreen),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingS),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _deleteLocation(location.id),
                    icon: const Icon(Icons.delete, size: 16),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.errorRed,
                      side: const BorderSide(color: AppColors.errorRed),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getLocationTypeIcon(LocationType type) {
    switch (type) {
      case LocationType.home:
        return Icons.home;
      case LocationType.work:
        return Icons.work;
      case LocationType.school:
        return Icons.school;
      case LocationType.organization:
        return Icons.business;
      case LocationType.other:
        return Icons.location_on;
    }
  }
}
