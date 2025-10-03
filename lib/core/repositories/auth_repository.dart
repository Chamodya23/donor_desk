import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../../features/authentication/data/datasources/auth_datasource.dart';
import '../../shared/enums/user_type.dart';

class AuthRepository {
  final AuthDataSource _authDataSource = AuthDataSource();

  // Get current user
  User? get currentUser => _authDataSource.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _authDataSource.authStateChanges;

  // Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return await _authDataSource.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Create user with email and password
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required UserType userType,
  }) async {
    return await _authDataSource.createUserWithEmailAndPassword(
      email: email,
      password: password,
      name: name,
      userType: userType,
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _authDataSource.signOut();
  }

  // Get user profile
  Future<UserModel?> getUserProfile(String userId) async {
    return await _authDataSource.getUserProfile(userId);
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    await _authDataSource.updateUserProfile(userId: userId, data: data);
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _authDataSource.sendPasswordResetEmail(email);
  }

  // Delete user account
  Future<void> deleteUserAccount() async {
    await _authDataSource.deleteUserAccount();
  }

  // Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  // Get current user ID
  String? get currentUserId => currentUser?.uid;
}
