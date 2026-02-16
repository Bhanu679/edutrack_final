import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Authentication service for handling user registration, login, and logout
/// using Firebase Authentication and Firestore
class AuthService {
  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get current authenticated user
  User? get currentUser => _auth.currentUser;

  /// Stream of authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Register a new user with email and password
  ///
  /// Creates user in Firebase Auth and stores additional user data in Firestore
  /// [name] - Full name of the user
  /// [email] - Email address for authentication
  /// [password] - Password for authentication
  /// [role] - User role: 'admin', 'teacher', or 'student'
  ///
  /// Returns success message or throws error message
  Future<String> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      debugPrint('Starting registration for: $email');

      // Validate role
      if (!['admin', 'teacher', 'student'].contains(role.toLowerCase())) {
        throw 'Invalid role. Must be admin, teacher, or student.';
      }

      // Validate input fields
      if (name.trim().isEmpty) {
        throw 'Name cannot be empty.';
      }

      if (email.trim().isEmpty) {
        throw 'Email cannot be empty.';
      }

      if (password.length < 6) {
        throw 'Password must be at least 6 characters.';
      }

      debugPrint('Creating Firebase Auth user...');
      // Create user in Firebase Authentication
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

      // Get the created user
      User? user = userCredential.user;

      if (user == null) {
        throw 'Failed to create user account.';
      }

      debugPrint('User created: ${user.uid}');

      // Update display name in Firebase Auth
      await user.updateDisplayName(name.trim());

      debugPrint('Saving user data to Firestore...');
      // Store additional user data in Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'role': role.toLowerCase(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Registration completed successfully');
      return 'User registered successfully!';
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
      // Handle Firebase Auth specific errors
      switch (e.code) {
        case 'email-already-in-use':
          throw 'This email is already registered. Please login instead.';
        case 'invalid-email':
          throw 'The email address is not valid.';
        case 'weak-password':
          throw 'The password is too weak. Please use a stronger password.';
        case 'operation-not-allowed':
          throw 'Email/password accounts are not enabled. Please contact support.';
        default:
          throw 'Registration failed: ${e.message ?? e.code}';
      }
    } on FirebaseException catch (e) {
      debugPrint('FirebaseException: ${e.code} - ${e.message}');
      // Handle Firestore specific errors
      throw 'Failed to save user data: ${e.message ?? e.code}';
    } catch (e) {
      debugPrint('General exception during registration: $e');
      // Handle other errors - provide detailed error message
      final errorMessage = e.toString();
      if (errorMessage.isEmpty || errorMessage == 'Error') {
        throw 'Registration failed: An unexpected error occurred. Please check your internet connection and try again.';
      }
      throw errorMessage;
    }
  }

  /// Login user with email and password
  ///
  /// [email] - User's email address
  /// [password] - User's password
  ///
  /// Returns success message or throws error message
  Future<String> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      // Validate input fields
      if (email.trim().isEmpty) {
        throw 'Email cannot be empty.';
      }

      if (password.isEmpty) {
        throw 'Password cannot be empty.';
      }

      // Sign in with Firebase Authentication
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = userCredential.user;

      if (user == null) {
        throw 'Login failed. Please try again.';
      }

      // Verify user data exists in Firestore
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        throw 'User data not found. Please contact support.';
      }

      // Update last login timestamp
      await _firestore.collection('users').doc(user.uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return 'Login successful!';
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth specific errors
      switch (e.code) {
        case 'user-not-found':
          throw 'No user found with this email. Please register first.';
        case 'wrong-password':
          throw 'Incorrect password. Please try again.';
        case 'invalid-email':
          throw 'The email address is not valid.';
        case 'user-disabled':
          throw 'This account has been disabled. Please contact support.';
        case 'too-many-requests':
          throw 'Too many failed login attempts. Please try again later.';
        case 'invalid-credential':
          throw 'Invalid email or password. Please check your credentials.';
        default:
          throw 'Login failed: ${e.message ?? 'Unknown error'}';
      }
    } on FirebaseException catch (e) {
      // Handle Firestore specific errors
      throw 'Failed to retrieve user data: ${e.message ?? 'Unknown error'}';
    } catch (e) {
      // Handle other errors
      throw e.toString();
    }
  }

  /// Logout current user
  ///
  /// Returns success message or throws error message
  Future<String> logoutUser() async {
    try {
      // Check if user is logged in
      if (_auth.currentUser == null) {
        throw 'No user is currently logged in.';
      }

      // Sign out from Firebase
      await _auth.signOut();

      return 'Logout successful!';
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth specific errors
      throw 'Logout failed: ${e.message ?? 'Unknown error'}';
    } catch (e) {
      // Handle other errors
      throw e.toString();
    }
  }

  /// Get user role from Firestore
  ///
  /// [userId] - User ID (optional, uses current user if not provided)
  ///
  /// Returns user role or null if not found
  Future<String?> getUserRole({String? userId}) async {
    try {
      String uid = userId ?? _auth.currentUser?.uid ?? '';

      if (uid.isEmpty) {
        return null;
      }

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!userDoc.exists) {
        return null;
      }

      Map<String, dynamic>? data = userDoc.data() as Map<String, dynamic>?;
      return data?['role'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// Get user data from Firestore
  ///
  /// [userId] - User ID (optional, uses current user if not provided)
  ///
  /// Returns user data map or null if not found
  Future<Map<String, dynamic>?> getUserData({String? userId}) async {
    try {
      String uid = userId ?? _auth.currentUser?.uid ?? '';

      if (uid.isEmpty) {
        return null;
      }

      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!userDoc.exists) {
        return null;
      }

      return userDoc.data() as Map<String, dynamic>?;
    } catch (e) {
      return null;
    }
  }

  /// Check if current user has admin role
  Future<bool> isAdmin() async {
    String? role = await getUserRole();
    return role?.toLowerCase() == 'admin';
  }

  /// Check if current user has teacher role
  Future<bool> isTeacher() async {
    String? role = await getUserRole();
    return role?.toLowerCase() == 'teacher';
  }

  /// Check if current user has student role
  Future<bool> isStudent() async {
    String? role = await getUserRole();
    return role?.toLowerCase() == 'student';
  }

  /// Send password reset email
  ///
  /// [email] - User's email address
  ///
  /// Returns success message or throws error message
  Future<String> sendPasswordResetEmail({required String email}) async {
    try {
      if (email.trim().isEmpty) {
        throw 'Email cannot be empty.';
      }

      await _auth.sendPasswordResetEmail(email: email.trim());

      return 'Password reset email sent! Please check your inbox.';
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw 'No user found with this email.';
        case 'invalid-email':
          throw 'The email address is not valid.';
        default:
          throw 'Failed to send reset email: ${e.message ?? 'Unknown error'}';
      }
    } catch (e) {
      throw e.toString();
    }
  }

  /// Delete user account (requires recent authentication)
  ///
  /// Returns success message or throws error message
  Future<String> deleteUserAccount() async {
    try {
      User? user = _auth.currentUser;

      if (user == null) {
        throw 'No user is currently logged in.';
      }

      String uid = user.uid;

      // Delete user data from Firestore
      await _firestore.collection('users').doc(uid).delete();

      // Delete user from Firebase Auth
      await user.delete();

      return 'Account deleted successfully.';
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw 'This operation requires recent authentication. Please logout and login again before deleting your account.';
      }
      throw 'Failed to delete account: ${e.message ?? 'Unknown error'}';
    } catch (e) {
      throw e.toString();
    }
  }
}
