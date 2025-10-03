import 'package:flutter/material.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../config/app_themes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/models/smart_match_model.dart';

class MatchSuggestionCard extends StatelessWidget {
  final SmartMatchModel match;
  final bool isRecipient;
  final Function(String matchId, String? notes) onAccept;
  final Function(String matchId, String? reason) onReject;
  final Function(String matchId) onView;

  const MatchSuggestionCard({
    super.key,
    required this.match,
    required this.isRecipient,
    required this.onAccept,
    required this.onReject,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(color: _getMatchScoreColor(context), width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with match score
            _buildHeader(context),

            // Match details
            _buildMatchDetails(context),

            // Match reasons
            _buildMatchReasons(context),

            // Action buttons
            if (!match.isAccepted && !match.isRejected)
              _buildActionButtons(context),

            // Status indicator
            if (match.isAccepted || match.isRejected)
              _buildStatusIndicator(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: _getMatchScoreColor(context).withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppSizes.radiusM),
          topRight: Radius.circular(AppSizes.radiusM),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getMatchTypeIcon(),
            color: _getMatchScoreColor(context),
            size: 24,
          ),
          const SizedBox(width: AppSizes.paddingS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getMatchTypeTitle(context),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  _getMatchScoreText(context),
                  style: TextStyle(
                    fontSize: 14,
                    color: _getMatchScoreColor(context),
                    fontWeight: FontWeight.w500,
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
              color: _getMatchScoreColor(context),
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
            ),
            child: Text(
              '${match.matchScore.value}%',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchDetails(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 4),
              Text(
                AppLocalizations.of(context)!.matchDetails,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingS),
          _buildDetailRow(
            context,
            Icons.category,
            AppLocalizations.of(context)!.category,
            match.matchReasons['categoryMatch'] == true
                ? AppLocalizations.of(context)!.exactMatch
                : AppLocalizations.of(context)!.relatedMatch,
            match.matchReasons['categoryMatch'] == true,
          ),
          _buildDetailRow(
            context,
            Icons.priority_high,
            AppLocalizations.of(context)!.urgency,
            match.matchReasons['urgencyMatch'] == true
                ? AppLocalizations.of(context)!.exactMatch
                : AppLocalizations.of(context)!.compatibleMatch,
            match.matchReasons['urgencyMatch'] == true,
          ),
          _buildDetailRow(
            context,
            Icons.location_on,
            AppLocalizations.of(context)!.location,
            match.matchReasons['locationMatch'] == true
                ? AppLocalizations.of(context)!.exactMatch
                : AppLocalizations.of(context)!.nearbyMatch,
            match.matchReasons['locationMatch'] == true,
          ),
          _buildDetailRow(
            context,
            Icons.inventory,
            AppLocalizations.of(context)!.quantity,
            match.matchReasons['quantityMatch'] == true
                ? AppLocalizations.of(context)!.exactMatch
                : AppLocalizations.of(context)!.compatibleMatch,
            match.matchReasons['quantityMatch'] == true,
          ),
          // Location distance information for location-based matches
          if (match.matchType == MatchType.locationBased &&
              match.distanceKm != null)
            _buildDetailRow(
              context,
              Icons.near_me,
              'Distance',
              '${match.distanceKm!.toStringAsFixed(1)} km away',
              match.distanceKm! <= 10.0, // Consider close if within 10km
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    bool isExactMatch,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: isExactMatch
                ? AppThemes.getSuccessColor(context)
                : Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isExactMatch
                  ? AppThemes.getSuccessColor(context)
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchReasons(BuildContext context) {
    final reasons = <String>[];

    if (match.matchReasons['categoryMatch'] == true) {
      reasons.add(AppLocalizations.of(context)!.categoryMatch);
    }
    if (match.matchReasons['urgencyMatch'] == true) {
      reasons.add(AppLocalizations.of(context)!.urgencyMatch);
    }
    if (match.matchReasons['locationMatch'] == true) {
      reasons.add(AppLocalizations.of(context)!.locationMatch);
    }
    if (match.matchReasons['quantityMatch'] == true) {
      reasons.add(AppLocalizations.of(context)!.quantityMatch);
    }
    if (match.matchReasons['descriptionMatch'] == true) {
      reasons.add(AppLocalizations.of(context)!.descriptionMatch);
    }

    if (reasons.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.matchingFactors,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: reasons
                .map((reason) => _buildReasonChip(context, reason))
                .toList(),
          ),
          const SizedBox(height: AppSizes.paddingS),
        ],
      ),
    );
  }

  Widget _buildReasonChip(BuildContext context, String reason) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppThemes.getPrimaryColorForUser(
          context,
          isDonor: !isRecipient,
        ).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        border: Border.all(
          color: AppThemes.getPrimaryColorForUser(
            context,
            isDonor: !isRecipient,
          ).withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        reason,
        style: TextStyle(
          fontSize: 10,
          color: AppThemes.getPrimaryColorForUser(
            context,
            isDonor: !isRecipient,
          ),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showRejectDialog(context),
              icon: const Icon(Icons.close, size: 16),
              label: Text(AppLocalizations.of(context)!.reject),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                side: BorderSide(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.paddingS),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showAcceptDialog(context),
              icon: const Icon(Icons.check, size: 16),
              label: Text(AppLocalizations.of(context)!.accept),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemes.getSuccessColor(context),
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: match.isAccepted
            ? AppThemes.getSuccessColor(context).withValues(alpha: 0.1)
            : Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppSizes.radiusM),
          bottomRight: Radius.circular(AppSizes.radiusM),
        ),
      ),
      child: Row(
        children: [
          Icon(
            match.isAccepted ? Icons.check_circle : Icons.cancel,
            color: match.isAccepted
                ? AppThemes.getSuccessColor(context)
                : Theme.of(context).colorScheme.error,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            match.isAccepted
                ? AppLocalizations.of(context)!.matchAccepted
                : AppLocalizations.of(context)!.matchRejected,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: match.isAccepted
                  ? AppThemes.getSuccessColor(context)
                  : Theme.of(context).colorScheme.error,
            ),
          ),
          if (match.notes != null) ...[
            const Spacer(),
            Text(
              match.notes!,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showAcceptDialog(BuildContext context) {
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.acceptMatch),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.acceptMatchConfirmation),
            const SizedBox(height: AppSizes.paddingM),
            TextField(
              controller: notesController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.notesOptional,
                hintText: AppLocalizations.of(context)!.addNotes,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onAccept(
                match.id,
                notesController.text.trim().isEmpty
                    ? null
                    : notesController.text.trim(),
              );
            },
            child: Text(AppLocalizations.of(context)!.accept),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.rejectMatch),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.rejectMatchConfirmation),
            const SizedBox(height: AppSizes.paddingM),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.reasonOptional,
                hintText: AppLocalizations.of(context)!.addReason,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onReject(
                match.id,
                reasonController.text.trim().isEmpty
                    ? null
                    : reasonController.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: Text(AppLocalizations.of(context)!.reject),
          ),
        ],
      ),
    );
  }

  Color _getMatchScoreColor(BuildContext context) {
    switch (match.matchScore) {
      case MatchScore.perfect:
        return AppThemes.getSuccessColor(context);
      case MatchScore.excellent:
        return AppThemes.getSuccessColor(context);
      case MatchScore.veryGood:
        return AppThemes.getInfoColor(context);
      case MatchScore.good:
        return AppThemes.getInfoColor(context);
      case MatchScore.fair:
        return AppThemes.getWarningColor(context);
      case MatchScore.poor:
        return Theme.of(context).colorScheme.error;
    }
  }

  IconData _getMatchTypeIcon() {
    switch (match.matchType) {
      case MatchType.category:
        return Icons.category;
      case MatchType.urgency:
        return Icons.priority_high;
      case MatchType.location:
        return Icons.location_on;
      case MatchType.locationBased:
        return Icons.near_me;
      case MatchType.combined:
        return Icons.auto_awesome;
    }
  }

  String _getMatchTypeTitle(BuildContext context) {
    switch (match.matchType) {
      case MatchType.category:
        return AppLocalizations.of(context)!.categoryMatch;
      case MatchType.urgency:
        return AppLocalizations.of(context)!.urgencyMatch;
      case MatchType.location:
        return AppLocalizations.of(context)!.locationMatch;
      case MatchType.locationBased:
        return 'Location-Based Match';
      case MatchType.combined:
        return AppLocalizations.of(context)!.combinedMatch;
    }
  }

  String _getMatchScoreText(BuildContext context) {
    switch (match.matchScore) {
      case MatchScore.perfect:
        return AppLocalizations.of(context)!.perfectMatch;
      case MatchScore.excellent:
        return AppLocalizations.of(context)!.excellentMatch;
      case MatchScore.veryGood:
        return AppLocalizations.of(context)!.veryGoodMatch;
      case MatchScore.good:
        return AppLocalizations.of(context)!.goodMatch;
      case MatchScore.fair:
        return AppLocalizations.of(context)!.fairMatch;
      case MatchScore.poor:
        return AppLocalizations.of(context)!.poorMatch;
    }
  }
}
