import 'dart:async';
import 'package:donor_desk/features/requests/presentation/screens/donor_requests_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/request_model.dart';
import '../../../requests/presentation/bloc/request_bloc.dart';
import '../../../requests/presentation/bloc/request_event.dart';
import '../../../requests/presentation/bloc/request_state.dart';
import '../widgets/featured_need_card.dart';
import '../../../../l10n/app_localizations.dart';

class DonorRequestsScreen extends StatefulWidget {
  const DonorRequestsScreen({super.key});

  @override
  State<DonorRequestsScreen> createState() => _DonorRequestsScreenState();
}

class _DonorRequestsScreenState extends State<DonorRequestsScreen> {
  String _selectedFilter = 'All';
  List<String> _filters = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeFilters();
  }

  void _initializeFilters() {
    _filters = [
      AppLocalizations.of(context)!.all,
      AppLocalizations.of(context)!.highUrgency,
      AppLocalizations.of(context)!.medium,
    ];
  }

  void _loadRequests() {
    context.read<RequestBloc>().add(const LoadAllRequestsRequested());
  }

  void _navigateToRequestDetail(String requestId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            RequestDetailScreen(requestId: requestId, isDonorView: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.paddingL),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryBlue, AppColors.primaryBlueDark],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.browseRequests,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingM),
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        _debounceTimer?.cancel();
                        _debounceTimer = Timer(
                          const Duration(milliseconds: 500),
                          () {
                            setState(() {
                              _searchQuery = value.toLowerCase();
                            });
                          },
                        );
                      },
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.searchForNeeds,
                        border: InputBorder.none,
                        icon: const Icon(
                          Icons.search,
                          color: AppColors.textSecondary,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _debounceTimer?.cancel();
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                                icon: const Icon(
                                  Icons.clear,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Filters Section
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              color: AppColors.white,
              child: Column(
                children: [
                  // Filter Buttons
                  Row(
                    children: _filters.map((filter) {
                      bool isSelected = _selectedFilter == filter;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedFilter = filter;
                            });
                            // Trigger rebuild of the requests list with new filter
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryBlue
                                  : AppColors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryBlue
                                    : AppColors.borderGrey,
                              ),
                            ),
                            child: Text(
                              filter,
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.textSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: AppSizes.paddingM),

                  // Results Count and Filter Icon
                  BlocBuilder<RequestBloc, RequestState>(
                    builder: (context, requestState) {
                      int requestCount = 0;
                      if (requestState is RequestsLoaded) {
                        final filteredRequests = _filterRequests(
                          requestState.requests,
                        );
                        requestCount = filteredRequests.length;
                      }

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(
                              context,
                            )!.requestsFound(requestCount),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              // Show filter options
                            },
                            icon: const Icon(
                              Icons.filter_list,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            // Requests List
            Expanded(
              child: BlocBuilder<RequestBloc, RequestState>(
                builder: (context, requestState) {
                  if (requestState is RequestLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryBlue,
                      ),
                    );
                  }

                  if (requestState is RequestsLoaded) {
                    final filteredRequests = _filterRequests(
                      requestState.requests,
                    );

                    if (filteredRequests.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 64,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            const SizedBox(height: AppSizes.paddingM),
                            Text(
                              AppLocalizations.of(context)!.noRequestsFound,
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(AppSizes.paddingL),
                      itemCount: filteredRequests.length,
                      itemBuilder: (context, index) {
                        final request = filteredRequests[index];
                        return Column(
                          children: [
                            FeaturedNeedCard(
                              title: request.title,
                              school: _getUserDisplayName(request.userId),
                              location: request.location,
                              category: _getCategoryDisplayName(
                                request.category,
                              ),
                              quantity: request.quantity,
                              donors: request.donorCount,
                              urgency: _getUrgencyDisplayName(request.urgency),
                              imageUrl: request.imageUrls.isNotEmpty
                                  ? request.imageUrls.first
                                  : 'assets/images/placeholder.jpg',
                              status: _getStatusDisplayName(request.status),
                              requestId: request.id,
                              recipientId: request.userId,
                              recipientName: _getUserDisplayName(
                                request.userId,
                              ),
                              onTap: () => _navigateToRequestDetail(request.id),
                            ),
                            if (index < filteredRequests.length - 1)
                              const SizedBox(height: AppSizes.paddingM),
                          ],
                        );
                      },
                    );
                  }

                  return Center(
                    child: Text(
                      AppLocalizations.of(context)!.noRequestsAvailable,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<RequestModel> _filterRequests(List<RequestModel> requests) {
    // First, filter out completed and cancelled requests (auto-removal)
    final activeRequests = requests
        .where(
          (request) =>
              request.status != RequestStatus.completed &&
              request.status != RequestStatus.cancelled,
        )
        .toList();

    // Apply search filter if there's a search query
    List<RequestModel> searchFilteredRequests = activeRequests;
    if (_searchQuery.isNotEmpty) {
      searchFilteredRequests = activeRequests.where((request) {
        return request.title.toLowerCase().contains(_searchQuery) ||
            request.description.toLowerCase().contains(_searchQuery) ||
            _getCategoryDisplayName(
              request.category,
            ).toLowerCase().contains(_searchQuery) ||
            request.location.toLowerCase().contains(_searchQuery) ||
            _getUserDisplayName(
              request.userId,
            ).toLowerCase().contains(_searchQuery);
      }).toList();
    }

    // Then apply the selected urgency filter
    switch (_selectedFilter) {
      case 'High Urgency':
        return searchFilteredRequests
            .where(
              (request) =>
                  (request.urgency == RequestUrgency.high ||
                      request.urgency == RequestUrgency.critical) &&
                  (request.status == RequestStatus.pending ||
                      request.status == RequestStatus.approved),
            )
            .toList();
      case 'Medium':
        return searchFilteredRequests
            .where(
              (request) =>
                  request.urgency == RequestUrgency.medium &&
                  (request.status == RequestStatus.pending ||
                      request.status == RequestStatus.approved),
            )
            .toList();
      default:
        return searchFilteredRequests
            .where(
              (request) =>
                  request.status == RequestStatus.pending ||
                  request.status == RequestStatus.approved,
            )
            .toList();
    }
  }

  String _getUserDisplayName(String userId) {
    // For now, return a placeholder. In a real app, you'd fetch user details
    // You can implement user details fetching here if needed
    return 'School/Institution';
  }

  String _getCategoryDisplayName(RequestCategory category) {
    switch (category) {
      case RequestCategory.books:
        return 'Books';
      case RequestCategory.uniforms:
        return 'Uniforms';
      case RequestCategory.ict:
        return 'ICT';
      case RequestCategory.sports:
        return 'Sports';
      case RequestCategory.furniture:
        return 'Furniture';
      case RequestCategory.specialNeeds:
        return 'Special Needs';
      case RequestCategory.other:
        return 'Other';
    }
  }

  String _getUrgencyDisplayName(RequestUrgency urgency) {
    switch (urgency) {
      case RequestUrgency.low:
        return 'Low';
      case RequestUrgency.medium:
        return 'Medium';
      case RequestUrgency.high:
        return 'High';
      case RequestUrgency.critical:
        return 'Critical';
    }
  }

  String _getStatusDisplayName(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return 'pending';
      case RequestStatus.approved:
        return 'approved';
      case RequestStatus.rejected:
        return 'rejected';
      case RequestStatus.completed:
        return 'completed';
      case RequestStatus.cancelled:
        return 'cancelled';
    }
  }
}
