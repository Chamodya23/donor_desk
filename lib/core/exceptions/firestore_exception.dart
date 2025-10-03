class FirestoreException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const FirestoreException(this.message, {this.code, this.details});

  @override
  String toString() {
    return 'FirestoreException: $message${code != null ? ' (Code: $code)' : ''}';
  }
}
