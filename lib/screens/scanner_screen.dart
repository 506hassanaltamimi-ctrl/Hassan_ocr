import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';

import '../utils/app_colors.dart';
import '../utils/share_utils.dart';

/// دالة حفظ النص، ترجع `true` عند نجاح الحفظ.
typedef SaveNoteCallback =
    Future<bool> Function(String title, String content);

/// شاشة اختيار الصورة واستخراج النص منها بدون إنترنت.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, required this.onSave});

  final SaveNoteCallback onSave;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  bool _isProcessing = false;
  bool _isSaving = false;

  /// قيم اللغات يجب أن تطابق أسماء ملفات traineddata الموجودة في assets/tessdata.
  String _selectedLang = 'ara+eng';

  String? _selectedImagePath;

  @override
  void dispose() {
    _textController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickAndExtractText(ImageSource source) async {
    if (_isProcessing || _isSaving) return;

    XFile? pickedFile;
    try {
      pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 2400,
        maxHeight: 2400,
        imageQuality: 95,
      );
    } on PlatformException catch (error) {
      _showMessage(_pickErrorMessage(error, source));
      return;
    } catch (_) {
      _showMessage(
        source == ImageSource.camera
            ? 'تعذر فتح الكاميرا. حاول مرة أخرى.'
            : 'تعذر فتح معرض الصور. حاول مرة أخرى.',
      );
      return;
    }

    if (pickedFile == null || !mounted) return;
    await _extractText(pickedFile.path);
  }

  Future<void> _extractText(String imagePath) async {
    if (!mounted) return;

    setState(() {
      _isProcessing = true;
      _selectedImagePath = imagePath;
      // مسح النتيجة القديمة حتى لا يختلط نص بصورة سابقة بنتيجة الصورة الجديدة.
      _textController.clear();
    });

    try {
      final String extractedText = await TesseractOcr.extractText(
        imagePath,
        config: OCRConfig(
          language: _selectedLang,
          engine: OCREngine.tesseract,
          options: const <String, dynamic>{
            // الحفاظ على المسافات بين الكلمات خاصة مع النص العربي المختلط.
            TesseractConfig.preserveInterwordSpaces: '1',
          },
        ),
      );

      if (!mounted) return;
      final String cleanedText = extractedText.trim();
      setState(() {
        _textController.text = cleanedText;
      });

      if (cleanedText.isEmpty) {
        _showMessage(
          'لم يتم العثور على نص واضح في الصورة. جرّب صورة أوضح أو اختر لغة النص الصحيحة.',
        );
      }
    } on PlatformException catch (error) {
      _showMessage(_ocrErrorMessage(error));
    } catch (_) {
      _showMessage(
        'حدث خطأ أثناء قراءة الصورة. تأكد من وضوح النص وجودة الإضاءة ثم أعد المحاولة.',
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  String _pickErrorMessage(PlatformException error, ImageSource source) {
    switch (error.code) {
      case 'camera_access_denied':
        return 'تم رفض إذن الكاميرا. فعّل الإذن من إعدادات التطبيق ثم أعد المحاولة.';
      case 'photo_access_denied':
        return 'تم رفض إذن الوصول إلى الصور. فعّل الإذن من إعدادات التطبيق ثم أعد المحاولة.';
      case 'already_active':
        return 'هناك عملية اختيار صورة جارية بالفعل.';
      default:
        return source == ImageSource.camera
            ? 'تعذر فتح الكاميرا. حاول مرة أخرى.'
            : 'تعذر فتح معرض الصور. حاول مرة أخرى.';
    }
  }

  String _ocrErrorMessage(PlatformException error) {
    switch (error.code) {
      case 'tessdata-asset-invalid':
      case 'tessdata-config-invalid':
        return 'ملفات اللغة الخاصة بمحرك OCR غير مضمّنة في التطبيق. أعد بناء التطبيق بعد التأكد من وجود مجلد assets/tessdata.';
      case 'INIT_ERROR':
        return 'تعذر تشغيل محرك OCR باللغة المحددة. تأكد من وجود ملفي ara.traineddata و eng.traineddata ثم أعد بناء التطبيق.';
      case 'BUSY':
        return 'محرك OCR مشغول بمعالجة صورة أخرى. انتظر قليلاً ثم أعد المحاولة.';
      default:
        return 'تعذر استخراج النص من الصورة. تأكد من وضوح النص وجودة الإضاءة.';
    }
  }

  Future<void> _saveText() async {
    final String text = _textController.text.trim();
    if (text.isEmpty) {
      _showMessage('لا يوجد نص لحفظه.');
      return;
    }
    if (_isSaving) return;

    setState(() => _isSaving = true);

    bool saved = false;
    try {
      saved = await widget.onSave(_titleController.text, text);
    } catch (_) {
      saved = false;
    }

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      if (saved) {
        _titleController.clear();
        _textController.clear();
        _selectedImagePath = null;
      }
    });

    _showMessage(
      saved
          ? 'تم حفظ النص في قسم المحفوظات بنجاح.'
          : 'تعذر حفظ النص. حاول مرة أخرى.',
    );
  }

  Future<void> _copyText() async {
    final String text = _textController.text.trim();
    if (text.isEmpty) {
      _showMessage('لا يوجد نص لنسخه.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    _showMessage('تم نسخ النص.');
  }

  Future<void> _shareText() async {
    final String text = _textController.text.trim();
    if (text.isEmpty) {
      _showMessage('لا يوجد نص لمشاركته.');
      return;
    }
    final String title = _titleController.text.trim();
    try {
      await shareText(context, text, subject: title.isEmpty ? null : title);
    } catch (_) {
      _showMessage('تعذر فتح قائمة المشاركة.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'لغة النص في الصورة',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedLang,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.translate),
                    ),
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: 'ara+eng',
                        child: Text('عربي + إنجليزي'),
                      ),
                      DropdownMenuItem<String>(
                        value: 'ara',
                        child: Text('عربي فقط (دقة أعلى)'),
                      ),
                      DropdownMenuItem<String>(
                        value: 'eng',
                        child: Text('إنجليزي فقط (دقة أعلى)'),
                      ),
                    ],
                    onChanged: _isProcessing || _isSaving
                        ? null
                        : (String? value) {
                            if (value != null) {
                              setState(() => _selectedLang = value);
                            }
                          },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اختر لغة النص الموجود في الصورة لتحسين دقة الاستخراج.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isProcessing || _isSaving
                      ? null
                      : () => _pickAndExtractText(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('الكاميرا'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: kBrandColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isProcessing || _isSaving
                      ? null
                      : () => _pickAndExtractText(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('الاستوديو'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_selectedImagePath != null) ...<Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(_selectedImagePath!),
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder:
                    (BuildContext context, Object error, StackTrace? stack) =>
                        const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_isProcessing)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: <Widget>[
                    const CircularProgressIndicator(),
                    const SizedBox(height: 14),
                    Text(
                      'جاري استخراج النص بدون إنترنت...',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'قد تستغرق العملية بضع ثوانٍ حسب حجم الصورة.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...<Widget>[
            TextField(
              controller: _titleController,
              textAlign: TextAlign.start,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'عنوان النص (اختياري للحفظ)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              minLines: 6,
              maxLines: 10,
              textAlign: TextAlign.start,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                hintText: 'سيظهر النص المستخرج هنا ويمكنك تعديله...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: _isSaving ? null : _saveText,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: const Text('حفظ'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: _isSaving ? null : _copyText,
                  icon: const Icon(Icons.copy),
                  tooltip: 'نسخ النص',
                ),
                IconButton.filledTonal(
                  onPressed: _isSaving ? null : _shareText,
                  icon: const Icon(Icons.share),
                  tooltip: 'مشاركة',
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.lock_outline, size: 15, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'تتم المعالجة على جهازك بدون إنترنت.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
