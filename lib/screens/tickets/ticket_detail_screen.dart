import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/ticket.dart';
import '../../models/response.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/ticket_service.dart';
import '../../services/speech_service.dart';
import '../../utils/app_theme.dart';

class TicketDetailScreen extends StatefulWidget {
  final Ticket ticket;

  const TicketDetailScreen({super.key, required this.ticket});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _responseController = TextEditingController();
  List<Response> _responses = [];
  User? _currentUser;
  User? _ticketUser;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final currentUser = await AuthService.instance.getCurrentUser();
      final responses = await TicketService.instance.getTicketResponses(widget.ticket.id!);
      final ticketUser = await TicketService.instance.getTicketUser(widget.ticket.userId);

      setState(() {
        _currentUser = currentUser;
        _responses = responses;
        _ticketUser = ticketUser;
      });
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

  Future<void> _startVoiceInput() async {
    setState(() {
      _isListening = true;
    });

    try {
      final result = await SpeechService.instance.startListening(
        onResult: (text) {
          setState(() {
            _responseController.text = text;
          });
        },
        onError: (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(error),
                backgroundColor: AppTheme.errorColor,
                duration: const Duration(seconds: 4),
              ),
            );
          }
        },
      );

      if (result != null && result.isNotEmpty) {
        setState(() {
          _responseController.text = result;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la saisie vocale: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      setState(() {
        _isListening = false;
      });
    }
  }

  Future<void> _stopVoiceInput() async {
    await SpeechService.instance.stopListening();
    setState(() {
      _isListening = false;
    });
  }

  Future<void> _submitResponse() async {
    if (_responseController.text.trim().isEmpty || _currentUser == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await TicketService.instance.addResponse(
        ticketId: widget.ticket.id!,
        userId: _currentUser!.id!,
        content: _responseController.text.trim(),
        responseType: ResponseType.chef,
      );

      _responseController.clear();
      await _loadData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Réponse ajoutée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'envoi: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<void> _updateTicketStatus(TicketStatus status) async {
    try {
      await TicketService.instance.updateTicketStatus(widget.ticket.id!, status);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Statut mis à jour: ${_getStatusText(status)}'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la mise à jour: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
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
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du ticket'),
        actions: [
          if (_currentUser?.role == UserRole.chef) ...[
            PopupMenuButton<TicketStatus>(
              icon: const Icon(Icons.more_vert),
              onSelected: _updateTicketStatus,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: TicketStatus.inProgress,
                  child: Text('Marquer en cours'),
                ),
                const PopupMenuItem(
                  value: TicketStatus.resolved,
                  child: Text('Marquer résolu'),
                ),
                const PopupMenuItem(
                  value: TicketStatus.closed,
                  child: Text('Fermer le ticket'),
                ),
              ],
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // Informations du ticket
          Card(
            margin: const EdgeInsets.all(16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.ticket.title,
                          style: AppTheme.subheadingStyle,
                        ),
                      ),
                      _StatusChip(status: widget.ticket.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  Text(
                    widget.ticket.description,
                    style: AppTheme.bodyStyle,
                  ),
                  const SizedBox(height: 16),

                  // Affichage de l'image si présente
                  if (widget.ticket.imagePath != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(widget.ticket.imagePath!),
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: double.infinity,
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.broken_image, size: 48, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('Image non disponible', style: AppTheme.captionStyle),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        _ticketUser?.fullName ?? 'Utilisateur inconnu',
                        style: AppTheme.captionStyle,
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.priority_high, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        _getPriorityText(widget.ticket.priority),
                        style: AppTheme.captionStyle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Créé le ${DateFormat('dd/MM/yyyy à HH:mm').format(widget.ticket.createdAt)}',
                        style: AppTheme.captionStyle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Réponses
          Expanded(
            child: _responses.isEmpty
                ? const Center(
                    child: Text(
                      'Aucune réponse pour le moment',
                      style: AppTheme.captionStyle,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: _responses.length,
                    itemBuilder: (context, index) {
                      final response = _responses[index];
                      return _ResponseCard(response: response);
                    },
                  ),
          ),
          
          // Zone de réponse pour les chefs
          if (_currentUser?.role == UserRole.chef && widget.ticket.status != TicketStatus.closed)
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ajouter une réponse',
                    style: AppTheme.subheadingStyle,
                  ),
                  const SizedBox(height: 8),
                  
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _responseController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'Tapez votre réponse...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        children: [
                          IconButton(
                            onPressed: _isListening ? _stopVoiceInput : _startVoiceInput,
                            icon: Icon(
                              _isListening ? Icons.mic_off : Icons.mic,
                              color: _isListening ? Colors.red : AppTheme.primaryColor,
                            ),
                            tooltip: _isListening ? 'Arrêter l\'écoute' : 'Saisie vocale',
                          ),
                          if (_isListening)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitResponse,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Envoyer'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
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

class _ResponseCard extends StatelessWidget {
  final Response response;

  const _ResponseCard({required this.response});

  @override
  Widget build(BuildContext context) {
    final isGemini = response.responseType == ResponseType.gemini;

    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      color: isGemini ? Colors.blue[50] : Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isGemini ? Icons.smart_toy : Icons.person,
                  size: 16,
                  color: isGemini ? Colors.blue : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  isGemini ? 'Réponse automatique (Gemini)' : 'Réponse du chef',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isGemini ? Colors.blue : Colors.green,
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('dd/MM HH:mm').format(response.createdAt),
                  style: AppTheme.captionStyle,
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              response.content,
              style: AppTheme.bodyStyle,
            ),
          ],
        ),
      ),
    );
  }
}
