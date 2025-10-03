import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/app_themes.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/donation_completion_bloc.dart';
import '../bloc/donation_completion_event.dart';
import '../bloc/donation_completion_state.dart';

class RealTimeRequestStatusWidget extends StatefulWidget {
  final String requestId;
  final String userId;
  final bool isDonor;

  const RealTimeRequestStatusWidget({
    super.key,
    required this.requestId,
    required this.userId,
    required this.isDonor,
  });

  @override
  State<RealTimeRequestStatusWidget> createState() =>
      _RealTimeRequestStatusWidgetState();
}

class _RealTimeRequestStatusWidgetState
    extends State<RealTimeRequestStatusWidget> {
  @override
  void initState() {
    super.initState();
    // Start real-time updates when widget is created
    context.read<DonationCompletionBloc>().add(
      StartRealTimeUpdates(userId: widget.userId, isDonor: widget.isDonor),
    );

    // Start watching specific request progress
    context.read<DonationCompletionBloc>().add(
      WatchRequestProgress(requestId: widget.requestId),
    );
  }

  @override
  void dispose() {
    // Stop real-time updates when widget is disposed
    context.read<DonationCompletionBloc>().add(StopRealTimeUpdates());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DonationCompletionBloc, DonationCompletionState>(
      listener: (context, state) {
        if (state is RequestStatusUpdated) {
          // Show notification when request status changes
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Request status updated: ${state.newStatus}',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: AppThemes.getSuccessColor(context),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is RequestProgressUpdated) {
          return _buildProgressCard(state.progress);
        } else if (state is RequestStatusUpdated) {
          return _buildStatusUpdateCard(state);
        } else if (state is DonationCompletionLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is DonationCompletionError) {
          return _buildErrorCard(state.message);
        } else {
          return _buildInitialCard();
        }
      },
    );
  }

  Widget _buildProgressCard(Map<String, dynamic> progress) {
    final fulfillmentPercentage = progress['fulfillmentPercentage'] as int;
    final receivedQuantity = progress['receivedQuantity'] as int;
    final requestedQuantity = progress['requestedQuantity'] as int;
    final status = progress['status'] as String;
    final isFullyFulfilled = progress['isFullyFulfilled'] as bool;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.requestProgress,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isFullyFulfilled
                        ? AppThemes.getSuccessColor(context)
                        : AppThemes.getInfoColor(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${AppLocalizations.of(context)!.received}: $receivedQuantity / $requestedQuantity',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: fulfillmentPercentage / 100,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.outline.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                isFullyFulfilled
                    ? AppThemes.getSuccessColor(context)
                    : AppThemes.getPrimaryColorForUser(
                        context,
                        isDonor: widget.isDonor,
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$fulfillmentPercentage% ${AppLocalizations.of(context)!.completed}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
            if (isFullyFulfilled) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppThemes.getSuccessColor(
                    context,
                  ).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppThemes.getSuccessColor(
                      context,
                    ).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppThemes.getSuccessColor(context),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.requestFullyFulfilled,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppThemes.getSuccessColor(context),
                          fontWeight: FontWeight.w500,
                        ),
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

  Widget _buildStatusUpdateCard(RequestStatusUpdated state) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.update,
                  color: AppThemes.getInfoColor(context),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.statusUpdated,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${AppLocalizations.of(context)!.requestId}: ${state.requestId}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${AppLocalizations.of(context)!.newStatus}: ${state.newStatus}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${AppLocalizations.of(context)!.receivedQuantity}: ${state.receivedQuantity}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (state.isFullyFulfilled) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppThemes.getSuccessColor(
                    context,
                  ).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppThemes.getSuccessColor(
                      context,
                    ).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppThemes.getSuccessColor(context),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.requestFullyFulfilled,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppThemes.getSuccessColor(context),
                          fontWeight: FontWeight.w500,
                        ),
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

  Widget _buildErrorCard(String message) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              color: AppThemes.getErrorColor(context),
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.somethingWentWrong,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<DonationCompletionBloc>().add(
                  StartRealTimeUpdates(
                    userId: widget.userId,
                    isDonor: widget.isDonor,
                  ),
                );
              },
              child: Text(AppLocalizations.of(context)!.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                AppThemes.getPrimaryColorForUser(
                  context,
                  isDonor: widget.isDonor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.loadingRequestStatus,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
