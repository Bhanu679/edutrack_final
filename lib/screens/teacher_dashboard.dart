import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

/// Teacher Dashboard - Main screen for teacher users
class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userName = authProvider.userName ?? 'Teacher';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await authProvider.logout();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: const Color(
                          0xFF26A69A,
                        ).withOpacity(0.1),
                        child: const Icon(
                          Icons.school,
                          size: 50,
                          color: Color(0xFF26A69A),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Welcome, $userName',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF26A69A).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF26A69A),
                            width: 2,
                          ),
                        ),
                        child: const Text(
                          'TEACHER',
                          style: TextStyle(
                            color: Color(0xFF26A69A),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Teacher Features Grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildFeatureCard(
                      context,
                      'My Classes',
                      Icons.class_,
                      Colors.blue,
                      () {},
                    ),
                    _buildFeatureCard(
                      context,
                      'Students',
                      Icons.people,
                      Colors.orange,
                      () {},
                    ),
                    _buildFeatureCard(
                      context,
                      'Assignments',
                      Icons.assignment,
                      Colors.purple,
                      () {},
                    ),
                    _buildFeatureCard(
                      context,
                      'Grades',
                      Icons.grade,
                      Colors.amber,
                      () {},
                    ),
                    _buildFeatureCard(
                      context,
                      'Attendance',
                      Icons.how_to_reg,
                      Colors.green,
                      () {},
                    ),
                    _buildFeatureCard(
                      context,
                      'Schedule',
                      Icons.schedule,
                      Colors.indigo,
                      () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
