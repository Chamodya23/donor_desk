import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/models/location_model.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';

class LocationPickerWidget extends StatefulWidget {
  final Function(LocationModel) onLocationSelected;
  final LocationModel? initialLocation;
  final String? title;

  const LocationPickerWidget({
    super.key,
    required this.onLocationSelected,
    this.initialLocation,
    this.title,
  });

  @override
  State<LocationPickerWidget> createState() => _LocationPickerWidgetState();
}

class _LocationPickerWidgetState extends State<LocationPickerWidget> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  final _provinceController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _landmarkController = TextEditingController();

  LocationType _selectedType = LocationType.home;
  bool _isDefault = false;
  bool _isLoading = false;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    if (widget.initialLocation != null) {
      _populateFields(widget.initialLocation!);
    }
  }

  void _populateFields(LocationModel location) {
    _addressController.text = location.address;
    _cityController.text = location.city;
    _districtController.text = location.district;
    _provinceController.text = location.province;
    _postalCodeController.text = location.postalCode ?? '';
    _landmarkController.text = location.landmark ?? '';
    _selectedType = location.type;
    _isDefault = location.isDefault;
    _latitude = location.latitude;
    _longitude = location.longitude;
  }

  @override
  void dispose() {
    _addressController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _provinceController.dispose();
    _postalCodeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showErrorDialog(
          'Location services are disabled. Please enable them in your device settings.',
        );
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showErrorDialog(
            'Location permissions are denied. Please enable them in your device settings.',
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showErrorDialog(
          'Location permissions are permanently denied. Please enable them in your device settings.',
        );
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      // Get address from coordinates
      await _getAddressFromCoordinates(position.latitude, position.longitude);
    } catch (e) {
      _showErrorDialog('Failed to get current location: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _addressController.text =
              '${place.street ?? ''} ${place.subThoroughfare ?? ''}'.trim();
          _cityController.text =
              place.locality ?? place.subAdministrativeArea ?? '';
          _districtController.text =
              place.subAdministrativeArea ?? place.administrativeArea ?? '';
          _provinceController.text = place.administrativeArea ?? '';
          _postalCodeController.text = place.postalCode ?? '';
        });
      }
    } catch (e) {
      print('Error getting address: $e');
    }
  }

  Future<void> _getCoordinatesFromAddress() async {
    if (_addressController.text.isEmpty || _cityController.text.isEmpty) {
      _showErrorDialog(
        'Please enter at least address and city to get coordinates.',
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String fullAddress =
          '${_addressController.text}, ${_cityController.text}, ${_provinceController.text}';
      List<Location> locations = await locationFromAddress(fullAddress);

      if (locations.isNotEmpty) {
        Location location = locations.first;
        setState(() {
          _latitude = location.latitude;
          _longitude = location.longitude;
        });
      } else {
        _showErrorDialog('Could not find coordinates for the entered address.');
      }
    } catch (e) {
      _showErrorDialog('Failed to get coordinates: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _saveLocation() {
    if (!_formKey.currentState!.validate()) return;

    if (_latitude == null || _longitude == null) {
      _showErrorDialog('Please get coordinates for your location first.');
      return;
    }

    final location = LocationModel(
      id:
          widget.initialLocation?.id ??
          'loc_${DateTime.now().millisecondsSinceEpoch}',
      userId: '', // Will be set by the calling widget
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      district: _districtController.text.trim(),
      province: _provinceController.text.trim(),
      latitude: _latitude!,
      longitude: _longitude!,
      postalCode: _postalCodeController.text.trim().isEmpty
          ? null
          : _postalCodeController.text.trim(),
      landmark: _landmarkController.text.trim().isEmpty
          ? null
          : _landmarkController.text.trim(),
      type: _selectedType,
      isDefault: _isDefault,
      createdAt: widget.initialLocation?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    widget.onLocationSelected(location);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'Add Location'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _saveLocation,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location Type Selection
                    _buildLocationTypeSelector(),
                    const SizedBox(height: AppSizes.paddingM),

                    // Default Location Toggle
                    _buildDefaultToggle(),
                    const SizedBox(height: AppSizes.paddingM),

                    // Address Fields
                    _buildAddressFields(),
                    const SizedBox(height: AppSizes.paddingM),

                    // Location Buttons
                    _buildLocationButtons(),
                    const SizedBox(height: AppSizes.paddingM),

                    // Coordinates Display
                    if (_latitude != null && _longitude != null)
                      _buildCoordinatesDisplay(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLocationTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Location Type',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.paddingS),
        Wrap(
          spacing: AppSizes.paddingS,
          children: LocationType.values.map((type) {
            return ChoiceChip(
              label: Text(type.displayName),
              selected: _selectedType == type,
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedType = type);
                }
              },
              selectedColor: AppColors.primaryBlue.withOpacity(0.3),
              checkmarkColor: AppColors.primaryBlue,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDefaultToggle() {
    return Row(
      children: [
        Checkbox(
          value: _isDefault,
          onChanged: (value) => setState(() => _isDefault = value ?? false),
          activeColor: AppColors.primaryBlue,
        ),
        const Expanded(
          child: Text(
            'Set as default location',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildAddressFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Address Details',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.paddingS),

        // Address
        TextFormField(
          controller: _addressController,
          decoration: const InputDecoration(
            labelText: 'Address *',
            hintText: 'Enter street address',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Address is required';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSizes.paddingS),

        // City
        TextFormField(
          controller: _cityController,
          decoration: const InputDecoration(
            labelText: 'City *',
            hintText: 'Enter city',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'City is required';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSizes.paddingS),

        // District
        TextFormField(
          controller: _districtController,
          decoration: const InputDecoration(
            labelText: 'District *',
            hintText: 'Enter district',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'District is required';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSizes.paddingS),

        // Province
        TextFormField(
          controller: _provinceController,
          decoration: const InputDecoration(
            labelText: 'Province *',
            hintText: 'Enter province',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Province is required';
            }
            return null;
          },
        ),
        const SizedBox(height: AppSizes.paddingS),

        // Postal Code
        TextFormField(
          controller: _postalCodeController,
          decoration: const InputDecoration(
            labelText: 'Postal Code',
            hintText: 'Enter postal code (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: AppSizes.paddingS),

        // Landmark
        TextFormField(
          controller: _landmarkController,
          decoration: const InputDecoration(
            labelText: 'Landmark',
            hintText: 'Enter nearby landmark (optional)',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Get Coordinates',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.paddingS),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _getCurrentLocation,
                icon: const Icon(Icons.my_location),
                label: const Text('Current Location'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.paddingS),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _getCoordinatesFromAddress,
                icon: const Icon(Icons.search),
                label: const Text('From Address'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCoordinatesDisplay() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Coordinates',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text('Latitude: ${_latitude!.toStringAsFixed(6)}'),
          Text('Longitude: ${_longitude!.toStringAsFixed(6)}'),
        ],
      ),
    );
  }
}
