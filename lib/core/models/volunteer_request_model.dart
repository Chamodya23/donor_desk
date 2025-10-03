import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum VolunteerRequestType { teaching, mentoring, workshop }

enum VolunteerRequestStatus {
  pending,
  approved,
  inProgress,
  completed,
  cancelled,
  rejected,
}

enum VolunteerRequestUrgency { low, medium, high, critical }

class VolunteerRequestModel {
  final String id;
  final String recipientId;
  final String recipientName;
  final String recipientEmail;
  final String recipientPhone;
  final String title;
  final String description;
  final VolunteerRequestType type;
  final VolunteerRequestStatus status;
  final VolunteerRequestUrgency urgency;
  final String location;
  final String district;
  final DateTime preferredStartDate;
  final DateTime preferredEndDate;
  final int durationHours; // Total hours needed
  final int maxVolunteers; // Maximum number of volunteers needed
  final List<String> requiredSkills;
  final List<String> imageUrls;
  final List<String> appliedVolunteerIds; // IDs of volunteers who applied
  final List<String>
  selectedVolunteerIds; // IDs of volunteers who were selected
  final String additionalRequirements;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VolunteerRequestModel({
    required this.id,
    required this.recipientId,
    required this.recipientName,
    required this.recipientEmail,
    required this.recipientPhone,
    required this.title,
    required this.description,
    required this.type,
    this.status = VolunteerRequestStatus.pending,
    required this.urgency,
    required this.location,
    required this.district,
    required this.preferredStartDate,
    required this.preferredEndDate,
    required this.durationHours,
    this.maxVolunteers = 1,
    this.requiredSkills = const [],
    this.imageUrls = const [],
    this.appliedVolunteerIds = const [],
    this.selectedVolunteerIds = const [],
    this.additionalRequirements = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory VolunteerRequestModel.fromMap(Map<String, dynamic> map) {
    return VolunteerRequestModel(
      id: map['id'] ?? '',
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      recipientEmail: map['recipientEmail'] ?? '',
      recipientPhone: map['recipientPhone'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: _getTypeFromString(map['type']),
      status: _getStatusFromString(map['status']),
      urgency: _getUrgencyFromString(map['urgency']),
      location: map['location'] ?? '',
      district: map['district'] ?? '',
      preferredStartDate: map['preferredStartDate'] is Timestamp
          ? (map['preferredStartDate'] as Timestamp).toDate()
          : DateTime.now(),
      preferredEndDate: map['preferredEndDate'] is Timestamp
          ? (map['preferredEndDate'] as Timestamp).toDate()
          : DateTime.now(),
      durationHours: map['durationHours']?.toInt() ?? 0,
      maxVolunteers: map['maxVolunteers']?.toInt() ?? 1,
      requiredSkills: List<String>.from(map['requiredSkills'] ?? []),
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      appliedVolunteerIds: List<String>.from(map['appliedVolunteerIds'] ?? []),
      selectedVolunteerIds: List<String>.from(
        map['selectedVolunteerIds'] ?? [],
      ),
      additionalRequirements: map['additionalRequirements'] ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'recipientEmail': recipientEmail,
      'recipientPhone': recipientPhone,
      'title': title,
      'description': description,
      'type': type.value,
      'status': status.value,
      'urgency': urgency.value,
      'location': location,
      'district': district,
      'preferredStartDate': Timestamp.fromDate(preferredStartDate),
      'preferredEndDate': Timestamp.fromDate(preferredEndDate),
      'durationHours': durationHours,
      'maxVolunteers': maxVolunteers,
      'requiredSkills': requiredSkills,
      'imageUrls': imageUrls,
      'appliedVolunteerIds': appliedVolunteerIds,
      'selectedVolunteerIds': selectedVolunteerIds,
      'additionalRequirements': additionalRequirements,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'recipientEmail': recipientEmail,
      'recipientPhone': recipientPhone,
      'title': title,
      'description': description,
      'type': type.value,
      'status': status.value,
      'urgency': urgency.value,
      'location': location,
      'district': district,
      'preferredStartDate': Timestamp.fromDate(preferredStartDate),
      'preferredEndDate': Timestamp.fromDate(preferredEndDate),
      'durationHours': durationHours,
      'maxVolunteers': maxVolunteers,
      'requiredSkills': requiredSkills,
      'imageUrls': imageUrls,
      'appliedVolunteerIds': appliedVolunteerIds,
      'selectedVolunteerIds': selectedVolunteerIds,
      'additionalRequirements': additionalRequirements,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  VolunteerRequestModel copyWith({
    String? id,
    String? recipientId,
    String? recipientName,
    String? recipientEmail,
    String? recipientPhone,
    String? title,
    String? description,
    VolunteerRequestType? type,
    VolunteerRequestStatus? status,
    VolunteerRequestUrgency? urgency,
    String? location,
    String? district,
    DateTime? preferredStartDate,
    DateTime? preferredEndDate,
    int? durationHours,
    int? maxVolunteers,
    List<String>? requiredSkills,
    List<String>? imageUrls,
    List<String>? appliedVolunteerIds,
    List<String>? selectedVolunteerIds,
    String? additionalRequirements,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VolunteerRequestModel(
      id: id ?? this.id,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      recipientEmail: recipientEmail ?? this.recipientEmail,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      urgency: urgency ?? this.urgency,
      location: location ?? this.location,
      district: district ?? this.district,
      preferredStartDate: preferredStartDate ?? this.preferredStartDate,
      preferredEndDate: preferredEndDate ?? this.preferredEndDate,
      durationHours: durationHours ?? this.durationHours,
      maxVolunteers: maxVolunteers ?? this.maxVolunteers,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      imageUrls: imageUrls ?? this.imageUrls,
      appliedVolunteerIds: appliedVolunteerIds ?? this.appliedVolunteerIds,
      selectedVolunteerIds: selectedVolunteerIds ?? this.selectedVolunteerIds,
      additionalRequirements:
          additionalRequirements ?? this.additionalRequirements,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static VolunteerRequestType _getTypeFromString(String? value) {
    switch (value) {
      case 'teaching':
        return VolunteerRequestType.teaching;
      case 'mentoring':
        return VolunteerRequestType.mentoring;
      case 'workshop':
        return VolunteerRequestType.workshop;
      default:
        return VolunteerRequestType.teaching;
    }
  }

  static VolunteerRequestStatus _getStatusFromString(String? value) {
    switch (value) {
      case 'pending':
        return VolunteerRequestStatus.pending;
      case 'approved':
        return VolunteerRequestStatus.approved;
      case 'in_progress':
        return VolunteerRequestStatus.inProgress;
      case 'completed':
        return VolunteerRequestStatus.completed;
      case 'cancelled':
        return VolunteerRequestStatus.cancelled;
      case 'rejected':
        return VolunteerRequestStatus.rejected;
      default:
        return VolunteerRequestStatus.pending;
    }
  }

  static VolunteerRequestUrgency _getUrgencyFromString(String? value) {
    switch (value) {
      case 'low':
        return VolunteerRequestUrgency.low;
      case 'medium':
        return VolunteerRequestUrgency.medium;
      case 'high':
        return VolunteerRequestUrgency.high;
      case 'critical':
        return VolunteerRequestUrgency.critical;
      default:
        return VolunteerRequestUrgency.medium;
    }
  }
}

// Extensions for enum display names and values
extension VolunteerRequestTypeExtension on VolunteerRequestType {
  String get value {
    switch (this) {
      case VolunteerRequestType.teaching:
        return 'teaching';
      case VolunteerRequestType.mentoring:
        return 'mentoring';
      case VolunteerRequestType.workshop:
        return 'workshop';
    }
  }

  String get displayName {
    switch (this) {
      case VolunteerRequestType.teaching:
        return 'Teaching';
      case VolunteerRequestType.mentoring:
        return 'Mentoring';
      case VolunteerRequestType.workshop:
        return 'Workshop';
    }
  }

  String get description {
    switch (this) {
      case VolunteerRequestType.teaching:
        return 'Regular teaching sessions for students';
      case VolunteerRequestType.mentoring:
        return 'One-on-one or group mentoring sessions';
      case VolunteerRequestType.workshop:
        return 'Conduct workshops on specific topics';
    }
  }

  IconData get icon {
    switch (this) {
      case VolunteerRequestType.teaching:
        return Icons.school;
      case VolunteerRequestType.mentoring:
        return Icons.psychology;
      case VolunteerRequestType.workshop:
        return Icons.work;
    }
  }
}

extension VolunteerRequestStatusExtension on VolunteerRequestStatus {
  String get value {
    switch (this) {
      case VolunteerRequestStatus.pending:
        return 'pending';
      case VolunteerRequestStatus.approved:
        return 'approved';
      case VolunteerRequestStatus.inProgress:
        return 'in_progress';
      case VolunteerRequestStatus.completed:
        return 'completed';
      case VolunteerRequestStatus.cancelled:
        return 'cancelled';
      case VolunteerRequestStatus.rejected:
        return 'rejected';
    }
  }

  String get displayName {
    switch (this) {
      case VolunteerRequestStatus.pending:
        return 'Pending';
      case VolunteerRequestStatus.approved:
        return 'Approved';
      case VolunteerRequestStatus.inProgress:
        return 'In Progress';
      case VolunteerRequestStatus.completed:
        return 'Completed';
      case VolunteerRequestStatus.cancelled:
        return 'Cancelled';
      case VolunteerRequestStatus.rejected:
        return 'Rejected';
    }
  }

  Color get color {
    switch (this) {
      case VolunteerRequestStatus.pending:
        return Colors.orange;
      case VolunteerRequestStatus.approved:
        return Colors.blue;
      case VolunteerRequestStatus.inProgress:
        return Colors.purple;
      case VolunteerRequestStatus.completed:
        return Colors.green;
      case VolunteerRequestStatus.cancelled:
        return Colors.grey;
      case VolunteerRequestStatus.rejected:
        return Colors.red;
    }
  }
}

extension VolunteerRequestUrgencyExtension on VolunteerRequestUrgency {
  String get value {
    switch (this) {
      case VolunteerRequestUrgency.low:
        return 'low';
      case VolunteerRequestUrgency.medium:
        return 'medium';
      case VolunteerRequestUrgency.high:
        return 'high';
      case VolunteerRequestUrgency.critical:
        return 'critical';
    }
  }

  String get displayName {
    switch (this) {
      case VolunteerRequestUrgency.low:
        return 'Low';
      case VolunteerRequestUrgency.medium:
        return 'Medium';
      case VolunteerRequestUrgency.high:
        return 'High';
      case VolunteerRequestUrgency.critical:
        return 'Critical';
    }
  }

  Color get color {
    switch (this) {
      case VolunteerRequestUrgency.low:
        return Colors.green;
      case VolunteerRequestUrgency.medium:
        return Colors.orange;
      case VolunteerRequestUrgency.high:
        return Colors.red;
      case VolunteerRequestUrgency.critical:
        return Colors.purple;
    }
  }
}
