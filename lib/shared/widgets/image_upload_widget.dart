import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';
import '../../core/services/imagebb_service.dart';

class ImageUploadWidget extends StatefulWidget {
  final List<String>? initialImageUrls;
  final Function(List<String>) onImagesChanged;
  final int maxImages;
  final String? label;
  final bool isRequired;

  const ImageUploadWidget({
    super.key,
    this.initialImageUrls,
    required this.onImagesChanged,
    this.maxImages = 5,
    this.label,
    this.isRequired = false,
  });

  @override
  State<ImageUploadWidget> createState() => _ImageUploadWidgetState();
}

class _ImageUploadWidgetState extends State<ImageUploadWidget> {
  final ImagePicker _picker = ImagePicker();
  List<String> _imageUrls = [];
  List<Uint8List> _tempImages = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialImageUrls != null) {
      _imageUrls = List.from(widget.initialImageUrls!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Image Grid
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.pureWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.borderGrey.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Upload Button
              if (_imageUrls.length + _tempImages.length < widget.maxImages)
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.trustBlue.withValues(alpha: 0.1),
                        AppColors.hopeGreen.withValues(alpha: 0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.borderGrey.withValues(alpha: 0.3),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: InkWell(
                    onTap: _isUploading ? null : _pickImages,
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isUploading)
                          const CircularProgressIndicator(
                            color: AppColors.trustBlue,
                            strokeWidth: 2,
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.trustBlue.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: AppColors.trustBlue,
                              size: 24,
                            ),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          _isUploading ? 'Uploading...' : 'Tap to add images',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.8,
                            ),
                          ),
                        ),
                        if (!_isUploading)
                          Text(
                            'Max ${widget.maxImages} images',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

              // Responsive Image Grid
              if (_imageUrls.isNotEmpty || _tempImages.isNotEmpty) ...[
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    // Calculate responsive grid parameters
                    final screenWidth = constraints.maxWidth;
                    final crossAxisCount = _getResponsiveCrossAxisCount(
                      screenWidth,
                    );
                    final spacing = _getResponsiveSpacing(screenWidth);
                    final aspectRatio = _getResponsiveAspectRatio(screenWidth);

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        childAspectRatio: aspectRatio,
                      ),
                      itemCount: _imageUrls.length + _tempImages.length,
                      itemBuilder: (context, index) {
                        if (index < _imageUrls.length) {
                          // Display uploaded images
                          return _buildResponsiveImageItem(
                            imageUrl: _imageUrls[index],
                            isUploaded: true,
                            onDelete: () => _removeImage(index),
                            screenWidth: screenWidth,
                          );
                        } else {
                          // Display temp images
                          final tempIndex = index - _imageUrls.length;
                          return _buildResponsiveImageItem(
                            imageBytes: _tempImages[tempIndex],
                            isUploaded: false,
                            onDelete: () => _removeTempImage(tempIndex),
                            screenWidth: screenWidth,
                          );
                        }
                      },
                    );
                  },
                ),
              ],
            ],
          ),
        ),

        // Upload Progress
        if (_isUploading) ...[
          const SizedBox(height: 12),
          LinearProgressIndicator(
            backgroundColor: AppColors.backgroundGrey,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.trustBlue),
          ),
        ],
      ],
    );
  }

  // Responsive helper methods
  int _getResponsiveCrossAxisCount(double screenWidth) {
    if (screenWidth < 400) return 2; // Small phones
    if (screenWidth < 600) return 3; // Medium phones
    if (screenWidth < 900) return 4; // Large phones/small tablets
    return 5; // Tablets and larger
  }

  double _getResponsiveSpacing(double screenWidth) {
    if (screenWidth < 400) return 6.0;
    if (screenWidth < 600) return 8.0;
    if (screenWidth < 900) return 10.0;
    return 12.0;
  }

  double _getResponsiveAspectRatio(double screenWidth) {
    if (screenWidth < 400) return 1.0; // Square for small screens
    if (screenWidth < 600) return 1.0; // Square for medium screens
    if (screenWidth < 900) return 1.1; // Slightly rectangular for large screens
    return 1.2; // More rectangular for tablets
  }

  double _getResponsiveBorderRadius(double screenWidth) {
    if (screenWidth < 400) return 6.0;
    if (screenWidth < 600) return 8.0;
    if (screenWidth < 900) return 10.0;
    return 12.0;
  }

  double _getResponsiveIconSize(double screenWidth) {
    if (screenWidth < 400) return 12.0;
    if (screenWidth < 600) return 16.0;
    if (screenWidth < 900) return 18.0;
    return 20.0;
  }

  Widget _buildResponsiveImageItem({
    String? imageUrl,
    Uint8List? imageBytes,
    required bool isUploaded,
    required VoidCallback onDelete,
    required double screenWidth,
  }) {
    final borderRadius = _getResponsiveBorderRadius(screenWidth);
    final iconSize = _getResponsiveIconSize(screenWidth);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.borderGrey.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          children: [
            // Responsive Image with proper constraints
            Positioned.fill(
              child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppColors.backgroundGrey,
                          child: Icon(
                            Icons.broken_image,
                            color: AppColors.textSecondary,
                            size: iconSize * 2,
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: AppColors.backgroundGrey,
                          child: Center(
                            child: SizedBox(
                              width: iconSize,
                              height: iconSize,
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
                    )
                  : Image.memory(
                      imageBytes!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
            ),

            // Delete Button
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: EdgeInsets.all(iconSize * 0.25),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close,
                    color: AppColors.pureWhite,
                    size: iconSize,
                  ),
                ),
              ),
            ),

            // Upload Status
            if (!isUploaded)
              Positioned(
                bottom: 4,
                left: 4,
                right: 4,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: iconSize * 0.4,
                    vertical: iconSize * 0.2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.trustBlue.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(iconSize * 0.3),
                  ),
                  child: Text(
                    'Uploading...',
                    style: TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: iconSize * 0.6,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        // Convert XFile to Uint8List for web compatibility
        List<Uint8List> imageBytes = [];
        for (XFile image in images) {
          final bytes = await image.readAsBytes();
          imageBytes.add(bytes);
        }

        setState(() {
          _tempImages.addAll(imageBytes);
        });

        // Upload images to ImageBB
        await _uploadImages();
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick images: $e');
    }
  }

  Future<void> _uploadImages() async {
    if (_tempImages.isEmpty) return;

    setState(() {
      _isUploading = true;
    });

    try {
      for (Uint8List imageBytes in _tempImages) {
        final imageUrl = await ImageBBService.uploadImageBytes(imageBytes);
        if (imageUrl != null) {
          _imageUrls.add(imageUrl);
        } else {
          _showErrorSnackBar('Failed to upload image');
        }
      }

      // Clear temp images
      _tempImages.clear();

      // Notify parent widget
      widget.onImagesChanged(_imageUrls);

      setState(() {});
    } catch (e) {
      _showErrorSnackBar('Upload failed: $e');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
    widget.onImagesChanged(_imageUrls);
  }

  void _removeTempImage(int index) {
    setState(() {
      _tempImages.removeAt(index);
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.errorRed,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
