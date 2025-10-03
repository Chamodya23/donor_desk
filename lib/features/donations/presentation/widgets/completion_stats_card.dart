import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../config/app_themes.dart';

class CompletionStatsCard extends StatelessWidget {
  final Map<String, int> stats;
  final bool isDonor;

  const CompletionStatsCard({
    super.key,
    required this.stats,
    required this.isDonor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isDonor ? Icons.volunteer_activism : Icons.receipt_long,
                  color: AppThemes.getPrimaryColorForUser(
                    context,
                    isDonor: isDonor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isDonor
                      ? AppLocalizations.of(context)!.donationStats
                      : AppLocalizations.of(context)!.requestStats,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildStatsGrid(context),
            const SizedBox(height: 16),
            _buildCompletionRate(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    final statsList = isDonor
        ? _getDonorStatsList(context)
        : _getRecipientStatsList(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: statsList.length,
      itemBuilder: (context, index) {
        final stat = statsList[index];
        return _buildStatItem(context, stat);
      },
    );
  }

  Widget _buildStatItem(BuildContext context, Map<String, dynamic> stat) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: stat['color'].withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: stat['color'].withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            stat['value'].toString(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: stat['color'],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stat['label'],
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionRate(BuildContext context) {
    final completionRate = stats['completionRate'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.completionRate,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
            Text(
              '$completionRate%',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppThemes.getPrimaryColorForUser(
                  context,
                  isDonor: isDonor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: completionRate / 100,
          backgroundColor: Theme.of(
            context,
          ).colorScheme.outline.withValues(alpha: 0.2),
          valueColor: AlwaysStoppedAnimation<Color>(
            AppThemes.getPrimaryColorForUser(context, isDonor: isDonor),
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getDonorStatsList(BuildContext context) {
    return [
      {
        'label': AppLocalizations.of(context)!.totalDonations,
        'value': stats['total'] ?? 0,
        'color': Colors.blue,
      },
      {
        'label': AppLocalizations.of(context)!.completed,
        'value': stats['completed'] ?? 0,
        'color': Colors.green,
      },
      {
        'label': AppLocalizations.of(context)!.pending,
        'value': stats['pending'] ?? 0,
        'color': Colors.orange,
      },
      {
        'label': AppLocalizations.of(context)!.inTransit,
        'value': stats['inTransit'] ?? 0,
        'color': Colors.purple,
      },
    ];
  }

  List<Map<String, dynamic>> _getRecipientStatsList(BuildContext context) {
    return [
      {
        'label': AppLocalizations.of(context)!.totalRequests,
        'value': stats['total'] ?? 0,
        'color': Colors.blue,
      },
      {
        'label': AppLocalizations.of(context)!.completed,
        'value': stats['completed'] ?? 0,
        'color': Colors.green,
      },
      {
        'label': AppLocalizations.of(context)!.pending,
        'value': stats['pending'] ?? 0,
        'color': Colors.orange,
      },
      {
        'label': AppLocalizations.of(context)!.approved,
        'value': stats['approved'] ?? 0,
        'color': Colors.teal,
      },
    ];
  }
}
