import 'package:flutter/material.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/services/location_matching_service.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';

class LocationSuggestionCard extends StatelessWidget {
  final LocationSuggestion suggestion;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const LocationSuggestionCard({
    super.key,
    required this.suggestion,
    this.onTap,
    this.onAccept,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingS,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: AppSizes.paddingS),
              _buildContent(context),
              const SizedBox(height: AppSizes.paddingS),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        _buildTypeIcon(),
        const SizedBox(width: AppSizes.paddingS),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                suggestion.title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              _buildDistanceChip(context),
            ],
          ),
        ),
        _buildUrgencyIndicator(context),
      ],
    );
  }

  Widget _buildTypeIcon() {
    IconData iconData;
    Color iconColor;

    switch (suggestion.type) {
      case SuggestionType.nearbyRequest:
        iconData = Icons.location_on;
        iconColor = AppColors.primaryBlue;
        break;
      case SuggestionType.nearbyDonor:
        iconData = Icons.person;
        iconColor = AppColors.hopeGreen;
        break;
      case SuggestionType.urgentRequest:
        iconData = Icons.priority_high;
        iconColor = AppColors.errorRed;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingS),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Icon(iconData, color: iconColor, size: 20),
    );
  }

  Widget _buildDistanceChip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.navigation, size: 12, color: AppColors.primaryBlue),
          const SizedBox(width: 4),
          Text(
            '${suggestion.distanceKm.toStringAsFixed(1)} km',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrgencyIndicator(BuildContext context) {
    if (suggestion.urgency == null) return const SizedBox.shrink();

    Color urgencyColor;
    String urgencyText;

    switch (suggestion.urgency!) {
      case RequestUrgency.critical:
        urgencyColor = AppColors.errorRed;
        urgencyText = 'Critical';
        break;
      case RequestUrgency.high:
        urgencyColor = AppColors.warningYellow;
        urgencyText = 'High';
        break;
      case RequestUrgency.medium:
        urgencyColor = AppColors.primaryBlue;
        urgencyText = 'Medium';
        break;
      case RequestUrgency.low:
        urgencyColor = AppColors.hopeGreen;
        urgencyText = 'Low';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: urgencyColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        border: Border.all(color: urgencyColor.withOpacity(0.3)),
      ),
      child: Text(
        urgencyText,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: urgencyColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          suggestion.description,
          style: Theme.of(context).textTheme.bodyMedium,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSizes.paddingS),
        _buildLocationInfo(context),
        if (suggestion.category != null) ...[
          const SizedBox(height: AppSizes.paddingS),
          _buildCategoryChip(context),
        ],
      ],
    );
  }

  Widget _buildLocationInfo(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.location_on_outlined,
          size: 16,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            suggestion.location.shortAddress,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Text(
        suggestion.category!.displayName,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.primaryGreen,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Suggested ${_getTimeAgo()}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(
                context,
              ).textTheme.bodySmall?.color?.withOpacity(0.7),
            ),
          ),
        ),
        if (onAccept != null || onReject != null) ...[
          const SizedBox(width: AppSizes.paddingS),
          if (onReject != null)
            IconButton(
              onPressed: onReject,
              icon: const Icon(Icons.close),
              iconSize: 20,
              color: AppColors.errorRed,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          if (onAccept != null)
            IconButton(
              onPressed: onAccept,
              icon: const Icon(Icons.check),
              iconSize: 20,
              color: AppColors.hopeGreen,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
        ],
      ],
    );
  }

  String _getTimeAgo() {
    final now = DateTime.now();
    final difference = now.difference(suggestion.createdAt);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}

/// Compact version of the location suggestion card
class CompactLocationSuggestionCard extends StatelessWidget {
  final LocationSuggestion suggestion;
  final VoidCallback? onTap;

  const CompactLocationSuggestionCard({
    super.key,
    required this.suggestion,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: 4,
      ),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingS),
          child: Row(
            children: [
              _buildTypeIcon(),
              const SizedBox(width: AppSizes.paddingS),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestion.title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.navigation,
                          size: 12,
                          color: AppColors.primaryBlue,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${suggestion.distanceKm.toStringAsFixed(1)} km',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.primaryBlue),
                        ),
                        const SizedBox(width: AppSizes.paddingS),
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            suggestion.location.shortAddress,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (suggestion.urgency == RequestUrgency.critical)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.priority_high,
                    size: 16,
                    color: AppColors.errorRed,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIcon() {
    IconData iconData;
    Color iconColor;

    switch (suggestion.type) {
      case SuggestionType.nearbyRequest:
        iconData = Icons.location_on;
        iconColor = AppColors.primaryBlue;
        break;
      case SuggestionType.nearbyDonor:
        iconData = Icons.person;
        iconColor = AppColors.hopeGreen;
        break;
      case SuggestionType.urgentRequest:
        iconData = Icons.priority_high;
        iconColor = AppColors.errorRed;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(iconData, color: iconColor, size: 16),
    );
  }
}
