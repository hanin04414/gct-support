import 'dart:io';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'file_service.dart';

class SpeechService {
  static final SpeechService instance = SpeechService._init();
  SpeechService._init();

  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  
  bool _isInitialized = false;
  bool _isListening = false;
  String _recognizedText = '';

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;
  String get recognizedText => _recognizedText;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      // Configurer TTS en premier (ne nécessite pas de permissions)
      await _configureTts();

      // NE PAS initialiser STT ici - on le fera quand l'utilisateur clique sur le micro
      _isInitialized = true;
      return true;
    } catch (e) {
      print('Erreur lors de l\'initialisation du service vocal: $e');
      _isInitialized = true; // On considère comme initialisé même si TTS échoue
      return true;
    }
  }



  Future<void> _configureTts() async {
    await _flutterTts.setLanguage('fr-FR');
    await _flutterTts.setSpeechRate(0.8);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    if (Platform.isAndroid) {
      await _flutterTts.setEngine('com.google.android.tts');
    }
  }

  Future<String?> startListening({
    Function(String)? onResult,
    Function(String)? onError,
  }) async {
    try {
      print('🎤 Début de startListening');

      // Forcer TOUJOURS une nouvelle demande de permission
      print('🎤 Demande FORCÉE de permission...');
      final status = await Permission.microphone.request();
      print('🎤 Résultat de la demande forcée: $status');

      // Vérifier le résultat
      if (status != PermissionStatus.granted) {
        print('🎤 Permission refusée: $status');
        if (status == PermissionStatus.permanentlyDenied) {
          onError?.call('Permission microphone refusée définitivement. Veuillez l\'activer dans les paramètres de l\'appareil.');
        } else {
          onError?.call('Permission microphone requise pour la saisie vocale');
        }
        return null;
      }

      print('🎤 Permission accordée!');

      // Étape 2: Initialiser le service si nécessaire
      if (!_isInitialized) {
        await initialize();
      }

      // Étape 3: Initialiser Speech-to-Text
      if (!_speechToText.isAvailable) {
        final speechAvailable = await _speechToText.initialize();
        if (!speechAvailable) {
          onError?.call('Reconnaissance vocale non disponible sur cet appareil');
          return null;
        }
      }

      // Étape 4: Arrêter l'écoute précédente si nécessaire
      if (_isListening) {
        await stopListening();
      }

      // Étape 5: Commencer l'écoute
      _recognizedText = '';
      _isListening = true;

      await _speechToText.listen(
        onResult: (result) {
          _recognizedText = result.recognizedWords;
          onResult?.call(_recognizedText);
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        localeId: 'fr_FR',
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.confirmation,
        ),
      );

      return _recognizedText;
    } catch (e) {
      print('Erreur lors de l\'écoute: $e');
      onError?.call('Erreur de reconnaissance vocale: ${e.toString()}');
      _isListening = false;
      return null;
    }
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
    }
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return;
    }

    try {
      await _flutterTts.speak(text);
    } catch (e) {
      print('Erreur lors de la synthèse vocale: $e');
    }
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }

  Future<void> pause() async {
    await _flutterTts.pause();
  }

  Future<bool> isPlaying() async {
    try {
      final status = await _flutterTts.getEngines;
      return status.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<List<LocaleName>> getAvailableLanguages() async {
    return await _speechToText.locales();
  }

  Future<void> setLanguage(String languageCode) async {
    await _flutterTts.setLanguage(languageCode);
  }

  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  Future<void> setVolume(double volume) async {
    await _flutterTts.setVolume(volume);
  }

  Future<void> setPitch(double pitch) async {
    await _flutterTts.setPitch(pitch);
  }

  // Enregistrement audio pour les réponses
  Future<String?> recordAudio({
    required Duration maxDuration,
    Function(String)? onResult,
    Function(String)? onError,
  }) async {
    try {
      final audioPath = await FileService.instance.generateAudioFileName();
      
      // Pour l'instant, on utilise la reconnaissance vocale
      // Dans une version future, on pourrait ajouter un vrai enregistreur audio
      final result = await startListening(
        onResult: onResult,
        onError: onError,
      );

      if (result != null && result.isNotEmpty) {
        // Simuler la sauvegarde de l'audio (pour l'instant on sauvegarde juste le texte)
        final file = File(audioPath);
        await file.writeAsString(result);
        return audioPath;
      }

      return null;
    } catch (e) {
      print('Erreur lors de l\'enregistrement audio: $e');
      onError?.call(e.toString());
      return null;
    }
  }

  Future<String?> getAudioText(String audioPath) async {
    try {
      final file = File(audioPath);
      if (await file.exists()) {
        return await file.readAsString();
      }
      return null;
    } catch (e) {
      print('Erreur lors de la lecture du fichier audio: $e');
      return null;
    }
  }

  void dispose() {
    _speechToText.cancel();
    _flutterTts.stop();
  }
}
