import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../config/app_themes.dart';
import '../../../../core/models/volunteer_request_model.dart';
import '../bloc/volunteer_request_bloc.dart';
import '../bloc/volunteer_request_event.dart';
import '../bloc/volunteer_request_state.dart';
import 'volunteer_request_detail_screen.dart';
import 'apply_to_volunteer_request_screen.dart';
import '../../../../l10n/app_localizations.dart';

class VolunteerRequestsScreen extends StatefulWidget {
  const VolunteerRequestsScreen({super.key});

  @override
  State<VolunteerRequestsScreen> createState() =>
      _VolunteerRequestsScreenState();
}

class _VolunteerRequestsScreenState extends State<VolunteerRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  VolunteerRequestType? _selectedType;
  String? _selectedDistrict;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadVolunteerRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadVolunteerRequests() {
    context.read<VolunteerRequestBloc>().add(LoadVolunteerRequestsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          'Volunteer Opportunities',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppThemes.getPrimaryColorForUser(context, isDonor: false),
          unselectedLabelColor: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.6),
          indicatorColor: AppThemes.getPrimaryColorForUser(
            context,
            isDonor: false,
          ),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Teaching'),
            Tab(text: 'Mentoring'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildVolunteerRequestsList(),
          _buildVolunteerRequestsByType(VolunteerRequestType.teaching),
          _buildVolunteerRequestsByType(VolunteerRequestType.mentoring),
        ],
      ),
    );
  }

  Widget _buildVolunteerRequestsList() {
    return BlocBuilder<VolunteerRequestBloc, VolunteerRequestState>(
      builder: (context, state) {
        if (state is VolunteerRequestLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is VolunteerRequestsLoaded) {
          if (state.requests.isEmpty) {
            return _buildEmptyState();
          }
          return _buildRequestsList(state.requests);
        } else if (state is VolunteerRequestFailure) {
          return _buildErrorState(state.message);
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildVolunteerRequestsByType(VolunteerRequestType type) {
    return BlocBuilder<VolunteerRequestBloc, VolunteerRequestState>(
      builder: (context, state) {
        if (state is VolunteerRequestLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is VolunteerRequestsLoaded) {
          final filteredRequests = state.requests
              .where((request) => request.type == type)
              .toList();

          if (filteredRequests.isEmpty) {
            return _buildEmptyState();
          }
          return _buildRequestsList(filteredRequests);
        } else if (state is VolunteerRequestFailure) {
          return _buildErrorState(state.message);
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildRequestsList(List<VolunteerRequestModel> requests) {
    return RefreshIndicator(
      onRefresh: () async {
        _loadVolunteerRequests();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final request = requests[index];
          return _buildRequestCard(request);
        },
      ),
    );
  }

  Widget _buildRequestCard(VolunteerRequestModel request) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  VolunteerRequestDetailScreen(request: request),
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    request.type.icon,
                    color: AppThemes.getPrimaryColorForUser(
                      context,
                      isDonor: false,
                    ),
                    size: 24,
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Expanded(
                    child: Text(
                      request.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingS,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: request.urgency.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppSizes.radiusS),
                    ),
                    child: Text(
                      request.urgency.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: request.urgency.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingS),

              // Description
              Text(
                request.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSizes.paddingM),

              // Details
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    request.location,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingM),
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${request.durationHours}h',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingM),
                  Icon(
                    Icons.people,
                    size: 16,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${request.appliedVolunteerIds.length}/${request.maxVolunteers}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingM),

              // Skills
              if (request.requiredSkills.isNotEmpty) ...[
                Wrap(
                  spacing: AppSizes.paddingS,
                  runSpacing: AppSizes.paddingS,
                  children: request.requiredSkills.take(3).map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingS,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppThemes.getPrimaryColorForUser(
                          context,
                          isDonor: false,
                        ).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                      child: Text(
                        skill,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppThemes.getPrimaryColorForUser(
                            context,
                            isDonor: false,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSizes.paddingM),
              ],

              // Footer
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Posted ${_formatDate(request.createdAt)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              ApplyToVolunteerRequestScreen(request: request),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppThemes.getPrimaryColorForUser(
                        context,
                        isDonor: false,
                      ),
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                      elevation: 0,
                    ),
                    child: Text(AppLocalizations.of(context)!.apply),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.volunteer_activism,
            size: 64,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: AppSizes.paddingL),
          Text(
            'No volunteer requests available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            'Check back later for new opportunities',
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: AppSizes.paddingL),
          ElevatedButton(
            onPressed: _loadVolunteerRequests,
            child: Text(AppLocalizations.of(context)!.refresh),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.5),
          ),
          const SizedBox(height: AppSizes.paddingL),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.paddingL),
          ElevatedButton(
            onPressed: _loadVolunteerRequests,
            child: Text(AppLocalizations.of(context)!.tryAgain),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.filterRequests),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<VolunteerRequestType?>(
              value: _selectedType,
              decoration: InputDecoration(
                labelText: 'Request Type',
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(AppLocalizations.of(context)!.allTypes),
                ),
                ...VolunteerRequestType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.displayName),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedType = value;
                });
              },
            ),
            const SizedBox(height: AppSizes.paddingM),
            TextFormField(
              decoration: InputDecoration(
                labelText: 'District',
                hintText: 'e.g., Colombo',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _selectedDistrict = value.isEmpty ? null : value;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedType = null;
                _selectedDistrict = null;
              });
              Navigator.of(context).pop();
            },
            child: Text(AppLocalizations.of(context)!.clear),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _applyFilters();
            },
            child: Text(AppLocalizations.of(context)!.apply),
          ),
        ],
      ),
    );
  }

  void _applyFilters() {
    if (_selectedType != null) {
      context.read<VolunteerRequestBloc>().add(
        LoadVolunteerRequestsByTypeRequested(type: _selectedType!),
      );
    } else if (_selectedDistrict != null) {
      context.read<VolunteerRequestBloc>().add(
        LoadVolunteerRequestsByDistrictRequested(district: _selectedDistrict!),
      );
    } else {
      _loadVolunteerRequests();
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
