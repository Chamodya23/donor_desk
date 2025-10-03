import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/repositories/request_repository.dart';
import '../../../../shared/widgets/contact_action_buttons.dart';
import '../bloc/request_bloc.dart';
import '../bloc/request_event.dart';
import '../../../donations/presentation/screens/make_donation_screen.dart';

class RequestDetailScreen extends StatefulWidget {
  final String requestId;
  final bool isDonorView;

  const RequestDetailScreen({
    super.key,
    required this.requestId,
    this.isDonorView = false,
  });

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  RequestModel? _request;
  Map<String, dynamic>? _userDetails;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequestDetails();
  }

  Future<void> _loadRequestDetails() async {
    setState(() => _isLoading = true);

    try {
      final requestRepository = RequestRepository();
      final request = await requestRepository.getRequestById(widget.requestId);

      if (request != null) {
        final userDetails = await requestRepository.getUserDetails(
          request.userId,
        );

        setState(() {
          _request = request;
          _userDetails = userDetails;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Request not found'),
              backgroundColor: AppColors.errorRed,
            ),
          );
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading request: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.isDonorView ? 'Request Details' : 'My Request',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!widget.isDonorView && _request != null)
            PopupMenuButton<String>(
              onSelected: (value) => _handleMenuAction(value),
              itemBuilder: (context) => [
                if (_request!.status == RequestStatus.pending)
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: AppColors.textSecondary),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                if (_request!.status == RequestStatus.pending)
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: AppColors.errorRed),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _request == null
          ? const Center(child: Text('Request not found'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRequestCard(),
                  const SizedBox(height: AppSizes.paddingL),
                  _buildRequesterInfo(),
                  const SizedBox(height: AppSizes.paddingL),
                  if (widget.isDonorView &&
                      _request!.contactNumber != null &&
                      _request!.contactNumber!.isNotEmpty)
                    ContactInfoCard(
                      contactNumber: _request!.contactNumber,
                      recipientName: _userDetails?['name'] ?? 'Unknown User',
                    ),
                  const SizedBox(height: AppSizes.paddingL),
                  _buildProgressSection(),
                  if (widget.isDonorView) ...[
                    const SizedBox(height: AppSizes.paddingL),
                    _buildDonorActions(),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildRequestCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _request!.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                _buildStatusChip(_request!.status),
              ],
            ),
            const SizedBox(height: AppSizes.paddingM),

            // Category and Urgency
            Row(
              children: [
                _buildInfoChip(
                  _getCategoryDisplayName(_request!.category),
                  Icons.category,
                  AppColors.primaryBlue,
                ),
                const SizedBox(width: AppSizes.paddingS),
                _buildInfoChip(
                  _getUrgencyDisplayName(_request!.urgency),
                  Icons.priority_high,
                  _getUrgencyColor(_request!.urgency),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingM),

            // Description
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              _request!.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSizes.paddingM),

            // Images Section
            if (_request!.imageUrls.isNotEmpty) ...[
              const Text(
                'Images',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSizes.paddingS),
              _buildImageGallery(),
              const SizedBox(height: AppSizes.paddingM),
            ],

            // Quantity and Location
            Row(
              children: [
                Expanded(
                  child: _buildInfoRow(
                    'Quantity',
                    '${_request!.quantity} items',
                    Icons.numbers,
                  ),
                ),
                Expanded(
                  child: _buildInfoRow(
                    'Location',
                    _request!.location,
                    Icons.location_on,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingM),

            // Created Date
            _buildInfoRow(
              'Created',
              _formatDate(_request!.createdAt),
              Icons.calendar_today,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequesterInfo() {
    if (_userDetails == null) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Requester Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.paddingM),
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.primaryBlue,
                  child: Text(
                    _userDetails!['name']?.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userDetails!['name'] ?? 'Unknown User',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        _userDetails!['email'] ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.isDonorView &&
                    _request!.contactNumber != null &&
                    _request!.contactNumber!.isNotEmpty)
                  ContactActionButtons(
                    contactNumber: _request!.contactNumber,
                    recipientName: _userDetails!['name'] ?? 'Unknown User',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    final progress = _request!.quantity > 0
        ? (_request!.receivedQuantity / _request!.quantity).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Progress',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.paddingM),

            // Progress Bar
            LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.borderGrey,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryGreen,
              ),
              minHeight: 8,
            ),
            const SizedBox(height: AppSizes.paddingS),

            // Progress Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_request!.receivedQuantity} of ${_request!.quantity} items received',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.paddingS),

            Text(
              '${_request!.donorCount} donors have contributed',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonorActions() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Take Action',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.paddingM),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleDonateItems(),
                    icon: const Icon(Icons.inventory),
                    label: const Text('Donate Items'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingM),
                if (_request!.acceptMonetaryDonations)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleMonetaryDonation(),
                      icon: const Icon(Icons.attach_money),
                      label: const Text('Donate Money'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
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

  Widget _buildStatusChip(RequestStatus status) {
    Color color;
    String text;

    switch (status) {
      case RequestStatus.pending:
        color = AppColors.warningOrange;
        text = 'Pending';
        break;
      case RequestStatus.approved:
        color = AppColors.primaryBlue;
        text = 'Approved';
        break;
      case RequestStatus.rejected:
        color = AppColors.errorRed;
        text = 'Rejected';
        break;
      case RequestStatus.completed:
        color = AppColors.primaryGreen;
        text = 'Completed';
        break;
      case RequestStatus.cancelled:
        color = AppColors.textSecondary;
        text = 'Cancelled';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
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

  Widget _buildInfoChip(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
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

  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        // Navigate to edit screen
        break;
      case 'delete':
        _showDeleteConfirmation();
        break;
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Request'),
        content: const Text(
          'Are you sure you want to delete this request? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteRequest();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.errorRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteRequest() {
    context.read<RequestBloc>().add(
      DeleteRequestRequested(requestId: widget.requestId),
    );
  }

  void _handleDonateItems() {
    if (_request == null || _userDetails == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MakeDonationScreen(
          requestId: _request!.id,
          recipientId: _request!.userId,
          recipientName: _userDetails!['name'] ?? 'Unknown User',
          itemName: _request!.title,
          description: _request!.description,
          totalNeeded: _request!.quantity,
        ),
      ),
    );
  }

  void _handleMonetaryDonation() {
    // Navigate to monetary donation screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Monetary donation feature coming soon!'),
        backgroundColor: AppColors.primaryBlue,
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
        return 'ICT Equipment';
      case RequestCategory.sports:
        return 'Sports Equipment';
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

  Color _getUrgencyColor(RequestUrgency urgency) {
    switch (urgency) {
      case RequestUrgency.low:
        return AppColors.primaryGreen;
      case RequestUrgency.medium:
        return AppColors.warningOrange;
      case RequestUrgency.high:
        return AppColors.errorRed;
      case RequestUrgency.critical:
        return Colors.purple;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildImageGallery() {
    return Container(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _request!.imageUrls.length,
        itemBuilder: (context, index) {
          final imageUrl = _request!.imageUrls[index];
          return Container(
            width: 200,
            margin: const EdgeInsets.only(right: AppSizes.paddingS),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
              border: Border.all(color: AppColors.borderGrey, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
              child: GestureDetector(
                onTap: () => _showImageDialog(imageUrl),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.backgroundGrey,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          color: AppColors.textSecondary,
                          size: 40,
                        ),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: AppColors.backgroundGrey,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.9,
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.backgroundGrey,
                        child: const Center(
                          child: Icon(
                            Icons.broken_image,
                            color: AppColors.textSecondary,
                            size: 60,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: AppColors.white, size: 30),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  shape: const CircleBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
