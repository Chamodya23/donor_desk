import 'package:cloud_firestore/cloud_firestore.dart';

enum AdvertisementStatus { active, inactive, expired, pending, rejected }

enum AdvertisementType { donation, event, announcement, promotion, other }

class AdvertisementModel {
  final String id;
  final String donorId;
  final String donorName;
  final String title;
  final String description;
  final String? imageUrl;
  final List<String> imageUrls;
  final AdvertisementType type;
  final AdvertisementStatus status;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final Map<String, dynamic>? metadata;
  final int viewCount;
  final int clickCount;

  AdvertisementModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.title,
    required this.description,
    this.imageUrl,
    this.imageUrls = const [],
    required this.type,
    required this.status,
    required this.createdAt,
    this.expiresAt,
    this.metadata,
    this.viewCount = 0,
    this.clickCount = 0,
  });

  factory AdvertisementModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdvertisementModel(
      id: doc.id,
      donorId: data['donorId'] ?? '',
      donorName: data['donorName'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      type: AdvertisementType.values.firstWhere(
        (e) => e.toString().split('.').last == data['type'],
        orElse: () => AdvertisementType.other,
      ),
      status: AdvertisementStatus.values.firstWhere(
        (e) => e.toString().split('.').last == data['status'],
        orElse: () => AdvertisementStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiresAt: data['expiresAt'] != null
          ? (data['expiresAt'] as Timestamp).toDate()
          : null,
      metadata: data['metadata'],
      viewCount: data['viewCount'] ?? 0,
      clickCount: data['clickCount'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'donorId': donorId,
      'donorName': donorName,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'imageUrls': imageUrls,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
      'metadata': metadata,
      'viewCount': viewCount,
      'clickCount': clickCount,
    };
  }

  AdvertisementModel copyWith({
    String? id,
    String? donorId,
    String? donorName,
    String? title,
    String? description,
    String? imageUrl,
    List<String>? imageUrls,
    AdvertisementType? type,
    AdvertisementStatus? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    Map<String, dynamic>? metadata,
    int? viewCount,
    int? clickCount,
  }) {
    return AdvertisementModel(
      id: id ?? this.id,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      type: type ?? this.type,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      metadata: metadata ?? this.metadata,
      viewCount: viewCount ?? this.viewCount,
      clickCount: clickCount ?? this.clickCount,
    );
  }

  // Extensions for enum display names
  static String getTypeDisplayName(AdvertisementType type) {
    switch (type) {
      case AdvertisementType.donation:
        return 'Donation';
      case AdvertisementType.event:
        return 'Event';
      case AdvertisementType.announcement:
        return 'Announcement';
      case AdvertisementType.promotion:
        return 'Promotion';
      case AdvertisementType.other:
        return 'Other';
    }
  }

  static String getStatusDisplayName(AdvertisementStatus status) {
    switch (status) {
      case AdvertisementStatus.active:
        return 'Active';
      case AdvertisementStatus.inactive:
        return 'Inactive';
      case AdvertisementStatus.expired:
        return 'Expired';
      case AdvertisementStatus.pending:
        return 'Pending';
      case AdvertisementStatus.rejected:
        return 'Rejected';
    }
  }

  bool get isActive => status == AdvertisementStatus.active;
  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get canBeViewed => isActive && !isExpired;
}
