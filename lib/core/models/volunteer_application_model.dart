import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum VolunteerApplicationStatus { pending, accepted, rejected, withdrawn }

class VolunteerApplicationModel {
  final String id;
  final String volunteerRequestId;
  final String volunteerId;
  final String volunteerName;
  final String volunteerEmail;
  final String volunteerPhone;
  final String volunteerArea;
  final List<String> volunteerSkills;
  final String motivation;
  final String relevantExperience;
  final VolunteerApplicationStatus status;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VolunteerApplicationModel({
    required this.id,
    required this.volunteerRequestId,
    required this.volunteerId,
    required this.volunteerName,
    required this.volunteerEmail,
    required this.volunteerPhone,
    required this.volunteerArea,
    this.volunteerSkills = const [],
    required this.motivation,
    required this.relevantExperience,
    this.status = VolunteerApplicationStatus.pending,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VolunteerApplicationModel.fromMap(Map<String, dynamic> map) {
    return VolunteerApplicationModel(
      id: map['id'] ?? '',
      volunteerRequestId: map['volunteerRequestId'] ?? '',
      volunteerId: map['volunteerId'] ?? '',
      volunteerName: map['volunteerName'] ?? '',
      volunteerEmail: map['volunteerEmail'] ?? '',
      volunteerPhone: map['volunteerPhone'] ?? '',
      volunteerArea: map['volunteerArea'] ?? '',
      volunteerSkills: List<String>.from(map['volunteerSkills'] ?? []),
      motivation: map['motivation'] ?? '',
      relevantExperience: map['relevantExperience'] ?? '',
      status: _getStatusFromString(map['status']),
      rejectionReason: map['rejectionReason'],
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
      'volunteerRequestId': volunteerRequestId,
      'volunteerId': volunteerId,
      'volunteerName': volunteerName,
      'volunteerEmail': volunteerEmail,
      'volunteerPhone': volunteerPhone,
      'volunteerArea': volunteerArea,
      'volunteerSkills': volunteerSkills,
      'motivation': motivation,
      'relevantExperience': relevantExperience,
      'status': status.value,
      'rejectionReason': rejectionReason,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'volunteerRequestId': volunteerRequestId,
      'volunteerId': volunteerId,
      'volunteerName': volunteerName,
      'volunteerEmail': volunteerEmail,
      'volunteerPhone': volunteerPhone,
      'volunteerArea': volunteerArea,
      'volunteerSkills': volunteerSkills,
      'motivation': motivation,
      'relevantExperience': relevantExperience,
      'status': status.value,
      'rejectionReason': rejectionReason,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  VolunteerApplicationModel copyWith({
    String? id,
    String? volunteerRequestId,
    String? volunteerId,
    String? volunteerName,
    String? volunteerEmail,
    String? volunteerPhone,
    String? volunteerArea,
    List<String>? volunteerSkills,
    String? motivation,
    String? relevantExperience,
    VolunteerApplicationStatus? status,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VolunteerApplicationModel(
      id: id ?? this.id,
      volunteerRequestId: volunteerRequestId ?? this.volunteerRequestId,
      volunteerId: volunteerId ?? this.volunteerId,
      volunteerName: volunteerName ?? this.volunteerName,
      volunteerEmail: volunteerEmail ?? this.volunteerEmail,
      volunteerPhone: volunteerPhone ?? this.volunteerPhone,
      volunteerArea: volunteerArea ?? this.volunteerArea,
      volunteerSkills: volunteerSkills ?? this.volunteerSkills,
      motivation: motivation ?? this.motivation,
      relevantExperience: relevantExperience ?? this.relevantExperience,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static VolunteerApplicationStatus _getStatusFromString(String? value) {
    switch (value) {
      case 'pending':
        return VolunteerApplicationStatus.pending;
      case 'accepted':
        return VolunteerApplicationStatus.accepted;
      case 'rejected':
        return VolunteerApplicationStatus.rejected;
      case 'withdrawn':
        return VolunteerApplicationStatus.withdrawn;
      default:
        return VolunteerApplicationStatus.pending;
    }
  }
}

// Extensions for enum display names and values
extension VolunteerApplicationStatusExtension on VolunteerApplicationStatus {
  String get value {
    switch (this) {
      case VolunteerApplicationStatus.pending:
        return 'pending';
      case VolunteerApplicationStatus.accepted:
        return 'accepted';
      case VolunteerApplicationStatus.rejected:
        return 'rejected';
      case VolunteerApplicationStatus.withdrawn:
        return 'withdrawn';
    }
  }

  String get displayName {
    switch (this) {
      case VolunteerApplicationStatus.pending:
        return 'Pending';
      case VolunteerApplicationStatus.accepted:
        return 'Accepted';
      case VolunteerApplicationStatus.rejected:
        return 'Rejected';
      case VolunteerApplicationStatus.withdrawn:
        return 'Withdrawn';
    }
  }

  Color get color {
    switch (this) {
      case VolunteerApplicationStatus.pending:
        return Colors.orange;
      case VolunteerApplicationStatus.accepted:
        return Colors.green;
      case VolunteerApplicationStatus.rejected:
        return Colors.red;
      case VolunteerApplicationStatus.withdrawn:
        return Colors.grey;
    }
  }
}
