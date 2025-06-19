import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class FileService {
  static final FileService instance = FileService._init();
  FileService._init();

  final ImagePicker _imagePicker = ImagePicker();

  Future<bool> requestCameraPermissions() async {
    final permission = await Permission.camera.request();
    return permission == PermissionStatus.granted;
  }

  Future<bool> requestPhotosPermissions() async {
    final permission = await Permission.photos.request();
    return permission == PermissionStatus.granted || permission == PermissionStatus.limited;
  }

  Future<String?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      // Demander les permissions appropriées selon la source
      bool hasPermission;
      if (source == ImageSource.camera) {
        hasPermission = await requestCameraPermissions();
      } else {
        hasPermission = await requestPhotosPermissions();
      }

      if (!hasPermission) {
        return null; // L'utilisateur a refusé ou les paramètres ont été ouverts
      }

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return null;

      // Copier l'image vers le répertoire de l'application
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${appDir.path}/images');
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedImage = await File(image.path).copy('${imagesDir.path}/$fileName');

      return savedImage.path;
    } catch (e) {
      print('Erreur lors de la sélection d\'image: $e');
      return null;
    }
  }

  Future<String?> pickPdfFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return null;

      final file = result.files.first;
      if (file.path == null) return null;

      // Copier le PDF vers le répertoire de l'application
      final appDir = await getApplicationDocumentsDirectory();
      final pdfsDir = Directory('${appDir.path}/pdfs');
      if (!await pdfsDir.exists()) {
        await pdfsDir.create(recursive: true);
      }

      final fileName = 'pdf_${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      final savedPdf = await File(file.path!).copy('${pdfsDir.path}/$fileName');
      
      return savedPdf.path;
    } catch (e) {
      print('Erreur lors de la sélection de PDF: $e');
      return null;
    }
  }

  Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      print('Erreur lors de la lecture de la taille du fichier: $e');
      return 0;
    }
  }

  Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur lors de la suppression du fichier: $e');
      return false;
    }
  }

  Future<String> getAudioDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${appDir.path}/audio');
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    return audioDir.path;
  }

  Future<String> generateAudioFileName() async {
    final audioDir = await getAudioDirectory();
    final fileName = 'audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
    return '$audioDir/$fileName';
  }

  Future<bool> fileExists(String filePath) async {
    try {
      return await File(filePath).exists();
    } catch (e) {
      return false;
    }
  }

  String getFileName(String filePath) {
    return filePath.split('/').last;
  }

  String getFileExtension(String filePath) {
    return filePath.split('.').last.toLowerCase();
  }

  Future<void> cleanupOldFiles({int maxAgeInDays = 30}) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final directories = ['images', 'audio', 'pdfs'];
      
      final cutoffDate = DateTime.now().subtract(Duration(days: maxAgeInDays));
      
      for (final dirName in directories) {
        final dir = Directory('${appDir.path}/$dirName');
        if (await dir.exists()) {
          await for (final entity in dir.list()) {
            if (entity is File) {
              final stat = await entity.stat();
              if (stat.modified.isBefore(cutoffDate)) {
                await entity.delete();
                print('Fichier supprimé: ${entity.path}');
              }
            }
          }
        }
      }
    } catch (e) {
      print('Erreur lors du nettoyage des fichiers: $e');
    }
  }
}
