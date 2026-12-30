import 'package:flutter_test/flutter_test.dart';
import 'package:hassan_altamimi_ocr/models/saved_note.dart';

void main() {
  group('SavedNote', () {
    test('toMap / fromMap يحافظان على بيانات النص', () {
      final DateTime createdAt = DateTime(2026, 12, 30, 18, 45);
      final SavedNote note = SavedNote(
        id: 7,
        title: 'عنوان تجريبي',
        content: 'محتوى تجريبي',
        createdAt: createdAt,
      );

      final Map<String, Object?> map = note.toMap();
      final SavedNote restored = SavedNote.fromMap(map);

      expect(restored.id, 7);
      expect(restored.title, 'عنوان تجريبي');
      expect(restored.content, 'محتوى تجريبي');
      expect(restored.createdAt, createdAt);
    });

    test('formattedDate تنسّق التاريخ بشكل مقروء', () {
      final SavedNote note = SavedNote(
        title: 'عنوان',
        content: 'محتوى',
        createdAt: DateTime(2026, 12, 30, 18, 45),
      );

      expect(note.formattedDate, '2026/12/30 - 18:45');
    });

    test('copyWith يضيف المعرّف دون تغيير بقية الحقول', () {
      final SavedNote note = SavedNote(
        title: 'عنوان',
        content: 'محتوى',
        createdAt: DateTime(2026, 1, 2, 3, 4),
      );

      final SavedNote saved = note.copyWith(id: 12);

      expect(saved.id, 12);
      expect(saved.title, note.title);
      expect(saved.content, note.content);
      expect(saved.createdAt, note.createdAt);
    });
  });
}
