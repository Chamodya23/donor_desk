import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/request_model.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../requests/presentation/bloc/request_bloc.dart';
import '../../../requests/presentation/bloc/request_event.dart';
import '../../../requests/presentation/bloc/request_state.dart';
import 'create_request_screen.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTabIndex = 1; // Start with Active tab selected

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });
    _tabController.index = 1; // Set initial tab to Active
    _loadRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadRequests() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<RequestBloc>().add(
        LoadRecipientRequestsRequested(userId: authState.user.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthAuthenticated) {
          return const Center(
            child: Text('Please log in to view your requests'),
          );
        }

        return BlocListener<RequestBloc, RequestState>(
          listener: (context, state) {
            if (state is RequestCreated) {
              // Refresh the requests list after creating a new request
              _loadRequests();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Request created successfully!'),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.backgroundGrey,
            appBar: AppBar(
              backgroundColor: AppColors.white,
              elevation: 0,
              title: const Text(
                'My Requests',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              centerTitle: true,
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primaryGreen,
                labelColor: AppColors.primaryGreen,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                ),
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Active'),
                  Tab(text: 'Pending'),
                  Tab(text: 'Completed'),
                ],
              ),
            ),
            body: Column(
              children: [
                // Create New Request Button
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.paddingL),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CreateRequestScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text(
                      'Create New Request',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.paddingM,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),

                // Requests List
                Expanded(
                  child: BlocBuilder<RequestBloc, RequestState>(
                    builder: (context, requestState) {
                      if (requestState is RequestLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryGreen,
                          ),
                        );
                      }

                      if (requestState is RequestsLoaded) {
                        final filteredRequests = _filterRequestsByTab(
                          requestState.requests,
                          _selectedTabIndex,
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
                                const Text(
                                  'No requests found',
                                  style: TextStyle(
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
                            return _buildRequestCard(request);
                          },
                        );
                      }

                      return const Center(
                        child: Text(
                          'No requests available',
                          style: TextStyle(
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
      },
    );
  }

  List<RequestModel> _filterRequestsByTab(
    List<RequestModel> requests,
    int tabIndex,
  ) {
    switch (tabIndex) {
      case 0: // All
        return requests;
      case 1: // Active
        return requests
            .where(
              (request) =>
                  request.status == RequestStatus.approved ||
                  request.status == RequestStatus.pending,
            )
            .toList();
      case 2: // Pending
        return requests
            .where((request) => request.status == RequestStatus.pending)
            .toList();
      case 3: // Completed
        return requests
            .where((request) => request.status == RequestStatus.completed)
            .toList();
      default:
        return requests;
    }
  }

  Widget _buildRequestCard(RequestModel request) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Request Title and Category
          Row(
            children: [
              Expanded(
                child: Text(
                  request.title,
                  style: const TextStyle(
                    fontSize: 16,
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
                  color: _getCategoryColor(
                    request.category,
                  ).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  _getCategoryDisplayName(request.category),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getCategoryColor(request.category),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Qty: ${request.quantity}',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.paddingM),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingS,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: _getStatusColor(request.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
            ),
            child: Text(
              _getStatusDisplayName(request.status),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _getStatusColor(request.status),
              ),
            ),
          ),

          // Progress Section
          if (request.status == RequestStatus.approved) ...[
            const SizedBox(height: AppSizes.paddingM),
            Text(
              'Donations in progress ${request.receivedQuantity}/${request.quantity} received',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: request.quantity > 0
                  ? request.receivedQuantity / request.quantity
                  : 0,
              backgroundColor: AppColors.backgroundGrey,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryGreen,
              ),
            ),
          ],
        ],
      ),
    );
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

  Color _getCategoryColor(RequestCategory category) {
    switch (category) {
      case RequestCategory.books:
        return AppColors.primaryBlue;
      case RequestCategory.uniforms:
        return AppColors.primaryGreen;
      case RequestCategory.ict:
        return AppColors.primaryPurple;
      case RequestCategory.sports:
        return AppColors.primaryOrange;
      case RequestCategory.furniture:
        return AppColors.primaryBrown;
      case RequestCategory.specialNeeds:
        return AppColors.primaryPink;
      case RequestCategory.other:
        return AppColors.textSecondary;
    }
  }

  String _getStatusDisplayName(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return 'PENDING';
      case RequestStatus.approved:
        return 'APPROVED';
      case RequestStatus.rejected:
        return 'REJECTED';
      case RequestStatus.completed:
        return 'COMPLETED';
      case RequestStatus.cancelled:
        return 'CANCELLED';
    }
  }

  Color _getStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return AppColors.warningOrange;
      case RequestStatus.approved:
        return AppColors.primaryGreen;
      case RequestStatus.rejected:
        return AppColors.errorRed;
      case RequestStatus.completed:
        return AppColors.primaryBlue;
      case RequestStatus.cancelled:
        return AppColors.textSecondary;
    }
  }
}
