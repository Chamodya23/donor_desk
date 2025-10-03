import 'package:flutter/material.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../config/app_themes.dart';
import '../../../../l10n/app_localizations.dart';
import '../screens/smart_matching_suggestions_screen.dart';

class SmartMatchingButton extends StatelessWidget {
  final String userId;
  final bool isRecipient;
  final bool isCompact;

  const SmartMatchingButton({
    super.key,
    required this.userId,
    required this.isRecipient,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return IconButton(
        onPressed: () => _navigateToSmartMatching(context),
        icon: Icon(
          Icons.auto_awesome,
          color: AppThemes.getPrimaryColorForUser(
            context,
            isDonor: !isRecipient,
          ),
        ),
        tooltip: AppLocalizations.of(context)!.smartMatchingSuggestions,
      );
    }

    return ElevatedButton.icon(
      onPressed: () => _navigateToSmartMatching(context),
      icon: const Icon(Icons.auto_awesome, size: 16),
      label: Text(
        AppLocalizations.of(context)!.smartMatchingSuggestions,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppThemes.getPrimaryColorForUser(
          context,
          isDonor: !isRecipient,
        ),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingS,
          vertical: AppSizes.paddingXS,
        ),
        minimumSize: const Size(0, 36),
      ),
    );
  }

  void _navigateToSmartMatching(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SmartMatchingSuggestionsScreen(
          userId: userId,
          isRecipient: isRecipient,
        ),
      ),
    );
  }
}

class SmartMatchingFloatingActionButton extends StatelessWidget {
  final String userId;
  final bool isRecipient;

  const SmartMatchingFloatingActionButton({
    super.key,
    required this.userId,
    required this.isRecipient,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _navigateToSmartMatching(context),
      icon: const Icon(Icons.auto_awesome, size: 18),
      label: Text(
        AppLocalizations.of(context)!.smartMatchingSuggestions,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      backgroundColor: AppThemes.getPrimaryColorForUser(
        context,
        isDonor: !isRecipient,
      ),
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      extendedPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      extendedIconLabelSpacing: 6,
    );
  }

  void _navigateToSmartMatching(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SmartMatchingSuggestionsScreen(
          userId: userId,
          isRecipient: isRecipient,
        ),
      ),
    );
  }
}

class SmartMatchingCard extends StatelessWidget {
  final String userId;
  final bool isRecipient;
  final VoidCallback? onGenerateMatches;

  const SmartMatchingCard({
    super.key,
    required this.userId,
    required this.isRecipient,
    this.onGenerateMatches,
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
                    Icons.auto_awesome,
                    color: AppThemes.getPrimaryColorForUser(
                      context,
                      isDonor: !isRecipient,
                    ),
                    size: 24,
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.smartMatchingSuggestions,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingS),
              Text(
                isRecipient
                    ? AppLocalizations.of(
                        context,
                      )!.noMatchingDonationsDescription
                    : AppLocalizations.of(
                        context,
                      )!.noMatchingRequestsDescription,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: AppSizes.paddingM),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onGenerateMatches,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: Text(AppLocalizations.of(context)!.refresh),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppThemes.getPrimaryColorForUser(
                          context,
                          isDonor: !isRecipient,
                        ),
                        side: BorderSide(
                          color: AppThemes.getPrimaryColorForUser(
                            context,
                            isDonor: !isRecipient,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _navigateToSmartMatching(context),
                      icon: const Icon(Icons.visibility, size: 16),
                      label: Text(AppLocalizations.of(context)!.viewStatistics),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppThemes.getPrimaryColorForUser(
                          context,
                          isDonor: !isRecipient,
                        ),
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToSmartMatching(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SmartMatchingSuggestionsScreen(
          userId: userId,
          isRecipient: isRecipient,
        ),
      ),
    );
  }
}
