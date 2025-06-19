enum TicketStatus { open, inProgress, resolved, closed }
enum TicketPriority { low, medium, high, urgent }

class Ticket {
  final int? id;
  final String title;
  final String description;
  final TicketStatus status;
  final TicketPriority priority;
  final int userId;
  final int departmentId;
  final String? imagePath;
  final String? audioPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Ticket({
    this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.userId,
    required this.departmentId,
    this.imagePath,
    this.audioPath,
    required this.createdAt,
    required this.updatedAt,
  });

  String get statusText {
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

  String get priorityText {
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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.name,
      'priority': priority.name,
      'user_id': userId,
      'department_id': departmentId,
      'image_path': imagePath,
      'audio_path': audioPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Ticket.fromMap(Map<String, dynamic> map) {
    return Ticket(
      id: map['id']?.toInt(),
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: TicketStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => TicketStatus.open,
      ),
      priority: TicketPriority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => TicketPriority.medium,
      ),
      userId: map['user_id']?.toInt() ?? 0,
      departmentId: map['department_id']?.toInt() ?? 0,
      imagePath: map['image_path'],
      audioPath: map['audio_path'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Ticket copyWith({
    int? id,
    String? title,
    String? description,
    TicketStatus? status,
    TicketPriority? priority,
    int? userId,
    int? departmentId,
    String? imagePath,
    String? audioPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      userId: userId ?? this.userId,
      departmentId: departmentId ?? this.departmentId,
      imagePath: imagePath ?? this.imagePath,
      audioPath: audioPath ?? this.audioPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Ticket(id: $id, title: $title, status: $status, priority: $priority, userId: $userId, departmentId: $departmentId)';
  }
}
