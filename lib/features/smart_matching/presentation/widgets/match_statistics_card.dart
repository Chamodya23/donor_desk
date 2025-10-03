import 'package:flutter/material.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../config/app_themes.dart';
import '../../../../l10n/app_localizations.dart';

class MatchStatisticsCard extends StatelessWidget {
  final int totalMatches;
  final int acceptedMatches;
  final int pendingMatches;
  final bool isRecipient;

  const MatchStatisticsCard({
    super.key,
    required this.totalMatches,
    required this.acceptedMatches,
    required this.pendingMatches,
    required this.isRecipient,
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
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppThemes.getPrimaryColorForUser(
                context,
                isDonor: !isRecipient,
              ).withValues(alpha: 0.1),
              AppThemes.getPrimaryColorForUser(
                context,
                isDonor: !isRecipient,
              ).withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.analytics,
                    color: AppThemes.getPrimaryColorForUser(
                      context,
                      isDonor: !isRecipient,
                    ),
                    size: 20,
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Text(
                    AppLocalizations.of(context)!.matchStatistics,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingM),
              Row(
                children: [
                  Expanded(
                    child: _buildStatisticItem(
                      context,
                      AppLocalizations.of(context)!.total,
                      totalMatches.toString(),
                      Icons.list_alt,
                      AppThemes.getPrimaryColorForUser(
                        context,
                        isDonor: !isRecipient,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Expanded(
                    child: _buildStatisticItem(
                      context,
                      AppLocalizations.of(context)!.accepted,
                      acceptedMatches.toString(),
                      Icons.check_circle,
                      AppThemes.getSuccessColor(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingS),
              Row(
                children: [
                  Expanded(
                    child: _buildStatisticItem(
                      context,
                      AppLocalizations.of(context)!.pending,
                      pendingMatches.toString(),
                      Icons.pending,
                      AppThemes.getWarningColor(context),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Expanded(
                    child: _buildStatisticItem(
                      context,
                      AppLocalizations.of(context)!.rejected,
                      (totalMatches - acceptedMatches - pendingMatches)
                          .toString(),
                      Icons.cancel,
                      Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ),
              if (totalMatches > 0) ...[
                const SizedBox(height: AppSizes.paddingM),
                _buildProgressBar(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingS),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    final acceptanceRate = totalMatches > 0
        ? acceptedMatches / totalMatches
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.acceptanceRate,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            Text(
              '${(acceptanceRate * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppThemes.getSuccessColor(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: acceptanceRate,
          backgroundColor: Theme.of(context).dividerColor,
          valueColor: AlwaysStoppedAnimation<Color>(
            AppThemes.getSuccessColor(context),
          ),
          minHeight: 6,
        ),
      ],
    );
  }
}
