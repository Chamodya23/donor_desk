import 'package:cloud_firestore/cloud_firestore.dart';
import '../../shared/enums/donation_status.dart';

class DonationModel {
  final String id;
  final String donorId;
  final String requestId;
  final String recipientId;
  final String recipientName;
  final String itemName;
  final DonationType donationType;
  final int quantity;
  final double amount;
  final DeliveryMethod deliveryMethod;
  final DonationStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? notes;
  final String? trackingNumber;
  final String? courierService;
  final String? courierTrackingId;
  final Map<String, dynamic>? courierDetails;

  DonationModel({
    required this.id,
    required this.donorId,
    required this.requestId,
    required this.recipientId,
    required this.recipientName,
    required this.itemName,
    required this.donationType,
    required this.quantity,
    required this.amount,
    required this.deliveryMethod,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.notes,
    this.trackingNumber,
    this.courierService,
    this.courierTrackingId,
    this.courierDetails,
  });

  factory DonationModel.fromMap(Map<String, dynamic> map) {
    return DonationModel(
      id: map['id'] ?? '',
      donorId: map['donorId'] ?? '',
      requestId: map['requestId'] ?? '',
      recipientId: map['recipientId'] ?? '',
      recipientName: map['recipientName'] ?? '',
      itemName: map['itemName'] ?? '',
      donationType: _getDonationTypeFromString(map['donationType'] ?? 'items'),
      quantity: map['quantity'] ?? 0,
      amount: (map['amount'] ?? 0.0).toDouble(),
      deliveryMethod: _getDeliveryMethodFromString(
        map['deliveryMethod'] ?? 'self',
      ),
      status: _getDonationStatusFromString(map['status'] ?? 'pending'),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is Timestamp
                ? (map['createdAt'] as Timestamp).toDate()
                : map['createdAt'] as DateTime)
          : DateTime.now(),
      completedAt: map['completedAt'] != null
          ? (map['completedAt'] is Timestamp
                ? (map['completedAt'] as Timestamp).toDate()
                : map['completedAt'] as DateTime)
          : null,
      notes: map['notes'],
      trackingNumber: map['trackingNumber'],
      courierService: map['courierService'],
      courierTrackingId: map['courierTrackingId'],
      courierDetails: map['courierDetails'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'donorId': donorId,
      'requestId': requestId,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'itemName': itemName,
      'donationType': donationType.value,
      'quantity': quantity,
      'amount': amount,
      'deliveryMethod': deliveryMethod.value,
      'status': status.value,
      'createdAt': createdAt,
      'completedAt': completedAt,
      'notes': notes,
      'trackingNumber': trackingNumber,
      'courierService': courierService,
      'courierTrackingId': courierTrackingId,
      'courierDetails': courierDetails,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'donorId': donorId,
      'requestId': requestId,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'itemName': itemName,
      'donationType': donationType.value,
      'quantity': quantity,
      'amount': amount,
      'deliveryMethod': deliveryMethod.value,
      'status': status.value,
      'createdAt': FieldValue.serverTimestamp(),
      'completedAt': completedAt != null ? FieldValue.serverTimestamp() : null,
      'notes': notes,
      'trackingNumber': trackingNumber,
      'courierService': courierService,
      'courierTrackingId': courierTrackingId,
      'courierDetails': courierDetails,
    };
  }

  DonationModel copyWith({
    String? id,
    String? donorId,
    String? requestId,
    String? recipientId,
    String? recipientName,
    String? itemName,
    DonationType? donationType,
    int? quantity,
    double? amount,
    DeliveryMethod? deliveryMethod,
    DonationStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? notes,
    String? trackingNumber,
    String? courierService,
    String? courierTrackingId,
    Map<String, dynamic>? courierDetails,
  }) {
    return DonationModel(
      id: id ?? this.id,
      donorId: donorId ?? this.donorId,
      requestId: requestId ?? this.requestId,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      itemName: itemName ?? this.itemName,
      donationType: donationType ?? this.donationType,
      quantity: quantity ?? this.quantity,
      amount: amount ?? this.amount,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      courierService: courierService ?? this.courierService,
      courierTrackingId: courierTrackingId ?? this.courierTrackingId,
      courierDetails: courierDetails ?? this.courierDetails,
    );
  }

  static DonationType _getDonationTypeFromString(String value) {
    switch (value.toLowerCase()) {
      case 'items':
        return DonationType.items;
      case 'money':
        return DonationType.money;
      default:
        return DonationType.items;
    }
  }

  static DeliveryMethod _getDeliveryMethodFromString(String value) {
    switch (value.toLowerCase()) {
      case 'self':
        return DeliveryMethod.selfDelivery;
      case 'courier':
        return DeliveryMethod.courierService;
      case 'ngo':
        return DeliveryMethod.ngoPartner;
      default:
        return DeliveryMethod.selfDelivery;
    }
  }

  static DonationStatus _getDonationStatusFromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return DonationStatus.pending;
      case 'confirmed':
        return DonationStatus.confirmed;
      case 'in_transit':
        return DonationStatus.inTransit;
      case 'delivered':
        return DonationStatus.delivered;
      case 'completed':
        return DonationStatus.completed;
      case 'cancelled':
        return DonationStatus.cancelled;
      default:
        return DonationStatus.pending;
    }
  }
}

enum DonationType { items, money }

extension DonationTypeExtension on DonationType {
  String get value {
    switch (this) {
      case DonationType.items:
        return 'items';
      case DonationType.money:
        return 'money';
    }
  }

  String get displayName {
    switch (this) {
      case DonationType.items:
        return 'Items';
      case DonationType.money:
        return 'Money';
    }
  }
}

enum DeliveryMethod { selfDelivery, courierService, ngoPartner }

extension DeliveryMethodExtension on DeliveryMethod {
  String get value {
    switch (this) {
      case DeliveryMethod.selfDelivery:
        return 'self';
      case DeliveryMethod.courierService:
        return 'courier';
      case DeliveryMethod.ngoPartner:
        return 'ngo';
    }
  }

  String get displayName {
    switch (this) {
      case DeliveryMethod.selfDelivery:
        return 'Self Delivery';
      case DeliveryMethod.courierService:
        return 'Courier Service';
      case DeliveryMethod.ngoPartner:
        return 'NGO Partner';
    }
  }

  String get description {
    switch (this) {
      case DeliveryMethod.selfDelivery:
        return 'I\'ll deliver the items myself';
      case DeliveryMethod.courierService:
        return 'Use a partner delivery service (PickMe, etc.)';
      case DeliveryMethod.ngoPartner:
        return 'Our NGO partners will handle delivery';
    }
  }
}
