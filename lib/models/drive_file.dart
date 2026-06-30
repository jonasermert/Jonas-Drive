import 'dart:convert';

class DriveFile {
  const DriveFile({
    required this.id,
    required this.name,
    required this.key,
    required this.size,
    required this.uploadedAt,
  });

  final String id;
  final String name;
  final String key;
  final int size;
  final DateTime uploadedAt;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'key': key,
        'size': size,
        'uploadedAt': uploadedAt.toIso8601String(),
      };

  factory DriveFile.fromMap(Map<String, dynamic> map) {
    return DriveFile(
      id: map['id'] as String,
      name: map['name'] as String,
      key: map['key'] as String,
      size: (map['size'] as num).toInt(),
      uploadedAt: DateTime.parse(map['uploadedAt'] as String),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory DriveFile.fromJson(String source) {
    return DriveFile.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}
