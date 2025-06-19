class Department {
  final int? id;
  final String name;
  final int? parentId;
  final int level;
  final DateTime createdAt;

  Department({
    this.id,
    required this.name,
    this.parentId,
    required this.level,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'parent_id': parentId,
      'level': level,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Department.fromMap(Map<String, dynamic> map) {
    return Department(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      parentId: map['parent_id']?.toInt(),
      level: map['level']?.toInt() ?? 0,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Department copyWith({
    int? id,
    String? name,
    int? parentId,
    int? level,
    DateTime? createdAt,
  }) {
    return Department(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      level: level ?? this.level,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'Department(id: $id, name: $name, parentId: $parentId, level: $level, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Department &&
        other.id == id &&
        other.name == name &&
        other.parentId == parentId &&
        other.level == level &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        parentId.hashCode ^
        level.hashCode ^
        createdAt.hashCode;
  }
}
