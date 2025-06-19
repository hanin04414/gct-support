import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/ticket.dart';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../services/ticket_service.dart';
import '../../services/file_service.dart';
import '../../services/speech_service.dart';
import '../../utils/app_theme.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  TicketPriority _selectedPriority = TicketPriority.medium;
  bool _isLoading = false;
  User? _currentUser;

  // Nouvelles fonctionnalités
  String? _selectedImagePath;
  String? _recordedAudioPath;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUser() async {
    final user = await AuthService.instance.getCurrentUser();
    setState(() {
      _currentUser = user;
    });
  }

  Future<void> _pickImage() async {
    final imagePath = await FileService.instance.pickImage();
    if (imagePath != null) {
      setState(() {
        _selectedImagePath = imagePath;
      });
    }
    // Pas besoin de message d'erreur, les permissions natives gèrent cela
  }

  Future<void> _takePhoto() async {
    final imagePath = await FileService.instance.pickImage(source: ImageSource.camera);
    if (imagePath != null) {
      setState(() {
        _selectedImagePath = imagePath;
      });
    }
    // Pas besoin de message d'erreur, les permissions natives gèrent cela
  }

  Future<void> _startVoiceInput() async {
    setState(() {
      _isListening = true;
    });

    try {
      final result = await SpeechService.instance.startListening(
        onResult: (text) {
          setState(() {
            _descriptionController.text = text;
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
          _descriptionController.text = result;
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

  Future<void> _createTicket() async {
    if (!_formKey.currentState!.validate() || _currentUser == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await TicketService.instance.createTicket(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _selectedPriority,
        userId: _currentUser!.id!,
        departmentId: _currentUser!.departmentId,
        imagePath: _selectedImagePath,
        audioPath: _recordedAudioPath,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ticket créé avec succès! Une réponse automatique a été générée.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la création: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau ticket'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations du ticket',
                        style: AppTheme.subheadingStyle,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Titre du problème',
                          prefixIcon: Icon(Icons.title),
                          hintText: 'Décrivez brièvement votre problème',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez saisir un titre';
                          }
                          if (value.trim().length < 5) {
                            return 'Le titre doit contenir au moins 5 caractères';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _descriptionController,
                              maxLines: 5,
                              decoration: const InputDecoration(
                                labelText: 'Description détaillée',
                                prefixIcon: Icon(Icons.description),
                                hintText: 'Décrivez votre problème en détail...',
                                alignLabelWithHint: true,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Veuillez saisir une description';
                                }
                                if (value.trim().length < 10) {
                                  return 'La description doit contenir au moins 10 caractères';
                                }
                                return null;
                              },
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
                      const SizedBox(height: 24),

                      const Text(
                        'Priorité',
                        style: AppTheme.subheadingStyle,
                      ),
                      const SizedBox(height: 8),

                      Column(
                        children: TicketPriority.values.map((priority) {
                          return RadioListTile<TicketPriority>(
                            title: Text(_getPriorityText(priority)),
                            subtitle: Text(_getPriorityDescription(priority)),
                            value: priority,
                            groupValue: _selectedPriority,
                            onChanged: (value) {
                              setState(() {
                                _selectedPriority = value!;
                              });
                            },
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // Section Image
                      const Text(
                        'Image (optionnelle)',
                        style: AppTheme.subheadingStyle,
                      ),
                      const SizedBox(height: 8),

                      if (_selectedImagePath != null) ...[
                        Container(
                          width: double.infinity,
                          height: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Stack(
                              children: [
                                Image.file(
                                  File(_selectedImagePath!),
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: CircleAvatar(
                                    backgroundColor: Colors.red,
                                    child: IconButton(
                                      icon: const Icon(Icons.close, color: Colors.white),
                                      onPressed: () {
                                        setState(() {
                                          _selectedImagePath = null;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.photo_library),
                              label: const Text('Galerie'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _takePhoto,
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('Photo'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createTicket,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Créer le ticket'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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

  String _getPriorityDescription(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return 'Problème mineur, peut attendre';
      case TicketPriority.medium:
        return 'Problème normal, traitement standard';
      case TicketPriority.high:
        return 'Problème important, nécessite attention';
      case TicketPriority.urgent:
        return 'Problème critique, traitement immédiat';
    }
  }
}
