import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum VolunteerType {
  teachingMentorship,
  deliveryAssistance,
  communityOutreach,
}

enum Availability {
  weekdayMornings,
  weekdayAfternoons,
  weekdayEvenings,
  weekends,
}

class VolunteerModel {
  final String id;
  final String userId;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String areaDistrict;
  final VolunteerType volunteerType;
  final List<Availability> availability;
  final String additionalInformation;
  final String status; // 'pending', 'approved', 'rejected', 'active'
  final DateTime createdAt;
  final DateTime? updatedAt;

  VolunteerModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.areaDistrict,
    required this.volunteerType,
    required this.availability,
    required this.additionalInformation,
    this.status = 'pending',
    required this.createdAt,
    this.updatedAt,
  });

  factory VolunteerModel.fromMap(Map<String, dynamic> map) {
    return VolunteerModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      areaDistrict: map['areaDistrict'] ?? '',
      volunteerType: _getVolunteerTypeFromString(map['volunteerType']),
      availability: _getAvailabilityListFromStrings(map['availability'] ?? []),
      additionalInformation: map['additionalInformation'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
      updatedAt: map['updatedAt'] is Timestamp 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'areaDistrict': areaDistrict,
      'volunteerType': volunteerType.value,
      'availability': availability.map((a) => a.value).toList(),
      'additionalInformation': additionalInformation,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'areaDistrict': areaDistrict,
      'volunteerType': volunteerType.value,
      'availability': availability.map((a) => a.value).toList(),
      'additionalInformation': additionalInformation,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  VolunteerModel copyWith({
    String? id,
    String? userId,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? areaDistrict,
    VolunteerType? volunteerType,
    List<Availability>? availability,
    String? additionalInformation,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VolunteerModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      areaDistrict: areaDistrict ?? this.areaDistrict,
      volunteerType: volunteerType ?? this.volunteerType,
      availability: availability ?? this.availability,
      additionalInformation: additionalInformation ?? this.additionalInformation,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static VolunteerType _getVolunteerTypeFromString(String value) {
    switch (value) {
      case 'teaching_mentorship':
        return VolunteerType.teachingMentorship;
      case 'delivery_assistance':
        return VolunteerType.deliveryAssistance;
      case 'community_outreach':
        return VolunteerType.communityOutreach;
      default:
        return VolunteerType.teachingMentorship;
    }
  }

  static List<Availability> _getAvailabilityListFromStrings(List<dynamic> values) {
    return values.map((value) {
      switch (value) {
        case 'weekday_mornings':
          return Availability.weekdayMornings;
        case 'weekday_afternoons':
          return Availability.weekdayAfternoons;
        case 'weekday_evenings':
          return Availability.weekdayEvenings;
        case 'weekends':
          return Availability.weekends;
        default:
          return Availability.weekdayMornings;
      }
    }).toList();
  }
}

extension VolunteerTypeExtension on VolunteerType {
  String get value {
    switch (this) {
      case VolunteerType.teachingMentorship:
        return 'teaching_mentorship';
      case VolunteerType.deliveryAssistance:
        return 'delivery_assistance';
      case VolunteerType.communityOutreach:
        return 'community_outreach';
    }
  }

  String get displayName {
    switch (this) {
      case VolunteerType.teachingMentorship:
        return 'Teaching & Mentorship';
      case VolunteerType.deliveryAssistance:
        return 'Delivery Assistance';
      case VolunteerType.communityOutreach:
        return 'Community Outreach';
    }
  }

  String get description {
    switch (this) {
      case VolunteerType.teachingMentorship:
        return 'Share your knowledge with students through regular teaching or one-time workshops.';
      case VolunteerType.deliveryAssistance:
        return 'Help deliver donated items to schools and communities in need.';
      case VolunteerType.communityOutreach:
        return 'Spread awareness about educational needs and help with fundraising events.';
    }
  }

  IconData get icon {
    switch (this) {
      case VolunteerType.teachingMentorship:
        return Icons.school;
      case VolunteerType.deliveryAssistance:
        return Icons.local_shipping;
      case VolunteerType.communityOutreach:
        return Icons.favorite_border;
    }
  }
}

extension AvailabilityExtension on Availability {
  String get value {
    switch (this) {
      case Availability.weekdayMornings:
        return 'weekday_mornings';
      case Availability.weekdayAfternoons:
        return 'weekday_afternoons';
      case Availability.weekdayEvenings:
        return 'weekday_evenings';
      case Availability.weekends:
        return 'weekends';
    }
  }

  String get displayName {
    switch (this) {
      case Availability.weekdayMornings:
        return 'Weekday Mornings';
      case Availability.weekdayAfternoons:
        return 'Weekday Afternoons';
      case Availability.weekdayEvenings:
        return 'Weekday Evenings';
      case Availability.weekends:
        return 'Weekends';
    }
  }
}
