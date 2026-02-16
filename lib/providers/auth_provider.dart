import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  // Services
  final AuthService _authService = AuthService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // State variables
  User? _firebaseUser;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  /// Getters
  User? get firebaseUser => _firebaseUser;
  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _firebaseUser != null;

  String? get userRole => _userData?['role'] as String?;
  String? get userName => _userData?['name'] as String?;
  String? get userEmail => _firebaseUser?.email;

  /// Constructor
  AuthProvider() {
    _initializeAuthListener();
  }

  /// Listen to Firebase auth state changes
  void _initializeAuthListener() {
    _auth.authStateChanges().listen((User? user) async {
      _firebaseUser = user;

      if (user != null) {
        await _fetchUserData(user.uid);
      } else {
        _userData = null;
      }

      _isLoading = false;
      notifyListeners();
    });
  }

  /// Fetch user data from Firestore
  Future<void> _fetchUserData(String uid) async {
    try {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        _userData = userDoc.data() as Map<String, dynamic>?;
      } else {
        _userData = null;
      }
    } catch (e) {
      debugPrint('Error fetching user data: $e');
      _userData = null;
    }
  }

  /// Register user
  Future<String> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      String result = await _authService.registerUser(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      return result;
    } catch (e) {
      debugPrint('Registration error: $e');
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners(); // 🔥 IMPORTANT FIX
    }
  }

  /// Login user
  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      String result = await _authService.loginUser(
        email: email,
        password: password,
      );

      return result;
    } catch (e) {
      debugPrint('Login error: $e');
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners(); // 🔥 IMPORTANT FIX
    }
  }

  /// Logout user
  Future<String> logout() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.logoutUser();
      return "Logout successful";
    } catch (e) {
      debugPrint('Logout error: $e');
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners(); // 🔥 IMPORTANT FIX
    }
  }

  /// Refresh user data manually
  Future<void> refreshUserData() async {
    if (_firebaseUser != null) {
      await _fetchUserData(_firebaseUser!.uid);
      notifyListeners();
    }
  }

  /// Role checks
  bool get isAdmin => userRole?.toLowerCase() == 'admin';
  bool get isTeacher => userRole?.toLowerCase() == 'teacher';
  bool get isStudent => userRole?.toLowerCase() == 'student';
}
