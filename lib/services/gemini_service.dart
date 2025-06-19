import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static final GeminiService instance = GeminiService._init();
  GeminiService._init();

  // Remplacez par votre clé API Gemini
  static const String _apiKey = 'YOUR_GEMINI_API_KEY_HERE';
  
  late final GenerativeModel _model;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _model = GenerativeModel(
        model: 'gemini-pro',
        apiKey: _apiKey,
      );
      _isInitialized = true;
    } catch (e) {
      print('Erreur lors de l\'initialisation de Gemini: $e');
    }
  }

  Future<String> generateResponse({
    required String ticketTitle,
    required String ticketDescription,
    required String department,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (!_isInitialized) {
      return 'Service Gemini non disponible. Veuillez contacter l\'administrateur.';
    }

    try {
      final prompt = _buildPrompt(
        title: ticketTitle,
        description: ticketDescription,
        department: department,
      );

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return response.text ?? 'Désolé, je n\'ai pas pu générer une réponse appropriée.';
    } catch (e) {
      print('Erreur lors de la génération de réponse Gemini: $e');
      return 'Une erreur s\'est produite lors de la génération de la réponse automatique. Un membre de l\'équipe vous répondra bientôt.';
    }
  }

  String _buildPrompt({
    required String title,
    required String description,
    required String department,
  }) {
    return '''
Vous êtes un assistant de support IT pour l'entreprise GCT. 
Vous devez répondre en français à un ticket de support provenant du département: $department

Titre du ticket: $title
Description: $description

Veuillez fournir une réponse utile et professionnelle qui:
1. Reconnaît le problème décrit
2. Propose des solutions pratiques étape par étape
3. Suggère des mesures préventives si approprié
4. Reste courtois et professionnel
5. Indique que si le problème persiste, l'utilisateur peut contacter à nouveau le support

Répondez de manière concise mais complète, en français.
''';
  }

  Future<String> generateFollowUpResponse({
    required String originalTicket,
    required String userFollowUp,
    required String department,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (!_isInitialized) {
      return 'Service Gemini non disponible. Veuillez contacter l\'administrateur.';
    }

    try {
      final prompt = '''
Vous êtes un assistant de support IT pour l'entreprise GCT.
Un utilisateur du département $department a un suivi sur son ticket.

Ticket original: $originalTicket
Suivi de l'utilisateur: $userFollowUp

Veuillez fournir une réponse de suivi appropriée en français qui:
1. Prend en compte les informations supplémentaires
2. Ajuste les recommandations si nécessaire
3. Propose des solutions alternatives
4. Reste professionnel et utile

Répondez de manière concise en français.
''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return response.text ?? 'Désolé, je n\'ai pas pu générer une réponse de suivi appropriée.';
    } catch (e) {
      print('Erreur lors de la génération de réponse de suivi Gemini: $e');
      return 'Une erreur s\'est produite lors de la génération de la réponse de suivi. Un membre de l\'équipe vous répondra bientôt.';
    }
  }

  bool get isInitialized => _isInitialized;
}
