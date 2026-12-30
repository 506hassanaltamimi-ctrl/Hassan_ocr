/// نص محفوظ داخل قاعدة البيانات المحلية.
class SavedNote {
  const SavedNote({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final String content;
  final DateTime createdAt;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SavedNote.fromMap(Map<String, Object?> map) {
    return SavedNote(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  SavedNote copyWith({int? id}) {
    return SavedNote(
      id: id ?? this.id,
      title: title,
      content: content,
      createdAt: createdAt,
    );
  }

  /// تاريخ الحفظ بصيغة مقروءة مثل: 2026/12/30 - 18:45
  String get formattedDate {
    final DateTime local = createdAt.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${local.year}/${twoDigits(local.month)}/${twoDigits(local.day)}'
        ' - ${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }
}
