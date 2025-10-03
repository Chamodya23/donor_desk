import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus { pending, approved, rejected, completed, cancelled }

enum RequestCategory {
  books,
  uniforms,
  ict,
  sports,
  furniture,
  specialNeeds,
  other,
}

enum RequestUrgency { low, medium, high, critical }

class RequestModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final RequestCategory category;
  final int quantity;
  final RequestUrgency urgency;
  final String location;
  final String? contactNumber;
  final List<String> imageUrls;
  final bool acceptMonetaryDonations;
  final Map<String, dynamic>? bankDetails;
  final RequestStatus status;
  final int donorCount;
  final int receivedQuantity;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RequestModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.quantity,
    required this.urgency,
    required this.location,
    this.contactNumber,
    required this.imageUrls,
    required this.acceptMonetaryDonations,
    this.bankDetails,
    required this.status,
    this.donorCount = 0,
    this.receivedQuantity = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RequestModel.fromMap(Map<String, dynamic> map) {
    return RequestModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: _getCategoryFromString(map['category']),
      quantity: map['quantity']?.toInt() ?? 0,
      urgency: _getUrgencyFromString(map['urgency']),
      location: map['location'] ?? '',
      contactNumber: map['contactNumber'],
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      acceptMonetaryDonations: map['acceptMonetaryDonations'] ?? false,
      bankDetails: map['bankDetails'],
      status: _getStatusFromString(map['status']),
      donorCount: map['donorCount']?.toInt() ?? 0,
      receivedQuantity: map['receivedQuantity']?.toInt() ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'category': category.name,
      'quantity': quantity,
      'urgency': urgency.name,
      'location': location,
      'contactNumber': contactNumber,
      'imageUrls': imageUrls,
      'acceptMonetaryDonations': acceptMonetaryDonations,
      'bankDetails': bankDetails,
      'status': status.name,
      'donorCount': donorCount,
      'receivedQuantity': receivedQuantity,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'category': category.name,
      'quantity': quantity,
      'urgency': urgency.name,
      'location': location,
      'contactNumber': contactNumber,
      'imageUrls': imageUrls,
      'acceptMonetaryDonations': acceptMonetaryDonations,
      'bankDetails': bankDetails,
      'status': status.name,
      'donorCount': donorCount,
      'receivedQuantity': receivedQuantity,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  RequestModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    RequestCategory? category,
    int? quantity,
    RequestUrgency? urgency,
    String? location,
    String? contactNumber,
    List<String>? imageUrls,
    bool? acceptMonetaryDonations,
    Map<String, dynamic>? bankDetails,
    RequestStatus? status,
    int? donorCount,
    int? receivedQuantity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      urgency: urgency ?? this.urgency,
      location: location ?? this.location,
      contactNumber: contactNumber ?? this.contactNumber,
      imageUrls: imageUrls ?? this.imageUrls,
      acceptMonetaryDonations:
          acceptMonetaryDonations ?? this.acceptMonetaryDonations,
      bankDetails: bankDetails ?? this.bankDetails,
      status: status ?? this.status,
      donorCount: donorCount ?? this.donorCount,
      receivedQuantity: receivedQuantity ?? this.receivedQuantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static RequestCategory _getCategoryFromString(String? value) {
    switch (value) {
      case 'books':
        return RequestCategory.books;
      case 'uniforms':
        return RequestCategory.uniforms;
      case 'ict':
        return RequestCategory.ict;
      case 'sports':
        return RequestCategory.sports;
      case 'furniture':
        return RequestCategory.furniture;
      case 'specialNeeds':
        return RequestCategory.specialNeeds;
      default:
        return RequestCategory.other;
    }
  }

  static RequestUrgency _getUrgencyFromString(String? value) {
    switch (value) {
      case 'low':
        return RequestUrgency.low;
      case 'medium':
        return RequestUrgency.medium;
      case 'high':
        return RequestUrgency.high;
      case 'critical':
        return RequestUrgency.critical;
      default:
        return RequestUrgency.medium;
    }
  }

  static RequestStatus _getStatusFromString(String? value) {
    switch (value) {
      case 'pending':
        return RequestStatus.pending;
      case 'approved':
        return RequestStatus.approved;
      case 'rejected':
        return RequestStatus.rejected;
      case 'completed':
        return RequestStatus.completed;
      case 'cancelled':
        return RequestStatus.cancelled;
      default:
        return RequestStatus.pending;
    }
  }
}

// Extensions for enum display names
extension RequestCategoryExtension on RequestCategory {
  String get displayName {
    switch (this) {
      case RequestCategory.books:
        return 'Books';
      case RequestCategory.uniforms:
        return 'Uniforms';
      case RequestCategory.ict:
        return 'ICT Tools';
      case RequestCategory.sports:
        return 'Sports';
      case RequestCategory.furniture:
        return 'Furniture';
      case RequestCategory.specialNeeds:
        return 'Special Needs';
      case RequestCategory.other:
        return 'Other';
    }
  }
}

extension RequestStatusExtension on RequestStatus {
  String get displayName {
    switch (this) {
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.approved:
        return 'Approved';
      case RequestStatus.rejected:
        return 'Rejected';
      case RequestStatus.completed:
        return 'Completed';
      case RequestStatus.cancelled:
        return 'Cancelled';
    }
  }
}

extension RequestUrgencyExtension on RequestUrgency {
  String get displayName {
    switch (this) {
      case RequestUrgency.low:
        return 'Low';
      case RequestUrgency.medium:
        return 'Medium';
      case RequestUrgency.high:
        return 'High';
      case RequestUrgency.critical:
        return 'Critical';
    }
  }
}
