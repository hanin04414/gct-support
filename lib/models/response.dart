enum ResponseType { gemini, chef }

class Response {
  final int? id;
  final int ticketId;
  final int? userId;
  final String content;
  final ResponseType responseType;
  final String? audioPath;
  final DateTime createdAt;

  Response({
    this.id,
    required this.ticketId,
    this.userId,
    required this.content,
    required this.responseType,
    this.audioPath,
    required this.createdAt,
  });

  String get responseTypeText {
    switch (responseType) {
      case ResponseType.gemini:
        return 'Réponse automatique (Gemini)';
      case ResponseType.chef:
        return 'Réponse du chef';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'user_id': userId,
      'content': content,
      'response_type': responseType.name,
      'audio_path': audioPath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Response.fromMap(Map<String, dynamic> map) {
    return Response(
      id: map['id']?.toInt(),
      ticketId: map['ticket_id']?.toInt() ?? 0,
      userId: map['user_id']?.toInt(),
      content: map['content'] ?? '',
      responseType: ResponseType.values.firstWhere(
        (e) => e.name == map['response_type'],
        orElse: () => ResponseType.gemini,
      ),
      audioPath: map['audio_path'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Response copyWith({
    int? id,
    int? ticketId,
    int? userId,
    String? content,
    ResponseType? responseType,
    String? audioPath,
    DateTime? createdAt,
  }) {
    return Response(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      userId: userId ?? this.userId,
      content: content ?? this.content,
      responseType: responseType ?? this.responseType,
      audioPath: audioPath ?? this.audioPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Response(id: $id, ticketId: $ticketId, userId: $userId, responseType: $responseType, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Response &&
        other.id == id &&
        other.ticketId == ticketId &&
        other.userId == userId &&
        other.content == content &&
        other.responseType == responseType &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        ticketId.hashCode ^
        userId.hashCode ^
        content.hashCode ^
        responseType.hashCode ^
        createdAt.hashCode;
  }
}
