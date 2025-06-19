import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/ticket.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/ticket_service.dart';
import '../../utils/app_theme.dart';
import 'ticket_detail_screen.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  List<Ticket> _tickets = [];
  List<Ticket> _filteredTickets = [];
  bool _isLoading = true;
  User? _currentUser;

  DateTime? _startDate;
  DateTime? _endDate;
  TicketStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await AuthService.instance.getCurrentUser();
      if (user != null) {
        List<Ticket> tickets;
        if (user.role == UserRole.chef) {
          tickets = await TicketService.instance.getDepartmentTickets(user.departmentId);
        } else {
          tickets = await TicketService.instance.getUserTickets(user.id!);
        }

        setState(() {
          _currentUser = user;
          _tickets = tickets;
          _filteredTickets = tickets;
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

  void _applyFilters() {
    List<Ticket> filtered = List.from(_tickets);

    // Filtre par dates
    if (_startDate != null && _endDate != null) {
      filtered = filtered.where((ticket) {
        return ticket.createdAt.isAfter(_startDate!) &&
               ticket.createdAt.isBefore(_endDate!.add(const Duration(days: 1)));
      }).toList();
    }

    // Filtre par statut
    if (_statusFilter != null) {
      filtered = filtered.where((ticket) => ticket.status == _statusFilter).toList();
    }

    setState(() {
      _filteredTickets = filtered;
    });
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _applyFilters();
    }
  }

  void _clearFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _statusFilter = null;
      _filteredTickets = _tickets;
    });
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

    return Scaffold(
      body: Column(
        children: [
          // Filtres
          Card(
            margin: const EdgeInsets.all(16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filtres',
                    style: AppTheme.subheadingStyle,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _selectDateRange,
                          icon: const Icon(Icons.date_range),
                          label: Text(
                            _startDate != null && _endDate != null
                                ? '${DateFormat('dd/MM/yy').format(_startDate!)} - ${DateFormat('dd/MM/yy').format(_endDate!)}'
                                : 'Sélectionner dates',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      Expanded(
                        child: DropdownButtonFormField<TicketStatus>(
                          value: _statusFilter,
                          decoration: const InputDecoration(
                            labelText: 'Statut',
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<TicketStatus>(
                              value: null,
                              child: Text('Tous'),
                            ),
                            ...TicketStatus.values.map((status) {
                              return DropdownMenuItem<TicketStatus>(
                                value: status,
                                child: Text(_getStatusText(status)),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _statusFilter = value;
                            });
                            _applyFilters();
                          },
                        ),
                      ),

                      if (_startDate != null || _endDate != null || _statusFilter != null)
                        IconButton(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.clear),
                          tooltip: 'Effacer filtres',
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Liste des tickets
          Expanded(
            child: _filteredTickets.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Aucun ticket trouvé',
                          style: AppTheme.subheadingStyle,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Créez votre premier ticket ou ajustez les filtres',
                          style: AppTheme.captionStyle,
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadData,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: _filteredTickets.length,
                      itemBuilder: (context, index) {
                        final ticket = _filteredTickets[index];
                        return _TicketCard(
                          ticket: ticket,
                          isChef: _currentUser?.role == UserRole.chef,
                          onTap: () async {
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => TicketDetailScreen(ticket: ticket),
                              ),
                            );
                            if (result == true) {
                              _loadData();
                            }
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'Ouvert';
      case TicketStatus.inProgress:
        return 'En cours';
      case TicketStatus.resolved:
        return 'Résolu';
      case TicketStatus.closed:
        return 'Fermé';
    }
  }
}

class _TicketCard extends StatelessWidget {
  final Ticket ticket;
  final bool isChef;
  final VoidCallback onTap;

  const _TicketCard({
    required this.ticket,
    required this.isChef,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ticket.title,
                      style: AppTheme.subheadingStyle.copyWith(fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _PriorityChip(priority: ticket.priority),
                ],
              ),
              const SizedBox(height: 8),

              Text(
                ticket.description,
                style: AppTheme.bodyStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  _StatusChip(status: ticket.status),
                  const Spacer(),
                  Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(ticket.createdAt),
                    style: AppTheme.captionStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final TicketStatus status;

  const _StatusChip({required this.status});

  String _getStatusText(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'Ouvert';
      case TicketStatus.inProgress:
        return 'En cours';
      case TicketStatus.resolved:
        return 'Résolu';
      case TicketStatus.closed:
        return 'Fermé';
    }
  }

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case TicketStatus.open:
        color = Colors.blue;
        break;
      case TicketStatus.inProgress:
        color = Colors.orange;
        break;
      case TicketStatus.resolved:
        color = Colors.green;
        break;
      case TicketStatus.closed:
        color = Colors.grey;
        break;
    }

    return Chip(
      label: Text(
        _getStatusText(status),
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: color,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final TicketPriority priority;

  const _PriorityChip({required this.priority});

  String _getPriorityText(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return 'Faible';
      case TicketPriority.medium:
        return 'Moyenne';
      case TicketPriority.high:
        return 'Élevée';
      case TicketPriority.urgent:
        return 'Urgente';
    }
  }

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (priority) {
      case TicketPriority.low:
        color = Colors.green;
        break;
      case TicketPriority.medium:
        color = Colors.orange;
        break;
      case TicketPriority.high:
        color = Colors.red;
        break;
      case TicketPriority.urgent:
        color = Colors.purple;
        break;
    }

    return Chip(
      label: Text(
        _getPriorityText(priority),
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: color,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
