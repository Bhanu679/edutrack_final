import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

/// Root application widget with MultiProvider setup
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // AuthProvider for managing authentication state
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'Edu Track',
        debugShowCheckedModeBanner: false,
        theme: _buildAppTheme(),
        home: const AuthGateway(),
      ),
    );
  }

  /// Builds the academic light theme for the application
  ThemeData _buildAppTheme() {
    return ThemeData(
      // Color scheme
      primaryColor: const Color(0xFF4A90E2),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF4A90E2),
        secondary: const Color(0xFF26A69A),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),

      // AppBar theme with white text
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Color(0xFF4A90E2),
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),

      // ElevatedButton theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A90E2),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),

      // Card theme with rounded corners
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white,
      ),

      // BottomNavigationBar theme with selected blue
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: Color(0xFF4A90E2),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // Additional theme configurations
      useMaterial3: true,
    );
  }
}

/// Gateway widget that routes to appropriate screen based on auth state
class AuthGateway extends StatelessWidget {
  const AuthGateway({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Navigate to appropriate screen based on authentication status
        if (authProvider.user == null) {
          return const LoginScreen();
        } else {
          return const HomeScreen();
        }
      },
    );
  }
}

// ============================================================================
// PLACEHOLDER SCREENS
// ============================================================================

/// Placeholder login screen - to be implemented
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school, size: 80, color: Color(0xFF4A90E2)),
            const SizedBox(height: 24),
            const Text(
              'Welcome to Edu Track',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Login Screen - To be implemented',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // Simulate login for testing
                Provider.of<AuthProvider>(context, listen: false).login(
                  User(id: '1', name: 'Test User', email: 'test@example.com'),
                );
              },
              child: const Text('Login (Test)'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder home screen - to be implemented
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.home, size: 80, color: Color(0xFF26A69A)),
            const SizedBox(height: 24),
            Text(
              'Welcome, ${user?.name ?? "User"}!',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Home Screen - To be implemented',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PLACEHOLDER AUTHENTICATION PROVIDER
// ============================================================================

/// Authentication provider for managing user authentication state
/// This is a placeholder implementation - replace with actual authentication logic
class AuthProvider extends ChangeNotifier {
  User? _user;

  /// Current authenticated user (null if not authenticated)
  User? get user => _user;

  /// Check if user is authenticated
  bool get isAuthenticated => _user != null;

  /// Login user (placeholder implementation)
  void login(User user) {
    _user = user;
    notifyListeners();
  }

  /// Logout user
  void logout() {
    _user = null;
    notifyListeners();
  }

  /// Initialize auth state (e.g., check for saved session)
  Future<void> initialize() async {
    // TODO: Implement actual authentication initialization
    // Check for saved tokens, validate session, etc.
  }
}

/// User model (placeholder)
/// TODO: Expand with additional fields as needed
class User {
  final String id;
  final String name;
  final String email;

  User({required this.id, required this.name, required this.email});
}
