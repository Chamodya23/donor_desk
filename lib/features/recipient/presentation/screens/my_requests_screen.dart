import 'package:donor_desk/features/requests/presentation/screens/donor_requests_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../requests/presentation/bloc/request_bloc.dart';
import '../../../requests/presentation/bloc/request_event.dart';
import '../../../requests/presentation/bloc/request_state.dart';
// import '../../../requests/presentation/screens/request_detail_screen.dart';
import '../../../donations/presentation/bloc/donation_bloc.dart';
import '../../../donations/presentation/bloc/donation_event.dart';
import '../../../donations/presentation/bloc/donation_state.dart';
import '../../../donations/presentation/bloc/donation_completion_bloc.dart';
import '../../../donations/presentation/bloc/donation_completion_event.dart';
import '../../../donations/presentation/bloc/donation_completion_state.dart';
import 'create_request_screen.dart';
import 'request_donation_details_screen.dart';
import '../widgets/pending_donations_widget.dart';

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
    _tabController = TabController(
      length: 5,
      vsync: this,
    ); // Added Donations tab
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });
    _tabController.index = 1; // Set initial tab to Active
    _loadData();
    _startRealTimeUpdates();
  }

  @override
  void dispose() {
    _tabController.dispose();
    // Stop real-time updates when screen is disposed
    context.read<DonationCompletionBloc>().add(StopRealTimeUpdates());
    super.dispose();
  }

  void _startRealTimeUpdates() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      // Start real-time updates for recipient
      context.read<DonationCompletionBloc>().add(
        StartRealTimeUpdates(userId: authState.user.id, isDonor: false),
      );
    }
  }

  void _loadData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      // Load requests
      context.read<RequestBloc>().add(
        LoadRecipientRequestsRequested(userId: authState.user.id),
      );

      // Load donations for this recipient
      context.read<DonationBloc>().add(
        LoadRecipientDonationsRequested(recipientId: authState.user.id),
      );
    }
  }

  void _navigateToRequestDetail(String requestId) {
    // Find the request to check its status
    final requestState = context.read<RequestBloc>().state;
    if (requestState is RequestsLoaded) {
      final request = requestState.requests.firstWhere(
        (req) => req.id == requestId,
        orElse: () => throw Exception('Request not found'),
      );

      // If request is approved, show donation details
      if (request.status == RequestStatus.approved) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                RequestDonationDetailsScreen(request: request),
          ),
        );
      } else {
        // For other statuses, show the regular request detail screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                RequestDetailScreen(requestId: requestId, isDonorView: false),
          ),
        );
      }
    } else {
      // Fallback to regular request detail screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              RequestDetailScreen(requestId: requestId, isDonorView: false),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DonationCompletionBloc, DonationCompletionState>(
      listener: (context, completionState) {
        // Handle real-time updates
        if (completionState is RequestStatusUpdated) {
          // Show notification when request status changes
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Request status updated: ${completionState.newStatus}',
              ),
              backgroundColor: AppColors.primaryGreen,
              duration: const Duration(seconds: 3),
            ),
          );

          // Refresh data
          _loadData();
        } else if (completionState is CompletedDonationsUpdated) {
          // Show notification when new completed donations arrive
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('New completed donation received!'),
              backgroundColor: AppColors.primaryGreen,
              duration: const Duration(seconds: 3),
            ),
          );

          // Refresh data
          _loadData();
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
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
                _loadData();
              } else if (state is RequestDeleted) {
                // Hide loading dialog and refresh the requests list after deleting
                Navigator.of(context).pop(); // Close loading dialog
                _loadData(); // Refresh the list
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Request deleted successfully'),
                    backgroundColor: AppColors.hopeGreen,
                  ),
                );
              } else if (state is RequestFailure) {
                // Hide loading dialog and show error message
                Navigator.of(context).pop(); // Close loading dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete request: ${state.message}'),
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
                  isScrollable: true,
                  tabs: const [
                    Tab(text: 'All'),
                    Tab(text: 'Active'),
                    Tab(text: 'Pending'),
                    Tab(text: 'Completed'),
                    Tab(text: 'Donations'),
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
                        // Navigate to create request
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

                  // Content based on selected tab
                  Expanded(
                    child: _selectedTabIndex == 4
                        ? _buildDonationsTab()
                        : _buildRequestsTab(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRequestsTab() {
    return BlocBuilder<RequestBloc, RequestState>(
      builder: (context, requestState) {
        if (requestState is RequestLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGreen),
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
                    color: AppColors.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: AppSizes.paddingM),
                  Text(
                    _getEmptyStateMessage(_selectedTabIndex),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
            itemCount: filteredRequests.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () =>
                    _navigateToRequestDetail(filteredRequests[index].id),
                child: _buildRequestCard(filteredRequests[index]),
              );
            },
          );
        }

        return const Center(
          child: Text(
            'No requests found',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        );
      },
    );
  }

  Widget _buildDonationsTab() {
    return BlocBuilder<DonationBloc, DonationState>(
      builder: (context, donationState) {
        if (donationState is DonationLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGreen),
          );
        }

        if (donationState is DonationsLoaded) {
          final authState = context.read<AuthBloc>().state;
          final recipientId = authState is AuthAuthenticated
              ? authState.user.id
              : '';

          final inTransitDonations = donationState.donations
              .where((donation) => donation.status == DonationStatus.inTransit)
              .toList();

          final confirmedDonations = donationState.donations
              .where((donation) => donation.status == DonationStatus.confirmed)
              .toList();

          final deliveredDonations = donationState.donations
              .where((donation) => donation.status == DonationStatus.delivered)
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pending Donations Widget for approval workflow
                PendingDonationsWidget(
                  donations: donationState.donations,
                  recipientId: recipientId,
                ),

                if (inTransitDonations.isNotEmpty) ...[
                  _buildDonationSection(
                    'In Transit',
                    inTransitDonations,
                    AppColors.trustBlue,
                  ),
                  const SizedBox(height: AppSizes.paddingL),
                ],
                if (confirmedDonations.isNotEmpty) ...[
                  _buildDonationSection(
                    'Confirmed Donations',
                    confirmedDonations,
                    AppColors.primaryBlue,
                  ),
                  const SizedBox(height: AppSizes.paddingL),
                ],
                if (inTransitDonations.isNotEmpty) ...[
                  _buildDonationSection(
                    'In Transit',
                    inTransitDonations,
                    AppColors.purple,
                  ),
                  const SizedBox(height: AppSizes.paddingL),
                ],
                if (deliveredDonations.isNotEmpty) ...[
                  _buildDonationSection(
                    'Delivered',
                    deliveredDonations,
                    AppColors.primaryGreen,
                  ),
                  const SizedBox(height: AppSizes.paddingL),
                ],
                if (donationState.donations.isEmpty) ...[
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 64,
                          color: AppColors.textSecondary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: AppSizes.paddingM),
                        const Text(
                          'No donations received yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        return const Center(
          child: Text(
            'No donations found',
            style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
          ),
        );
      },
    );
  }

  Widget _buildDonationSection(
    String title,
    List<DonationModel> donations,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: AppSizes.paddingM),
        ...donations.map((donation) => _buildDonationCard(donation)),
      ],
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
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
          // Header with donor info and status
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donation.itemName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'From: Anonymous Donor', // TODO: Get donor name
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _buildDonationStatusChip(donation.status),
            ],
          ),

          const SizedBox(height: AppSizes.paddingM),

          // Donation details
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(
                  'Type',
                  donation.donationType.displayName,
                  Icons.category,
                ),
              ),
              Expanded(
                child: _buildDetailItem(
                  donation.donationType == DonationType.items
                      ? 'Quantity'
                      : 'Amount',
                  donation.donationType == DonationType.items
                      ? '${donation.quantity} items'
                      : '\$${donation.amount.toStringAsFixed(2)}',
                  donation.donationType == DonationType.items
                      ? Icons.inventory
                      : Icons.attach_money,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingM),

          // Delivery method
          _buildDetailItem(
            'Delivery',
            donation.deliveryMethod.displayName,
            Icons.local_shipping,
          ),

          const SizedBox(height: AppSizes.paddingM),

          // Date
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Donated on ${_formatDate(donation.createdAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          if (donation.notes != null && donation.notes!.isNotEmpty) ...[
            const SizedBox(height: AppSizes.paddingM),
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                color: AppColors.backgroundGrey,
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notes:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    donation.notes!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Action buttons based on status
          if (donation.status == DonationStatus.pending) ...[
            const SizedBox(height: AppSizes.paddingM),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _acceptDonation(donation.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingS),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _rejectDonation(donation.id),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.errorRed,
                      side: const BorderSide(color: AppColors.errorRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],

          if (donation.status == DonationStatus.confirmed) ...[
            const SizedBox(height: AppSizes.paddingM),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _markAsReceived(donation.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                ),
                child: const Text('Mark as Received'),
              ),
            ),
          ],

          if (donation.status == DonationStatus.delivered) ...[
            const SizedBox(height: AppSizes.paddingM),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _completeDonation(donation.id),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                ),
                child: const Text('Complete Donation'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDonationStatusChip(DonationStatus status) {
    Color color;
    String text;

    switch (status) {
      case DonationStatus.pending:
        color = AppColors.warningOrange;
        text = 'Pending';
        break;
      case DonationStatus.confirmed:
        color = AppColors.primaryBlue;
        text = 'Confirmed';
        break;
      case DonationStatus.inTransit:
        color = AppColors.purple;
        text = 'In Transit';
        break;
      case DonationStatus.delivered:
        color = AppColors.primaryGreen;
        text = 'Delivered';
        break;
      case DonationStatus.completed:
        color = AppColors.primaryGreen;
        text = 'Completed';
        break;
      case DonationStatus.cancelled:
        color = AppColors.errorRed;
        text = 'Cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _acceptDonation(String donationId) {
    context.read<DonationBloc>().add(
      UpdateDonationStatusRequested(
        donationId: donationId,
        status: DonationStatus.confirmed,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation accepted successfully!'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  void _rejectDonation(String donationId) {
    context.read<DonationBloc>().add(
      UpdateDonationStatusRequested(
        donationId: donationId,
        status: DonationStatus.cancelled,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation rejected'),
        backgroundColor: AppColors.errorRed,
      ),
    );
  }

  void _markAsReceived(String donationId) {
    context.read<DonationBloc>().add(
      UpdateDonationStatusRequested(
        donationId: donationId,
        status: DonationStatus.delivered,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation marked as received!'),
        backgroundColor: AppColors.primaryBlue,
      ),
    );
  }

  void _completeDonation(String donationId) {
    context.read<DonationBloc>().add(
      UpdateDonationStatusRequested(
        donationId: donationId,
        status: DonationStatus.completed,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Donation completed successfully!'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showDeleteConfirmation(RequestModel request) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Delete Request',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${request.title}"? This action cannot be undone.',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteRequest(request.id);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorRed,
                foregroundColor: AppColors.pureWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _deleteRequest(String requestId) {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryGreen),
        );
      },
    );

    // Dispatch delete event
    context.read<RequestBloc>().add(
      DeleteRequestRequested(requestId: requestId),
    );
  }

  String _getEmptyStateMessage(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return 'No requests found';
      case 1:
        return 'No active requests';
      case 2:
        return 'No pending requests';
      case 3:
        return 'No completed requests';
      default:
        return 'No requests found';
    }
  }

  Color _getCategoryColor(RequestCategory category) {
    switch (category) {
      case RequestCategory.books:
        return AppColors.primaryBlue;
      case RequestCategory.uniforms:
        return AppColors.primaryGreen;
      case RequestCategory.ict:
        return AppColors.primaryOrange;
      case RequestCategory.sports:
        return AppColors.primaryPurple;
      case RequestCategory.furniture:
        return AppColors.primaryBrown;
      case RequestCategory.specialNeeds:
        return AppColors.purple;
      case RequestCategory.other:
        return AppColors.primaryOrange;
    }
  }

  Color _getStatusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return AppColors.primaryOrange;
      case RequestStatus.approved:
        return AppColors.primaryGreen;
      case RequestStatus.completed:
        return AppColors.primaryBlue;
      case RequestStatus.rejected:
        return AppColors.errorRed;
      case RequestStatus.cancelled:
        return AppColors.errorRed;
    }
  }

  String _getStatusMessage(RequestModel request) {
    final receivedQuantity = request.receivedQuantity;
    switch (request.status) {
      case RequestStatus.pending:
        return 'Awaiting approval ${receivedQuantity}/${request.quantity} received';
      case RequestStatus.approved:
        return 'Request approved $receivedQuantity/${request.quantity} received';
      case RequestStatus.completed:
        return 'Request completed $receivedQuantity/${request.quantity} received';
      case RequestStatus.rejected:
        return 'Request rejected';
      case RequestStatus.cancelled:
        return 'Request cancelled';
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
                  border: Border.all(
                    color: _getCategoryColor(request.category),
                  ),
                ),
                child: Text(
                  request.category.displayName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getCategoryColor(request.category),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingM),

          // Request Details
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Qty: ${request.quantity}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getStatusMessage(request),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingS,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(request.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  border: Border.all(color: _getStatusColor(request.status)),
                ),
                child: Text(
                  request.status.displayName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(request.status),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSizes.paddingM),

          // Request Date and Delete Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Created on ${_formatDate(request.createdAt)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Row(
                children: [
                  if (request.urgency == RequestUrgency.critical)
                    Container(
                      margin: const EdgeInsets.only(right: AppSizes.paddingS),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingS,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.errorRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                        border: Border.all(color: AppColors.errorRed),
                      ),
                      child: Text(
                        'URGENT',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.errorRed,
                        ),
                      ),
                    ),
                  // Delete Button
                  GestureDetector(
                    onTap: () => _showDeleteConfirmation(request),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.errorRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppSizes.radiusS),
                        border: Border.all(color: AppColors.errorRed),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        size: 16,
                        color: AppColors.errorRed,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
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
}
