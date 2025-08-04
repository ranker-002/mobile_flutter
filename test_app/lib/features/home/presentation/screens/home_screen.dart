import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/auth_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VaccinRappel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authService = AuthService();
              await authService.logout();
              if (context.mounted) {
                context.go('/');
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _ModuleCard(
              title: 'Tableau de bord',
              icon: Icons.dashboard,
              color: Colors.blue,
              onTap: () => context.push('/dashboard'),
            ),
            _ModuleCard(
              title: 'Rendez-vous',
              icon: Icons.calendar_today,
              color: Colors.green,
              onTap: () => context.push('/appointments'),
            ),
            _ModuleCard(
              title: 'Rappels',
              icon: Icons.notifications,
              color: Colors.orange,
              onTap: () => context.push('/reminders'),
            ),
            _ModuleCard(
              title: 'Importation',
              icon: Icons.file_upload,
              color: Colors.purple,
              onTap: () => context.push('/import'),
            ),
            _ModuleCard(
              title: 'Patients',
              icon: Icons.people,
              color: Colors.teal,
              onTap: () => context.push('/patients'),
            ),
            _ModuleCard(
              title: 'Paramètres',
              icon: Icons.settings,
              color: Colors.grey,
              onTap: () => context.push('/settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}