import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../donations/presentation/bloc/donation_bloc.dart';
import '../../../donations/presentation/bloc/donation_event.dart';
import '../../../donations/presentation/bloc/donation_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/approval_notifications_widget.dart';
import '../../../../core/models/notification_model.dart';
import '../../../../core/services/notification_service.dart';

class MyDonationsScreen extends StatefulWidget {
  const MyDonationsScreen({super.key});

  @override
  State<MyDonationsScreen> createState() => _MyDonationsScreenState();
}

class _MyDonationsScreenState extends State<MyDonationsScreen> {
  String _selectedFilter = 'All';
  List<String> _filters = [];
  List<NotificationModel> _notifications = [];
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadDonations();
    _loadNotifications();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeFilters();
  }

  void _initializeFilters() {
    _filters = [
      AppLocalizations.of(context)!.all,
      AppLocalizations.of(context)!.pending,
      AppLocalizations.of(context)!.confirmed,
      AppLocalizations.of(context)!.inTransit,
      AppLocalizations.of(context)!.delivered,
      AppLocalizations.of(context)!.completed,
    ];
  }

  void _loadDonations() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<DonationBloc>().add(
        LoadDonorDonationsRequested(donorId: authState.user.id),
      );
    }
  }

  void _loadNotifications() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _notificationService.getNotifications(authState.user.id).listen((
        notifications,
      ) {
        setState(() {
          _notifications = notifications;
        });
      });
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
          AppLocalizations.of(context)!.myDonations,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: _loadDonations,
          ),
        ],
      ),
      body: Column(
        children: [
          // Approval Notifications Widget
          ApprovalNotificationsWidget(
            notifications: _notifications,
            donorId: context.read<AuthBloc>().state is AuthAuthenticated
                ? (context.read<AuthBloc>().state as AuthAuthenticated).user.id
                : '',
          ),

          // Filter Section
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            color: AppColors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.filterByStatus,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingM),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          right: AppSizes.paddingS,
                        ),
                        child: _buildFilterChip(filter),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Donations List
          Expanded(
            child: BlocBuilder<DonationBloc, DonationState>(
              builder: (context, state) {
                if (state is DonationLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryBlue,
                    ),
                  );
                }

                if (state is DonationsLoaded) {
                  final filteredDonations = _filterDonations(state.donations);

                  if (filteredDonations.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(AppSizes.paddingL),
                    itemCount: filteredDonations.length,
                    itemBuilder: (context, index) {
                      return _buildDonationCard(filteredDonations[index]);
                    },
                  );
                }

                if (state is DonationFailure) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppColors.errorRed,
                        ),
                        const SizedBox(height: AppSizes.paddingM),
                        Text(
                          AppLocalizations.of(context)!.errorLoadingDonations,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.paddingS),
                        Text(
                          state.message,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSizes.paddingL),
                        ElevatedButton(
                          onPressed: _loadDonations,
                          child: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  );
                }

                return Center(
                  child: Text(AppLocalizations.of(context)!.noDonationsFound),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filter) {
    final isSelected = _selectedFilter == filter;

    return FilterChip(
      label: Text(filter),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = filter;
        });
      },
      backgroundColor: AppColors.backgroundGrey,
      selectedColor: AppColors.primaryBlue.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primaryBlue : AppColors.borderGrey,
      ),
    );
  }

  Widget _buildDonationCard(DonationModel donation) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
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
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status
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
                        '${AppLocalizations.of(context)!.to}: ${donation.recipientName}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(donation.status),
              ],
            ),

            const SizedBox(height: AppSizes.paddingM),

            // Donation details
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    AppLocalizations.of(context)!.type,
                    donation.donationType.displayName.toString(),
                    Icons.category,
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    donation.donationType == DonationType.items
                        ? AppLocalizations.of(context)!.quantity
                        : AppLocalizations.of(context)!.amount,
                    donation.donationType == DonationType.items
                        ? '${donation.quantity} ${AppLocalizations.of(context)!.items}'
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
              AppLocalizations.of(context)!.delivery,
              donation.deliveryMethod.displayName.toString(),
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
                  '${AppLocalizations.of(context)!.donatedOn} ${_formatDate(donation.createdAt)}',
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
                      '${AppLocalizations.of(context)!.notes}:',
                      style: const TextStyle(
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
          ],
        ),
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

  Widget _buildStatusChip(DonationStatus status) {
    Color color;
    String text;

    switch (status) {
      case DonationStatus.pending:
        color = AppColors.warningOrange;
        text = AppLocalizations.of(context)!.pending;
        break;
      case DonationStatus.confirmed:
        color = AppColors.primaryBlue;
        text = AppLocalizations.of(context)!.confirmed;
        break;
      case DonationStatus.inTransit:
        color = AppColors.purple;
        text = AppLocalizations.of(context)!.inTransit;
        break;
      case DonationStatus.delivered:
        color = AppColors.primaryGreen;
        text = AppLocalizations.of(context)!.delivered;
        break;
      case DonationStatus.completed:
        color = AppColors.primaryGreen;
        text = AppLocalizations.of(context)!.completed;
        break;
      case DonationStatus.cancelled:
        color = AppColors.errorRed;
        text = AppLocalizations.of(context)!.cancelled;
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 64, color: AppColors.textSecondary),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            AppLocalizations.of(context)!.noDonationsYet,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            AppLocalizations.of(context)!.startMakingDonations,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<DonationModel> _filterDonations(List<DonationModel> donations) {
    final allText = AppLocalizations.of(context)!.all;

    if (_selectedFilter == allText) {
      return donations;
    }

    DonationStatus? status;
    if (_selectedFilter == AppLocalizations.of(context)!.pending) {
      status = DonationStatus.pending;
    } else if (_selectedFilter == AppLocalizations.of(context)!.confirmed) {
      status = DonationStatus.confirmed;
    } else if (_selectedFilter == AppLocalizations.of(context)!.inTransit) {
      status = DonationStatus.inTransit;
    } else if (_selectedFilter == AppLocalizations.of(context)!.delivered) {
      status = DonationStatus.delivered;
    } else if (_selectedFilter == AppLocalizations.of(context)!.completed) {
      status = DonationStatus.completed;
    }

    if (status != null) {
      return donations.where((donation) => donation.status == status).toList();
    }

    return donations;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
