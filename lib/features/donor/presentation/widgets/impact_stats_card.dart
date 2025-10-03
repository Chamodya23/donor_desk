import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../config/app_themes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';
import '../../../../core/repositories/donation_repository.dart';

class ImpactStatsCard extends StatefulWidget {
  const ImpactStatsCard({super.key});

  @override
  State<ImpactStatsCard> createState() => _ImpactStatsCardState();
}

class _ImpactStatsCardState extends State<ImpactStatsCard> {
  final DonationRepository _donationRepository = DonationRepository();

  Map<String, dynamic> _stats = {
    'totalDonations': 0,
    'completedDonations': 0,
    'totalAmount': 0.0,
    'totalItems': 0,
    'uniqueRecipients': 0,
  };

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadImpactStats();
  }

  Future<void> _loadImpactStats() async {
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        final donationStats = await _donationRepository.getDonationStats(
          authState.user.id,
          'donor',
        );

        // Get unique recipients count
        final donations = await _donationRepository.getDonorDonations(
          authState.user.id,
        );
        final uniqueRecipients = donations
            .map((d) => d.recipientId)
            .toSet()
            .length;

        setState(() {
          _stats = {...donationStats, 'uniqueRecipients': uniqueRecipients};
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive padding based on screen size
        final screenWidth = constraints.maxWidth;
        final padding = screenWidth < 350
            ? AppSizes.paddingS
            : AppSizes.paddingM;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppThemes.getPrimaryGradient(context, isDonor: true),
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.trending_up,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 24,
                  ),
                  const SizedBox(width: AppSizes.paddingS),
                  Text(
                    AppLocalizations.of(context)!.yourImpact,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.paddingM),
              if (_isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final screenWidth = constraints.maxWidth;

                    // For very small screens, use a single column layout
                    if (screenWidth < 300) {
                      return Column(
                        children: [
                          _ImpactStatItem(
                            value: _stats['totalDonations'].toString(),
                            label: AppLocalizations.of(context)!.totalDonations,
                            icon: Icons.favorite,
                          ),
                          const SizedBox(height: AppSizes.paddingS),
                          _ImpactStatItem(
                            value: _stats['completedDonations'].toString(),
                            label: AppLocalizations.of(
                              context,
                            )!.completedDonations,
                            icon: Icons.check_circle,
                          ),
                          const SizedBox(height: AppSizes.paddingS),
                          _ImpactStatItem(
                            value: _stats['uniqueRecipients'].toString(),
                            label: AppLocalizations.of(context)!.schoolsHelped,
                            icon: Icons.school,
                          ),
                          const SizedBox(height: AppSizes.paddingS),
                          _ImpactStatItem(
                            value: _stats['totalItems'].toString(),
                            label: AppLocalizations.of(context)!.itemsDonated,
                            icon: Icons.inventory,
                          ),
                        ],
                      );
                    }

                    // Calculate responsive aspect ratio based on screen width
                    double aspectRatio;

                    if (screenWidth < 350) {
                      // Very small screens
                      aspectRatio = 3.2;
                    } else if (screenWidth < 400) {
                      // Small screens
                      aspectRatio = 3.0;
                    } else {
                      // Normal and large screens
                      aspectRatio = 2.8;
                    }

                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: AppSizes.paddingS,
                      mainAxisSpacing: AppSizes.paddingS,
                      childAspectRatio: aspectRatio,
                      children: [
                        _ImpactStatItem(
                          value: _stats['totalDonations'].toString(),
                          label: AppLocalizations.of(context)!.totalDonations,
                          icon: Icons.favorite,
                        ),
                        _ImpactStatItem(
                          value: _stats['completedDonations'].toString(),
                          label: AppLocalizations.of(
                            context,
                          )!.completedDonations,
                          icon: Icons.check_circle,
                        ),
                        _ImpactStatItem(
                          value: _stats['uniqueRecipients'].toString(),
                          label: AppLocalizations.of(context)!.schoolsHelped,
                          icon: Icons.school,
                        ),
                        _ImpactStatItem(
                          value: _stats['totalItems'].toString(),
                          label: AppLocalizations.of(context)!.itemsDonated,
                          icon: Icons.inventory,
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ImpactStatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _ImpactStatItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive sizing based on available space
        final isSmallScreen = constraints.maxWidth < 160;
        final iconSize = isSmallScreen ? 14.0 : 16.0;
        final valueFontSize = isSmallScreen ? 14.0 : 16.0;
        final labelFontSize = isSmallScreen ? 9.0 : 10.0;
        final padding = isSmallScreen ? 6.0 : 8.0;

        return Container(
          padding: EdgeInsets.symmetric(horizontal: padding, vertical: padding),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.onPrimary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.onPrimary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: Theme.of(context).colorScheme.onPrimary,
                size: iconSize,
              ),
              SizedBox(height: isSmallScreen ? 1 : 2),
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(height: isSmallScreen ? 0.5 : 1),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: labelFontSize,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
