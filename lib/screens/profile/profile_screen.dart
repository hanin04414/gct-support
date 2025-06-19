import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/ticket_service.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _currentUser;
  String _departmentPath = '';
  Map<String, dynamic>? _statistics;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await AuthService.instance.getCurrentUser();
      if (user != null) {
        final departmentPath = await AuthService.instance.getDepartmentFullPath(user.departmentId);

        Map<String, dynamic>? stats;
        if (user.role == UserRole.chef) {
          stats = await TicketService.instance.getTicketStatistics(user.departmentId);
        }

        setState(() {
          _currentUser = user;
          _departmentPath = departmentPath;
          _statistics = stats;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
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
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Erreur de chargement du profil'),
        ),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Informations utilisateur
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppTheme.primaryColor,
                          child: Text(
                            _currentUser!.firstName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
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
                                _currentUser!.fullName,
                                style: AppTheme.subheadingStyle,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currentUser!.email,
                                style: AppTheme.bodyStyle,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currentUser!.role == UserRole.chef ? 'Chef de département' : 'Employé',
                                style: AppTheme.captionStyle,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Département',
                            style: AppTheme.captionStyle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _departmentPath,
                            style: AppTheme.bodyStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Statistiques pour les chefs
            if (_currentUser!.role == UserRole.chef && _statistics != null) ...[
              const Text(
                'Statistiques du département',
                style: AppTheme.subheadingStyle,
              ),
              const SizedBox(height: 8),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _StatisticRow(
                        label: 'Total des tickets',
                        value: _statistics!['total'].toString(),
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 8),
                      _StatisticRow(
                        label: 'Tickets ouverts',
                        value: _statistics!['open'].toString(),
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 8),
                      _StatisticRow(
                        label: 'En cours',
                        value: _statistics!['inProgress'].toString(),
                        color: Colors.amber,
                      ),
                      const SizedBox(height: 8),
                      _StatisticRow(
                        label: 'Résolus',
                        value: _statistics!['resolved'].toString(),
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],

            // Actions
            const Text(
              'Actions',
              style: AppTheme.subheadingStyle,
            ),
            const SizedBox(height: 8),

            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.refresh),
                    title: const Text('Actualiser les données'),
                    onTap: _loadUserData,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Se déconnecter', style: TextStyle(color: Colors.red)),
                    onTap: _logout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatisticRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatisticRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: AppTheme.bodyStyle,
          ),
        ),
        Text(
          value,
          style: AppTheme.subheadingStyle.copyWith(
            color: color,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
