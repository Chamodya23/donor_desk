enum UserType {
  donor,
  recipient,
}

extension UserTypeExtension on UserType {
  String get displayName {
    switch (this) {
      case UserType.donor:
        return 'Donor';
      case UserType.recipient:
        return 'Recipient';
    }
  }

  String get firestoreValue {
    switch (this) {
      case UserType.donor:
        return 'donor';
      case UserType.recipient:
        return 'recipient';
    }
  }
}



