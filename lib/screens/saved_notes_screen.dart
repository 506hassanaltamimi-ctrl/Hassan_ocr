import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/saved_note.dart';
import '../utils/app_colors.dart';
import '../utils/share_utils.dart';

/// شاشة عرض النصوص المحفوظة محلياً.
class SavedNotesScreen extends StatelessWidget {
  const SavedNotesScreen({
    super.key,
    required this.notes,
    required this.isLoading,
    required this.loadError,
    required this.onDelete,
    required this.onRetry,
  });

  final List<SavedNote> notes;
  final bool isLoading;
  final String? loadError;
  final Future<bool> Function(int id) onDelete;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (loadError != null && notes.isEmpty) {
      return _ErrorState(message: loadError!, onRetry: onRetry);
    }

    if (notes.isEmpty) {
      return const _EmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: notes.length,
      itemBuilder: (BuildContext context, int index) {
        final SavedNote note = notes[index];
        return _NoteCard(
          key: ValueKey<int?>(note.id),
          note: note,
          onCopy: () => _copyNote(context, note),
          onShare: () => _shareNote(context, note),
          onDelete: note.id == null
              ? null
              : () => _confirmDelete(context, note),
        );
      },
    );
  }

  Future<void> _copyNote(BuildContext context, SavedNote note) async {
    await Clipboard.setData(ClipboardData(text: note.content));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('تم نسخ النص.')));
  }

  Future<void> _shareNote(BuildContext context, SavedNote note) async {
    try {
      await shareText(context, note.content, subject: note.title);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('تعذر فتح قائمة المشاركة.')));
    }
  }

  Future<void> _confirmDelete(BuildContext context, SavedNote note) async {
    final int? id = note.id;
    if (id == null) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('حذف النص'),
          content: Text('هل تريد حذف "${note.title}" نهائياً؟'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final bool deleted = await onDelete(id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            deleted ? 'تم حذف النص.' : 'تعذر حذف النص. حاول مرة أخرى.',
          ),
        ),
      );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    super.key,
    required this.note,
    required this.onCopy,
    required this.onShare,
    required this.onDelete,
  });

  final SavedNote note;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE8EDF9),
          foregroundColor: kBrandColor,
          child: Icon(Icons.description_outlined),
        ),
        title: Text(
          note.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          note.formattedDate,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade700,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Divider(),
          SelectableText(
            note.content,
            style: const TextStyle(fontSize: 15, height: 1.7),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              IconButton.filledTonal(
                onPressed: onCopy,
                icon: const Icon(Icons.copy),
                tooltip: 'نسخ النص',
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: onShare,
                icon: const Icon(Icons.share),
                tooltip: 'مشاركة',
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                tooltip: 'حذف',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.bookmarks_outlined,
              size: 72,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'لا توجد نصوص محفوظة حتى الآن',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'استخرج نصاً من صورة ثم اضغط على زر الحفظ ليظهر هنا.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => onRetry(),
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
