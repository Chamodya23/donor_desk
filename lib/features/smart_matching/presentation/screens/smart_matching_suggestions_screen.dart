import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../config/app_themes.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/smart_matching_bloc.dart';
import '../bloc/smart_matching_event.dart';
import '../bloc/smart_matching_state.dart';
import '../widgets/match_suggestion_card.dart';
import '../widgets/match_statistics_card.dart';

class SmartMatchingSuggestionsScreen extends StatefulWidget {
  final String userId;
  final bool isRecipient;

  const SmartMatchingSuggestionsScreen({
    super.key,
    required this.userId,
    required this.isRecipient,
  });

  @override
  State<SmartMatchingSuggestionsScreen> createState() =>
      _SmartMatchingSuggestionsScreenState();
}

class _SmartMatchingSuggestionsScreenState
    extends State<SmartMatchingSuggestionsScreen> {
  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  void _loadMatches() {
    if (widget.isRecipient) {
      context.read<SmartMatchingBloc>().add(
        LoadMatchesForRecipient(recipientId: widget.userId),
      );
    } else {
      // Use location-based matching for donors
      context.read<SmartMatchingBloc>().add(
        LoadLocationBasedMatchesForDonor(
          donorId: widget.userId,
          maxDistanceKm: 50.0, // Default 50km radius
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.isRecipient
              ? AppLocalizations.of(context)!.smartMatchingSuggestions
              : AppLocalizations.of(context)!.donationMatches,
        ),
        backgroundColor: AppThemes.getPrimaryColorForUser(
          context,
          isDonor: !widget.isRecipient,
        ),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 0,
        actions: [
          IconButton(onPressed: _loadMatches, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: BlocConsumer<SmartMatchingBloc, SmartMatchingState>(
        listener: (context, state) {
          if (state is SmartMatchingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          } else if (state is MatchAccepted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.matchAccepted),
                backgroundColor: AppThemes.getSuccessColor(context),
              ),
            );
            _loadMatches(); // Refresh the list
          } else if (state is MatchRejected) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.matchRejected),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
            _loadMatches(); // Refresh the list
          }
        },
        builder: (context, state) {
          if (state is SmartMatchingLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SmartMatchingError) {
            return _buildErrorState(state.message);
          } else if (state is SmartMatchingLoaded) {
            if (state.matches.isEmpty) {
              return _buildEmptyState();
            }
            return _buildMatchesList(state.matches);
          } else if (state is MatchStatisticsLoaded) {
            return _buildStatisticsView(state.statistics);
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Show statistics
          context.read<SmartMatchingBloc>().add(
            LoadMatchStatistics(
              userId: widget.userId,
              isRecipient: widget.isRecipient,
            ),
          );
        },
        icon: const Icon(Icons.analytics),
        label: Text(AppLocalizations.of(context)!.viewStatistics),
        backgroundColor: AppThemes.getPrimaryColorForUser(
          context,
          isDonor: !widget.isRecipient,
        ),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
    );
  }

  Widget _buildMatchesList(List matches) {
    return Column(
      children: [
        // Statistics Card
        Padding(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: MatchStatisticsCard(
            totalMatches: matches.length,
            acceptedMatches: matches.where((m) => m.isAccepted).length,
            pendingMatches: matches
                .where((m) => !m.isAccepted && !m.isRejected)
                .length,
            isRecipient: widget.isRecipient,
          ),
        ),

        // Matches List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.paddingM),
                child: MatchSuggestionCard(
                  match: match,
                  isRecipient: widget.isRecipient,
                  onAccept: (matchId, notes) {
                    context.read<SmartMatchingBloc>().add(
                      AcceptMatch(matchId: matchId, notes: notes),
                    );
                  },
                  onReject: (matchId, reason) {
                    context.read<SmartMatchingBloc>().add(
                      RejectMatch(matchId: matchId, reason: reason),
                    );
                  },
                  onView: (matchId) {
                    context.read<SmartMatchingBloc>().add(
                      MarkMatchAsViewed(matchId: matchId),
                    );
                  },
                ),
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
          Icon(
            Icons.search_off,
            size: 64,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: AppSizes.paddingL),
          Text(
            widget.isRecipient
                ? AppLocalizations.of(context)!.noMatchingDonations
                : AppLocalizations.of(context)!.noMatchingRequests,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            widget.isRecipient
                ? AppLocalizations.of(context)!.noMatchingDonationsDescription
                : AppLocalizations.of(context)!.noMatchingRequestsDescription,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.paddingL),
          ElevatedButton.icon(
            onPressed: _loadMatches,
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context)!.refresh),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemes.getPrimaryColorForUser(
                context,
                isDonor: !widget.isRecipient,
              ),
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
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
            AppLocalizations.of(context)!.somethingWentWrong,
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
          ElevatedButton.icon(
            onPressed: _loadMatches,
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context)!.tryAgain),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemes.getPrimaryColorForUser(
                context,
                isDonor: !widget.isRecipient,
              ),
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsView(Map<String, int> statistics) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics,
            size: 64,
            color: AppThemes.getPrimaryColorForUser(
              context,
              isDonor: !widget.isRecipient,
            ),
          ),
          const SizedBox(height: AppSizes.paddingL),
          Text(
            AppLocalizations.of(context)!.matchStatistics,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSizes.paddingXL),
          _buildStatisticItem(
            AppLocalizations.of(context)!.totalMatches,
            statistics['total']?.toString() ?? '0',
            Icons.list_alt,
          ),
          _buildStatisticItem(
            AppLocalizations.of(context)!.acceptedMatches,
            statistics['accepted']?.toString() ?? '0',
            Icons.check_circle,
            AppThemes.getSuccessColor(context),
          ),
          _buildStatisticItem(
            AppLocalizations.of(context)!.pendingMatches,
            statistics['pending']?.toString() ?? '0',
            Icons.pending,
            AppThemes.getWarningColor(context),
          ),
          _buildStatisticItem(
            AppLocalizations.of(context)!.rejectedMatches,
            statistics['rejected']?.toString() ?? '0',
            Icons.cancel,
            Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: AppSizes.paddingXL),
          ElevatedButton(
            onPressed: () {
              context.read<SmartMatchingBloc>().add(ClearMatches());
              _loadMatches();
            },
            child: Text(AppLocalizations.of(context)!.backToMatches),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticItem(
    String label,
    String value,
    IconData icon, [
    Color? color,
  ]) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSizes.paddingS),
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: color ?? Theme.of(context).dividerColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color ?? Theme.of(context).colorScheme.primary,
            size: 24,
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color ?? Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
