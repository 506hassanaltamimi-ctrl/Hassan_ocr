import 'package:flutter/material.dart';

import '../models/saved_note.dart';
import '../services/notes_repository.dart';
import '../utils/app_colors.dart';
import 'saved_notes_screen.dart';
import 'scanner_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final NotesRepository _repository = NotesRepository();

  int _currentIndex = 0;
  List<SavedNote> _savedNotes = <SavedNote>[];
  bool _isLoadingNotes = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    if (!_isLoadingNotes && mounted) {
      setState(() {
        _isLoadingNotes = true;
        _loadError = null;
      });
    }

    try {
      final List<SavedNote> notes = await _repository.getAllNotes();
      if (!mounted) return;
      setState(() {
        _savedNotes = notes;
        _isLoadingNotes = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingNotes = false;
        _loadError = 'تعذر تحميل النصوص المحفوظة من ذاكرة الجهاز.';
      });
    }
  }

  Future<bool> _saveNote(String title, String content) async {
    final String cleanContent = content.trim();
    if (cleanContent.isEmpty) return false;

    final String cleanTitle = title.trim();
    final SavedNote note = SavedNote(
      title: cleanTitle.isEmpty ? 'نص مستخرج بدون عنوان' : cleanTitle,
      content: cleanContent,
      createdAt: DateTime.now(),
    );

    try {
      final SavedNote savedNote = await _repository.insertNote(note);
      if (!mounted) return false;
      setState(() {
        _savedNotes = <SavedNote>[savedNote, ..._savedNotes];
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _deleteNote(int id) async {
    try {
      await _repository.deleteNote(id);
      if (!mounted) return false;
      setState(() {
        _savedNotes = _savedNotes
            .where((SavedNote note) => note.id != id)
            .toList();
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('حول التطبيق'),
          content: const SingleChildScrollView(
            child: Text(
              'تطبيق احترافي لاستخراج النصوص العربية والإنجليزية من الصور بدون الحاجة للإنترنت.\n\n'
              '• استخراج النصوص يتم بالكامل على جهازك.\n'
              '• النصوص المحفوظة تبقى في قاعدة بيانات محلية على هاتفك.\n'
              '• يمكنك نسخ النصوص أو مشاركتها أو حذفها في أي وقت.\n\n'
              'جميع الحقوق محفوظة لـ:\nHassan Altamimi © 2026',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مستخرج النصوص الذكي'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'حول التطبيق',
            onPressed: _showAboutDialog,
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: <Widget>[
          ScannerScreen(onSave: _saveNote),
          SavedNotesScreen(
            notes: _savedNotes,
            isLoading: _isLoadingNotes,
            loadError: _loadError,
            onDelete: _deleteNote,
            onRetry: _loadNotes,
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // الشريط السفلي ليس آخر عنصر (يوجد شريط الحقوق تحته)، لذلك نزيل الحافة
          // السفلية منه ونتيح لشريط الحقوق التعامل معها حتى لا تتكرر المسافة.
          MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (int index) {
                setState(() => _currentIndex = index);
              },
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.document_scanner_outlined),
                  selectedIcon: Icon(Icons.document_scanner),
                  label: 'استخراج نص',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bookmarks_outlined),
                  selectedIcon: Icon(Icons.bookmarks),
                  label: 'المحفوظات',
                ),
              ],
            ),
          ),
          ColoredBox(
            color: kBrandColor,
            child: SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: const Text(
                  'تطوير وحقوق الملكية © Hassan Altamimi',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
