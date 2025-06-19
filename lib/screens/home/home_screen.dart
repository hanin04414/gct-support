import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';
import '../tickets/tickets_screen.dart';
import '../tickets/create_ticket_screen.dart';
import '../profile/profile_screen.dart';
import '../guides/guides_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  User? _currentUser;
  String _departmentPath = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await AuthService.instance.getCurrentUser();
    if (user != null) {
      final departmentPath = await AuthService.instance.getDepartmentFullPath(user.departmentId);
      setState(() {
        _currentUser = user;
        _departmentPath = departmentPath;
      });
    }
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await AuthService.instance.logout();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  List<Widget> get _screens {
    return [
      _DashboardScreen(
        user: _currentUser,
        departmentPath: _departmentPath,
        onNavigateToTickets: () {
          setState(() {
            _currentIndex = 1;
          });
        },
      ),
      const TicketsScreen(),
      const GuidesScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('GCT Support'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Tableau de bord',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.support_agent),
            label: 'Tickets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Guides',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CreateTicketScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _DashboardScreen extends StatelessWidget {
  final User? user;
  final String departmentPath;
  final VoidCallback onNavigateToTickets;

  const _DashboardScreen({
    required this.user,
    required this.departmentPath,
    required this.onNavigateToTickets,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.primaryColor,
                        child: Text(
                          user?.firstName.substring(0, 1).toUpperCase() ?? 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bienvenue, ${user?.fullName ?? 'Utilisateur'}',
                              style: AppTheme.subheadingStyle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user?.role == UserRole.chef ? 'Chef' : 'Employé',
                              style: AppTheme.captionStyle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              departmentPath,
                              style: AppTheme.captionStyle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          const Text(
            'Actions rapides',
            style: AppTheme.subheadingStyle,
          ),
          const SizedBox(height: 16),
          
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _QuickActionCard(
                icon: Icons.add_circle,
                title: 'Nouveau ticket',
                subtitle: 'Créer un ticket de support',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CreateTicketScreen(),
                    ),
                  );
                },
              ),
              _QuickActionCard(
                icon: Icons.list_alt,
                title: 'Mes tickets',
                subtitle: 'Voir tous mes tickets',
                onTap: onNavigateToTickets,
              ),
              if (user?.role == UserRole.chef) ...[
                _QuickActionCard(
                  icon: Icons.supervisor_account,
                  title: 'Tickets département',
                  subtitle: 'Gérer les tickets du département',
                  onTap: () {
                    // Navigation vers les tickets du département
                  },
                ),
                _QuickActionCard(
                  icon: Icons.analytics,
                  title: 'Statistiques',
                  subtitle: 'Voir les statistiques',
                  onTap: () {
                    // Navigation vers les statistiques
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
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
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: AppTheme.subheadingStyle.copyWith(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTheme.captionStyle,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
