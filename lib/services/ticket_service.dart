import '../models/ticket.dart';
import '../models/response.dart';
import '../models/user.dart';
import 'database_service.dart';
import 'gemini_service.dart';
import 'auth_service.dart';

class TicketService {
  static final TicketService instance = TicketService._init();
  TicketService._init();

  Future<List<Ticket>> getUserTickets(int userId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'tickets',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Ticket.fromMap(map)).toList();
  }

  Future<List<Ticket>> getDepartmentTickets(int departmentId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'tickets',
      where: 'department_id = ?',
      whereArgs: [departmentId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Ticket.fromMap(map)).toList();
  }

  Future<List<Ticket>> getTicketsByDateRange(
    int userId,
    DateTime startDate,
    DateTime endDate, {
    bool isChef = false,
    int? departmentId,
  }) async {
    final db = await DatabaseService.instance.database;
    
    String whereClause;
    List<dynamic> whereArgs;
    
    if (isChef && departmentId != null) {
      whereClause = 'department_id = ? AND created_at BETWEEN ? AND ?';
      whereArgs = [
        departmentId,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ];
    } else {
      whereClause = 'user_id = ? AND created_at BETWEEN ? AND ?';
      whereArgs = [
        userId,
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ];
    }

    final maps = await db.query(
      'tickets',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Ticket.fromMap(map)).toList();
  }

  Future<Ticket> createTicket({
    required String title,
    required String description,
    required TicketPriority priority,
    required int userId,
    required int departmentId,
    String? imagePath,
    String? audioPath,
  }) async {
    final db = await DatabaseService.instance.database;
    final now = DateTime.now();

    final ticket = Ticket(
      title: title,
      description: description,
      status: TicketStatus.open,
      priority: priority,
      userId: userId,
      departmentId: departmentId,
      imagePath: imagePath,
      audioPath: audioPath,
      createdAt: now,
      updatedAt: now,
    );

    final id = await db.insert('tickets', ticket.toMap());
    final createdTicket = ticket.copyWith(id: id);

    // Générer automatiquement une réponse Gemini
    await _generateGeminiResponse(createdTicket);

    return createdTicket;
  }

  Future<void> _generateGeminiResponse(Ticket ticket) async {
    try {
      // Obtenir le nom du département
      final department = await AuthService.instance.getDepartmentById(ticket.departmentId);
      final departmentName = department?.name ?? 'Département inconnu';

      // Générer la réponse avec Gemini
      final geminiResponse = await GeminiService.instance.generateResponse(
        ticketTitle: ticket.title,
        ticketDescription: ticket.description,
        department: departmentName,
      );

      // Sauvegarder la réponse Gemini
      await addResponse(
        ticketId: ticket.id!,
        content: geminiResponse,
        responseType: ResponseType.gemini,
      );
    } catch (e) {
      print('Erreur lors de la génération de réponse Gemini: $e');
      // Ajouter une réponse par défaut en cas d'erreur
      await addResponse(
        ticketId: ticket.id!,
        content: 'Votre ticket a été reçu et sera traité dans les plus brefs délais. Un membre de notre équipe vous répondra bientôt.',
        responseType: ResponseType.gemini,
      );
    }
  }

  Future<void> updateTicketStatus(int ticketId, TicketStatus status) async {
    final db = await DatabaseService.instance.database;
    await db.update(
      'tickets',
      {
        'status': status.name,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [ticketId],
    );
  }

  Future<Ticket?> getTicketById(int ticketId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'tickets',
      where: 'id = ?',
      whereArgs: [ticketId],
    );

    if (maps.isEmpty) return null;
    return Ticket.fromMap(maps.first);
  }

  Future<List<Response>> getTicketResponses(int ticketId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'responses',
      where: 'ticket_id = ?',
      whereArgs: [ticketId],
      orderBy: 'created_at ASC',
    );
    return maps.map((map) => Response.fromMap(map)).toList();
  }

  Future<Response> addResponse({
    required int ticketId,
    int? userId,
    required String content,
    required ResponseType responseType,
    String? audioPath,
  }) async {
    final db = await DatabaseService.instance.database;

    final response = Response(
      ticketId: ticketId,
      userId: userId,
      content: content,
      responseType: responseType,
      audioPath: audioPath,
      createdAt: DateTime.now(),
    );

    final id = await db.insert('responses', response.toMap());
    
    // Mettre à jour le statut du ticket si c'est une réponse du chef
    if (responseType == ResponseType.chef) {
      await updateTicketStatus(ticketId, TicketStatus.inProgress);
    }

    return response.copyWith(id: id);
  }

  Future<Map<String, dynamic>> getTicketStatistics(int departmentId) async {
    final db = await DatabaseService.instance.database;
    
    final totalTickets = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tickets WHERE department_id = ?',
      [departmentId],
    );
    
    final openTickets = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tickets WHERE department_id = ? AND status = ?',
      [departmentId, 'open'],
    );
    
    final inProgressTickets = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tickets WHERE department_id = ? AND status = ?',
      [departmentId, 'inProgress'],
    );
    
    final resolvedTickets = await db.rawQuery(
      'SELECT COUNT(*) as count FROM tickets WHERE department_id = ? AND status = ?',
      [departmentId, 'resolved'],
    );

    return {
      'total': totalTickets.first['count'] as int,
      'open': openTickets.first['count'] as int,
      'inProgress': inProgressTickets.first['count'] as int,
      'resolved': resolvedTickets.first['count'] as int,
    };
  }

  Future<User?> getTicketUser(int userId) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<List<Ticket>> getTicketsByStatus(int departmentId, TicketStatus status) async {
    final db = await DatabaseService.instance.database;
    final maps = await db.query(
      'tickets',
      where: 'department_id = ? AND status = ?',
      whereArgs: [departmentId, status.name],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Ticket.fromMap(map)).toList();
  }

  Future<void> closeTicket(int ticketId) async {
    await updateTicketStatus(ticketId, TicketStatus.closed);
  }

  Future<void> resolveTicket(int ticketId) async {
    await updateTicketStatus(ticketId, TicketStatus.resolved);
  }
}
