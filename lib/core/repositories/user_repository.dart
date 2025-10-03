import '../models/user_model.dart';
import '../exceptions/firestore_exception.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw FirestoreException(
        'Failed to get user: ${e.toString()}',
        code: 'GET_USER_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Create a new user
  Future<UserModel> createUser(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.id).set(user.toMap());
      return user;
    } catch (e) {
      throw FirestoreException(
        'Failed to create user: ${e.toString()}',
        code: 'CREATE_USER_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Update user
  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.id).update(user.toMap());
    } catch (e) {
      throw FirestoreException(
        'Failed to update user: ${e.toString()}',
        code: 'UPDATE_USER_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Delete user
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
    } catch (e) {
      throw FirestoreException(
        'Failed to delete user: ${e.toString()}',
        code: 'DELETE_USER_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get all users
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to get users: ${e.toString()}',
        code: 'GET_USERS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get users by type
  Future<List<UserModel>> getUsersByType(String userType) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('userType', isEqualTo: userType)
          .get();
      return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to get users by type: ${e.toString()}',
        code: 'GET_USERS_BY_TYPE_ERROR',
        details: e.toString(),
      );
    }
  }
}
