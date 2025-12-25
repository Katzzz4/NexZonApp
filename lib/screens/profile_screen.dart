import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;
    final isLoggedIn = user != null;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor:  Color.fromARGB(255, 13, 19, 92),
        title: const Text('PROFILE'),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/images/Logo.jpg',
            height: 18, // Atur sesuai kebutuhan
            width: 18,
          ),
      ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Header
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade800,
                border: Border.all(
                  color: Colors.blue,
                  width: 3,
                ),
              ),
              child: isLoggedIn && user!.photoURL != null
                  ? ClipOval(
                      child: Image.network(
                        user.photoURL!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.grey.shade400,
                    ),
            ),
            const SizedBox(height: 20),

            if (isLoggedIn) ...[
              // User Info jika login
              Text(
                user.displayName ?? 'User',
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                user.email ?? '',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified,
                      color: Colors.green.shade400,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Verified Account',
                      style: TextStyle(
                        color: Colors.green.shade400,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Jika belum login
              const Text(
                'Guest User',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Login untuk mengakses fitur lengkap',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],

            const SizedBox(height: 40),

            // Menu Options
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2C),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  if (!isLoggedIn) ...[
                    _buildMenuItem(
                      icon: Icons.login,
                      title: 'Login',
                      color: Colors.blue,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => LoginScreen()),
                        );
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.person_add,
                      title: 'Register',
                      color: Colors.green,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>  RegisterScreen()),
                        );
                      },
                    ),
                  ] else ...[
                    _buildMenuItem(
                      icon: Icons.bookmark,
                      title: 'Bookmarks',
                      color: Colors.yellow.shade700,
                      onTap: () {
                        Navigator.pushNamed(context, '/bookmarks');
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.history,
                      title: 'Reading History',
                      color: Colors.purple,
                      onTap: () {
                        // Navigate to history
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.notifications,
                      title: 'Notifications',
                      color: Colors.orange,
                      onTap: () {
                        // Navigate to notifications
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.settings,
                      title: 'Settings',
                      color: Colors.grey,
                      onTap: () {
                        // Navigate to settings
                      },
                    ),
                    _buildMenuItem(
                      icon: Icons.logout,
                      title: 'Logout',
                      color: Colors.red,
                      onTap: () async {
                        await authService.logout();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Berhasil logout'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                    ),
                  ],
                  _buildMenuItem(
                    icon: Icons.help,
                    title: 'Help & Support',
                    color: Colors.blue.shade300,
                    onTap: () {
                      // Navigate to help
                    },
                  ),
                  _buildMenuItem(
                    icon: Icons.info,
                    title: 'About App',
                    color: Colors.teal,
                    onTap: () {
                      // Navigate to about
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // App Version
            Text(
              'Nexzon Esports v1.0.0',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }
}