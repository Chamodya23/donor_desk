import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../shared/constants/app_sizes.dart';
import '../../../../core/models/advertisement_model.dart';
import '../bloc/advertisement_bloc.dart';
import '../bloc/advertisement_event.dart';
import '../bloc/advertisement_state.dart';

class AdvertisementSlider extends StatefulWidget {
  const AdvertisementSlider({super.key});

  @override
  State<AdvertisementSlider> createState() => _AdvertisementSliderState();
}

class _AdvertisementSliderState extends State<AdvertisementSlider> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _loadAdvertisements();
  }

  void _loadAdvertisements() {
    context.read<AdvertisementBloc>().add(LoadActiveAdvertisementsRequested());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdvertisementBloc, AdvertisementState>(
      listener: (context, state) {
        if (state is AdvertisementFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is AdvertisementLoading) {
          return _buildLoadingState();
        } else if (state is ActiveAdvertisementsLoaded) {
          if (state.advertisements.isEmpty) {
            return _buildEmptyState();
          }
          return _buildAdvertisementSlider(state.advertisements);
        } else if (state is AdvertisementFailure) {
          return _buildErrorState(state.message);
        }
        return _buildLoadingState();
      },
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: AppSizes.paddingM),
            Text(
              'No advertisements available',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.paddingL),
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.errorRed,
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              'Error loading advertisements',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: AppSizes.paddingS),
            TextButton(
              onPressed: _loadAdvertisements,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvertisementSlider(List<AdvertisementModel> advertisements) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            // Calculate responsive height based on screen width
            final screenWidth = constraints.maxWidth;
            final height = _getResponsiveAdHeight(screenWidth);
            final margin = _getResponsiveMargin(screenWidth);

            return Container(
              height: height,
              margin: EdgeInsets.symmetric(horizontal: margin),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                  // Increment view count when advertisement is viewed
                  context.read<AdvertisementBloc>().add(
                    IncrementViewCountRequested(advertisements[index].id),
                  );
                },
                itemCount: advertisements.length,
                itemBuilder: (context, index) {
                  return _buildResponsiveAdvertisementCard(
                    advertisements[index],
                    screenWidth,
                  );
                },
              ),
            );
          },
        ),
        if (advertisements.length > 1) ...[
          const SizedBox(height: AppSizes.paddingM),
          _buildPageIndicator(advertisements.length),
        ],
      ],
    );
  }

  // Responsive helper methods
  double _getResponsiveAdHeight(double screenWidth) {
    if (screenWidth < 400) return 160.0; // Small phones
    if (screenWidth < 600) return 180.0; // Medium phones
    if (screenWidth < 900) return 200.0; // Large phones/small tablets
    return 220.0; // Tablets and larger
  }

  double _getResponsiveMargin(double screenWidth) {
    if (screenWidth < 400) return 12.0; // Small phones
    if (screenWidth < 600) return 16.0; // Medium phones
    if (screenWidth < 900) return 20.0; // Large phones/small tablets
    return 24.0; // Tablets and larger
  }

  double _getResponsiveBorderRadius(double screenWidth) {
    if (screenWidth < 400) return 8.0;
    if (screenWidth < 600) return 10.0;
    if (screenWidth < 900) return 12.0;
    return 14.0;
  }

  double _getResponsiveFontSize(
    double screenWidth, {
    required double baseSize,
  }) {
    if (screenWidth < 400) return baseSize * 0.85;
    if (screenWidth < 600) return baseSize;
    if (screenWidth < 900) return baseSize * 1.1;
    return baseSize * 1.2;
  }

  Color _getStatusColor(AdvertisementStatus status) {
    switch (status) {
      case AdvertisementStatus.active:
        return AppColors.primaryGreen;
      case AdvertisementStatus.pending:
        return AppColors.warningOrange;
      case AdvertisementStatus.expired:
        return AppColors.textSecondary;
      case AdvertisementStatus.inactive:
        return AppColors.primaryBlue;
      case AdvertisementStatus.rejected:
        return AppColors.errorRed;
    }
  }

  String _getStatusText(AdvertisementStatus status) {
    switch (status) {
      case AdvertisementStatus.active:
        return 'Active';
      case AdvertisementStatus.pending:
        return 'Pending';
      case AdvertisementStatus.expired:
        return 'Expired';
      case AdvertisementStatus.inactive:
        return 'Inactive';
      case AdvertisementStatus.rejected:
        return 'Rejected';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Widget _buildResponsiveAdvertisementCard(
    AdvertisementModel advertisement,
    double screenWidth,
  ) {
    final borderRadius = _getResponsiveBorderRadius(screenWidth);
    final titleFontSize = _getResponsiveFontSize(screenWidth, baseSize: 16.0);
    final subtitleFontSize = _getResponsiveFontSize(
      screenWidth,
      baseSize: 14.0,
    );
    final padding = screenWidth < 400 ? 8.0 : 12.0;

    return GestureDetector(
      onTap: () {
        // Increment click count when advertisement is clicked
        context.read<AdvertisementBloc>().add(
          IncrementClickCountRequested(advertisement.id),
        );
        _showAdvertisementDetails(advertisement);
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: padding * 0.5),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section with proper constraints
            if (advertisement.imageUrls.isNotEmpty ||
                advertisement.imageUrl != null)
              Expanded(
                flex: 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(borderRadius),
                    topRight: Radius.circular(borderRadius),
                  ),
                  child: _buildResponsiveImageSection(
                    advertisement,
                    screenWidth,
                  ),
                ),
              ),

            // Content section with responsive padding
            Expanded(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Title
                    Text(
                      advertisement.title,
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Subtitle
                    Text(
                      advertisement.description,
                      style: TextStyle(
                        fontSize: subtitleFontSize,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Status and date
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: padding * 0.5,
                            vertical: padding * 0.25,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              advertisement.status,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _getStatusText(advertisement.status),
                            style: TextStyle(
                              fontSize: subtitleFontSize * 0.8,
                              color: _getStatusColor(advertisement.status),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          _formatDate(advertisement.createdAt),
                          style: TextStyle(
                            fontSize: subtitleFontSize * 0.8,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponsiveImageSection(
    AdvertisementModel advertisement,
    double screenWidth,
  ) {
    // If there are multiple images, show them in a PageView
    if (advertisement.imageUrls.isNotEmpty) {
      return PageView.builder(
        itemCount: advertisement.imageUrls.length,
        itemBuilder: (context, index) {
          return Image.network(
            advertisement.imageUrls[index],
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: AppColors.backgroundGrey,
                child: Icon(
                  Icons.image_not_supported,
                  size: screenWidth < 400 ? 32 : 48,
                  color: AppColors.textSecondary,
                ),
              );
            },
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: AppColors.backgroundGrey,
                child: Center(
                  child: SizedBox(
                    width: screenWidth < 400 ? 24 : 32,
                    height: screenWidth < 400 ? 24 : 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.trustBlue,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }

    // Fallback to single image
    if (advertisement.imageUrl != null) {
      return Image.network(
        advertisement.imageUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: AppColors.backgroundGrey,
            child: Icon(
              Icons.image_not_supported,
              size: screenWidth < 400 ? 32 : 48,
              color: AppColors.textSecondary,
            ),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppColors.backgroundGrey,
            child: Center(
              child: SizedBox(
                width: screenWidth < 400 ? 24 : 32,
                height: screenWidth < 400 ? 24 : 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.trustBlue,
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // No images available
    return Container(
      color: AppColors.backgroundGrey,
      child: Icon(
        Icons.image_not_supported,
        size: screenWidth < 400 ? 32 : 48,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildPageIndicator(int totalPages) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPages, (index) {
        return Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentPage == index
                ? AppColors.primaryBlue
                : AppColors.borderGrey,
          ),
        );
      }),
    );
  }

  Color _getTypeColor(AdvertisementType type) {
    switch (type) {
      case AdvertisementType.donation:
        return AppColors.primaryGreen;
      case AdvertisementType.event:
        return AppColors.primaryOrange;
      case AdvertisementType.announcement:
        return AppColors.primaryBlue;
      case AdvertisementType.promotion:
        return AppColors.primaryPurple;
      case AdvertisementType.other:
        return AppColors.textSecondary;
    }
  }

  Widget _buildDetailImageSection(AdvertisementModel advertisement) {
    if (advertisement.imageUrls.isNotEmpty) {
      return SizedBox(
        height: 200,
        child: PageView.builder(
          itemCount: advertisement.imageUrls.length,
          itemBuilder: (context, index) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusS),
              child: Image.network(
                advertisement.imageUrls[index],
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.backgroundGrey,
                    child: const Icon(
                      Icons.image_not_supported,
                      size: 48,
                      color: AppColors.textSecondary,
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
    }

    if (advertisement.imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        child: Image.network(
          advertisement.imageUrl!,
          width: double.infinity,
          height: 150,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.backgroundGrey,
              child: const Icon(
                Icons.image_not_supported,
                size: 48,
                color: AppColors.textSecondary,
              ),
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }

  void _showAdvertisementDetails(AdvertisementModel advertisement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(advertisement.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (advertisement.imageUrls.isNotEmpty ||
                advertisement.imageUrl != null) ...[
              _buildDetailImageSection(advertisement),
              const SizedBox(height: AppSizes.paddingM),
            ],
            Text(advertisement.description),
            const SizedBox(height: AppSizes.paddingM),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingS,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getTypeColor(
                      advertisement.type,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusS),
                  ),
                  child: Text(
                    AdvertisementModel.getTypeDisplayName(advertisement.type),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getTypeColor(advertisement.type),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'By: ${advertisement.donorName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
