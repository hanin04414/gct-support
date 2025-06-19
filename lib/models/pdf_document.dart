class PdfDocument {
  final int? id;
  final String title;
  final String? description;
  final String filePath;
  final int departmentId;
  final int uploadedBy;
  final int? fileSize;
  final DateTime createdAt;

  PdfDocument({
    this.id,
    required this.title,
    this.description,
    required this.filePath,
    required this.departmentId,
    required this.uploadedBy,
    this.fileSize,
    required this.createdAt,
  });

  String get fileName {
    return filePath.split('/').last;
  }

  String get fileSizeFormatted {
    if (fileSize == null) return 'Taille inconnue';
    
    final sizeInMB = fileSize! / (1024 * 1024);
    if (sizeInMB >= 1) {
      return '${sizeInMB.toStringAsFixed(1)} MB';
    } else {
      final sizeInKB = fileSize! / 1024;
      return '${sizeInKB.toStringAsFixed(1)} KB';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'file_path': filePath,
      'department_id': departmentId,
      'uploaded_by': uploadedBy,
      'file_size': fileSize,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory PdfDocument.fromMap(Map<String, dynamic> map) {
    return PdfDocument(
      id: map['id']?.toInt(),
      title: map['title'] ?? '',
      description: map['description'],
      filePath: map['file_path'] ?? '',
      departmentId: map['department_id']?.toInt() ?? 0,
      uploadedBy: map['uploaded_by']?.toInt() ?? 0,
      fileSize: map['file_size']?.toInt(),
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  PdfDocument copyWith({
    int? id,
    String? title,
    String? description,
    String? filePath,
    int? departmentId,
    int? uploadedBy,
    int? fileSize,
    DateTime? createdAt,
  }) {
    return PdfDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      filePath: filePath ?? this.filePath,
      departmentId: departmentId ?? this.departmentId,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      fileSize: fileSize ?? this.fileSize,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'PdfDocument(id: $id, title: $title, filePath: $filePath, departmentId: $departmentId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PdfDocument &&
        other.id == id &&
        other.title == title &&
        other.filePath == filePath &&
        other.departmentId == departmentId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        filePath.hashCode ^
        departmentId.hashCode;
  }
}
