import '../models/pdf_document.dart';
import '../models/user.dart';
import 'database_service.dart';
import 'file_service.dart';

class PdfService {
  static final PdfService instance = PdfService._init();
  PdfService._init();

  Future<List<PdfDocument>> getDepartmentDocuments(int departmentId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'pdf_documents',
      where: 'department_id = ?',
      whereArgs: [departmentId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => PdfDocument.fromMap(map)).toList();
  }

  Future<List<PdfDocument>> searchDocuments(int departmentId, String query) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'pdf_documents',
      where: 'department_id = ? AND (title LIKE ? OR description LIKE ?)',
      whereArgs: [departmentId, '%$query%', '%$query%'],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => PdfDocument.fromMap(map)).toList();
  }

  Future<PdfDocument> addDocument({
    required String title,
    String? description,
    required String filePath,
    required int departmentId,
    required int uploadedBy,
  }) async {
    final db = await DatabaseService.instance.database;
    
    // Obtenir la taille du fichier
    final fileSize = await FileService.instance.getFileSize(filePath);
    
    final document = PdfDocument(
      title: title,
      description: description,
      filePath: filePath,
      departmentId: departmentId,
      uploadedBy: uploadedBy,
      fileSize: fileSize,
      createdAt: DateTime.now(),
    );

    final id = await db.insert('pdf_documents', document.toMap());
    return document.copyWith(id: id);
  }

  Future<void> deleteDocument(int documentId) async {
    final db = await DatabaseService.instance.database;
    
    // Récupérer le document pour obtenir le chemin du fichier
    final maps = await db.query(
      'pdf_documents',
      where: 'id = ?',
      whereArgs: [documentId],
    );

    if (maps.isNotEmpty) {
      final document = PdfDocument.fromMap(maps.first);
      
      // Supprimer le fichier physique
      await FileService.instance.deleteFile(document.filePath);
      
      // Supprimer l'entrée de la base de données
      await db.delete(
        'pdf_documents',
        where: 'id = ?',
        whereArgs: [documentId],
      );
    }
  }

  Future<void> updateDocument({
    required int documentId,
    String? title,
    String? description,
  }) async {
    final db = await DatabaseService.instance.database;
    
    final updateData = <String, dynamic>{};
    if (title != null) updateData['title'] = title;
    if (description != null) updateData['description'] = description;
    
    if (updateData.isNotEmpty) {
      await db.update(
        'pdf_documents',
        updateData,
        where: 'id = ?',
        whereArgs: [documentId],
      );
    }
  }

  Future<PdfDocument?> getDocumentById(int documentId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'pdf_documents',
      where: 'id = ?',
      whereArgs: [documentId],
    );

    if (maps.isEmpty) return null;
    return PdfDocument.fromMap(maps.first);
  }

  Future<List<PdfDocument>> getRecentDocuments(int departmentId, {int limit = 5}) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'pdf_documents',
      where: 'department_id = ?',
      whereArgs: [departmentId],
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return maps.map((map) => PdfDocument.fromMap(map)).toList();
  }

  Future<Map<String, dynamic>> getDocumentStatistics(int departmentId) async {
    final db = await DatabaseService.instance.database;
    
    final totalDocs = await db.rawQuery(
      'SELECT COUNT(*) as count FROM pdf_documents WHERE department_id = ?',
      [departmentId],
    );
    
    final totalSize = await db.rawQuery(
      'SELECT SUM(file_size) as size FROM pdf_documents WHERE department_id = ?',
      [departmentId],
    );
    
    final recentDocs = await db.rawQuery(
      'SELECT COUNT(*) as count FROM pdf_documents WHERE department_id = ? AND created_at > ?',
      [departmentId, DateTime.now().subtract(const Duration(days: 30)).toIso8601String()],
    );

    return {
      'total': totalDocs.first['count'] as int,
      'totalSize': totalSize.first['size'] as int? ?? 0,
      'recentCount': recentDocs.first['count'] as int,
    };
  }

  Future<bool> canUserManageDocuments(User user, int departmentId) async {
    // Les chefs peuvent gérer les documents de leur département
    if (user.role == UserRole.chef && user.departmentId == departmentId) {
      return true;
    }
    
    // Vérifier si l'utilisateur appartient au département ou à un sous-département
    return await _isUserInDepartmentHierarchy(user.departmentId, departmentId);
  }

  Future<bool> _isUserInDepartmentHierarchy(int userDeptId, int targetDeptId) async {
    if (userDeptId == targetDeptId) return true;
    
    final db = await DatabaseService.instance.database;
    
    // Vérifier si le département de l'utilisateur est un parent du département cible
    final maps = await db.query(
      'departments',
      where: 'id = ?',
      whereArgs: [targetDeptId],
    );
    
    if (maps.isEmpty) return false;
    
    final targetDept = maps.first;
    final parentId = targetDept['parent_id'] as int?;
    
    if (parentId == null) return false;
    if (parentId == userDeptId) return true;
    
    // Récursion pour vérifier la hiérarchie
    return await _isUserInDepartmentHierarchy(userDeptId, parentId);
  }

  Future<List<PdfDocument>> getUserAccessibleDocuments(int userId) async {
    final db = await DatabaseService.instance.database;
    
    // Récupérer l'utilisateur
    final userMaps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    
    if (userMaps.isEmpty) return [];
    
    final user = User.fromMap(userMaps.first);
    
    // Récupérer tous les documents du département de l'utilisateur
    // et des départements parents dans la hiérarchie
    final documents = await getDepartmentDocuments(user.departmentId);
    
    // Si c'est un chef, ajouter les documents des sous-départements
    if (user.role == UserRole.chef) {
      final subDepartments = await _getSubDepartments(user.departmentId);
      for (final subDeptId in subDepartments) {
        final subDocs = await getDepartmentDocuments(subDeptId);
        documents.addAll(subDocs);
      }
    }
    
    return documents;
  }

  Future<List<int>> _getSubDepartments(int parentDeptId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'departments',
      where: 'parent_id = ?',
      whereArgs: [parentDeptId],
    );
    
    List<int> subDeptIds = [];
    for (final map in maps) {
      final deptId = map['id'] as int;
      subDeptIds.add(deptId);
      
      // Récursion pour les sous-départements
      final subSubs = await _getSubDepartments(deptId);
      subDeptIds.addAll(subSubs);
    }
    
    return subDeptIds;
  }
}
