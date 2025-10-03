enum DonationStatus {
  pending,
  confirmed,
  inTransit,
  delivered,
  completed,
  cancelled,
}

extension DonationStatusExtension on DonationStatus {
  String get value {
    switch (this) {
      case DonationStatus.pending:
        return 'pending';
      case DonationStatus.confirmed:
        return 'confirmed';
      case DonationStatus.inTransit:
        return 'in_transit';
      case DonationStatus.delivered:
        return 'delivered';
      case DonationStatus.completed:
        return 'completed';
      case DonationStatus.cancelled:
        return 'cancelled';
    }
  }

  String get displayName {
    switch (this) {
      case DonationStatus.pending:
        return 'Pending';
      case DonationStatus.confirmed:
        return 'Confirmed';
      case DonationStatus.inTransit:
        return 'In Transit';
      case DonationStatus.delivered:
        return 'Delivered';
      case DonationStatus.completed:
        return 'Completed';
      case DonationStatus.cancelled:
        return 'Cancelled';
    }
  }
}
