import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/models/location_model.dart';
import '../../../../core/services/location_matching_service.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../bloc/location_matching_bloc.dart';
import '../bloc/location_matching_event.dart';
import '../bloc/location_matching_state.dart';
import 'location_suggestion_card.dart';

class LocationBasedSuggestionsScreen extends StatefulWidget {
  final String userId;
  final LocationModel userLocation;
  final double? maxDistanceKm;
  final int? limit;

  const LocationBasedSuggestionsScreen({
    super.key,
    required this.userId,
    required this.userLocation,
    this.maxDistanceKm,
    this.limit,
  });

  @override
  State<LocationBasedSuggestionsScreen> createState() =>
      _LocationBasedSuggestionsScreenState();
}

class _LocationBasedSuggestionsScreenState
    extends State<LocationBasedSuggestionsScreen> {
  double _currentMaxDistance = 50.0;

  @override
  void initState() {
    super.initState();
    _currentMaxDistance = widget.maxDistanceKm ?? 50.0;
    _loadSuggestions();
  }

  void _loadSuggestions() {
    context.read<LocationMatchingBloc>().add(
      GetLocationSuggestions(
        userId: widget.userId,
        userLocation: widget.userLocation,
        maxDistanceKm: _currentMaxDistance,
        limit: widget.limit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location-Based Suggestions'),
        actions: [
          IconButton(
            onPressed: _loadSuggestions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: BlocBuilder<LocationMatchingBloc, LocationMatchingState>(
              builder: (context, state) {
                if (state is LocationMatchingLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is LocationMatchingError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 64, color: AppColors.errorRed),
                        const SizedBox(height: 16),
                        Text(
                          'Error: ${state.message}',
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadSuggestions,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is LocationMatchingEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off,
                          size: 64,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No Suggestions Found',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.message,
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _showDistanceDialog,
                          child: const Text('Adjust Distance'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is LocationSuggestionsLoaded) {
                  return _buildSuggestionsList(state.suggestions);
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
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
                Icons.tune,
                size: 20,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
              const SizedBox(width: AppSizes.paddingS),
              Text(
                'Search Radius: ${_currentMaxDistance.toStringAsFixed(0)} km',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _showDistanceDialog,
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Change'),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingS),
          Slider(
            value: _currentMaxDistance,
            min: 5.0,
            max: 200.0,
            divisions: 39,
            label: '${_currentMaxDistance.toStringAsFixed(0)} km',
            onChanged: (value) {
              setState(() {
                _currentMaxDistance = value;
              });
            },
            onChangeEnd: (value) {
              _loadSuggestions();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsList(List<LocationSuggestion> suggestions) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingS),
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return LocationSuggestionCard(
          suggestion: suggestion,
          onTap: () => _onSuggestionTap(suggestion),
          onAccept: () => _onSuggestionAccept(suggestion),
          onReject: () => _onSuggestionReject(suggestion),
        );
      },
    );
  }

  void _showDistanceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Search Radius'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Search within ${_currentMaxDistance.toStringAsFixed(0)} km',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSizes.paddingM),
            Slider(
              value: _currentMaxDistance,
              min: 5.0,
              max: 200.0,
              divisions: 39,
              label: '${_currentMaxDistance.toStringAsFixed(0)} km',
              onChanged: (value) {
                setState(() {
                  _currentMaxDistance = value;
                });
              },
            ),
            const SizedBox(height: AppSizes.paddingS),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildQuickDistanceButton(10, '10 km'),
                _buildQuickDistanceButton(25, '25 km'),
                _buildQuickDistanceButton(50, '50 km'),
                _buildQuickDistanceButton(100, '100 km'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _loadSuggestions();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickDistanceButton(double distance, String label) {
    return TextButton(
      onPressed: () {
        setState(() {
          _currentMaxDistance = distance;
        });
      },
      style: TextButton.styleFrom(
        backgroundColor: _currentMaxDistance == distance
            ? AppColors.primaryBlue.withOpacity(0.1)
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _currentMaxDistance == distance ? AppColors.primaryBlue : null,
          fontSize: 12,
        ),
      ),
    );
  }

  void _onSuggestionTap(LocationSuggestion suggestion) {
    // Navigate to request details or donor profile based on suggestion type
    switch (suggestion.type) {
      case SuggestionType.nearbyRequest:
        if (suggestion.requestId != null) {
          // Navigate to request details
          // Navigator.push(context, MaterialPageRoute(
          //   builder: (context) => RequestDetailScreen(requestId: suggestion.requestId!),
          // ));
        }
        break;
      case SuggestionType.nearbyDonor:
        // Navigate to donor profile or contact
        break;
      case SuggestionType.urgentRequest:
        if (suggestion.requestId != null) {
          // Navigate to urgent request details
          // Navigator.push(context, MaterialPageRoute(
          //   builder: (context) => RequestDetailScreen(requestId: suggestion.requestId!),
          // ));
        }
        break;
    }
  }

  void _onSuggestionAccept(LocationSuggestion suggestion) {
    // Handle suggestion acceptance
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Accepted suggestion: ${suggestion.title}'),
        backgroundColor: AppColors.hopeGreen,
      ),
    );
  }

  void _onSuggestionReject(LocationSuggestion suggestion) {
    // Handle suggestion rejection
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rejected suggestion: ${suggestion.title}'),
        backgroundColor: AppColors.errorRed,
      ),
    );
  }
}

/// Compact suggestions widget for embedding in other screens
class CompactLocationSuggestionsWidget extends StatelessWidget {
  final String userId;
  final LocationModel userLocation;
  final double? maxDistanceKm;
  final int? limit;
  final VoidCallback? onViewAll;

  const CompactLocationSuggestionsWidget({
    super.key,
    required this.userId,
    required this.userLocation,
    this.maxDistanceKm,
    this.limit = 3,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          LocationMatchingBloc(
            locationRepository: context.read(),
            requestRepository: context.read(),
            donationRepository: context.read(),
          )..add(
            GetLocationSuggestions(
              userId: userId,
              userLocation: userLocation,
              maxDistanceKm: maxDistanceKm,
              limit: limit,
            ),
          ),
      child: BlocBuilder<LocationMatchingBloc, LocationMatchingState>(
        builder: (context, state) {
          if (state is LocationMatchingLoading) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSizes.paddingL),
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (state is LocationMatchingError) {
            return Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Text(
                'Failed to load suggestions: ${state.message}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.errorRed),
              ),
            );
          }

          if (state is LocationMatchingEmpty) {
            return Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Text(
                'No nearby suggestions found',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
              ),
            );
          }

          if (state is LocationSuggestionsLoaded) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingM,
                    vertical: AppSizes.paddingS,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 20,
                        color: AppColors.primaryBlue,
                      ),
                      const SizedBox(width: AppSizes.paddingS),
                      Text(
                        'Nearby Suggestions',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      if (onViewAll != null)
                        TextButton(
                          onPressed: onViewAll,
                          child: const Text('View All'),
                        ),
                    ],
                  ),
                ),
                ...state.suggestions.map(
                  (suggestion) => CompactLocationSuggestionCard(
                    suggestion: suggestion,
                    onTap: () => _onSuggestionTap(context, suggestion),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _onSuggestionTap(BuildContext context, LocationSuggestion suggestion) {
    // Handle suggestion tap
    switch (suggestion.type) {
      case SuggestionType.nearbyRequest:
      case SuggestionType.urgentRequest:
        if (suggestion.requestId != null) {
          // Navigate to request details
          // Navigator.push(context, MaterialPageRoute(
          //   builder: (context) => RequestDetailScreen(requestId: suggestion.requestId!),
          // ));
        }
        break;
      case SuggestionType.nearbyDonor:
        // Navigate to donor profile
        break;
    }
  }
}
