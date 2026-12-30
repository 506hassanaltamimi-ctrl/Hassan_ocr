# Hassan Altamimi OCR

تطبيق Flutter لاستخراج النصوص **العربية والإنجليزية** من الصور، ويعمل **بدون إنترنت**، مع حفظ النصوص محلياً في قاعدة بيانات SQLite على الهاتف.

> تطوير وحقوق الملكية © Hassan Altamimi

---

## هل يمكن بناء التطبيق داخل بيئة الهاتف الحالية؟

**لا.** البيئة الحالية هي بيئة Android (تطبيق Acode) ولا تحتوي على:

- Flutter SDK أو Dart SDK
- Java / JDK
- Android SDK (platforms / build-tools)
- Gradle

كما أن المساحة الحرة على التخزين لا تكفي: ملف Flutter SDK الحالي وحده حجمه المضغوط حوالي **1.5 GB** ويحتاج بعد فك الضغط إلى عدة جيجابايت، إضافة إلى Android SDK وGradle وJDK.

لذلك تم إنشاء **المشروع كاملاً وجاهزاً للبناء** في المجلد:

```
hassan_altamimi_ocr/
```

كل ما يلزم هو فتح المجلد على جهاز كمبيوتر (أو خدمة CI مثل GitHub Actions) به Flutter وAndroid SDK وتنفيذ أوامر البناء الموجودة أدناه.

---

## المتطلبات على جهاز البناء

| المتطلب | الإصدار |
|---|---|
| Flutter | 3.50.x مستقر (تم تجهيز المشروع على 3.50.4، Dart 3.14) |
| Java / JDK | 17 أو أحدث |
| Android SDK | API 36 (compileSdk / targetSdk) |
| اتصال إنترنت | مطلوب **أول مرة فقط** لتحميل الحزم أثناء البناء |

> إذا كان لديك إصدار أقدم من Flutter فحدّثه أولاً عبر `flutter upgrade`، لأن قوالب أندرويد في هذا المشروع تستخدم AGP 9.3.1 وGradle 9.5.0 الخاصين بـ Flutter 3.50.x.

> بعد بناء الـ APK وتثبيته على الهاتف لا يحتاج التطبيق إلى أي اتصال بالإنترنت؛ فملفات OCR مخزنة داخل التطبيق نفسه.

---

## خطوات البناء

```bash
# 1) التأكد من البيئة
flutter doctor -v

# 2) الدخول إلى المشروع
cd "hassan_altamimi_ocr"

# 3) تحميل نماذج اللغة (إن لم تكن موجودة في assets/tessdata)
bash tool/fetch_tessdata.sh

# 4) تحميل الحزم
flutter pub get

# 5) (اختياري) تشغيل الاختبارات
flutter test

# 6) بناء APK للإصدار
flutter build apk --release
```

ستجد الناتج في:

```
build/app/outputs/flutter-apk/app-release.apk
```

لتقليل حجم الملف يمكن بناء APK منفصل لكل معمارية:

```bash
flutter build apk --release --split-per-abi
```

أو البناء والتثبيت مباشرة على هاتف موصول بالكمبيوتر:

```bash
flutter run --release
```

> **ملاحظة التوقيع:** نسخة `release` موقّعة حالياً بمفتاح `debug` حتى تعمل الأوامر مباشرة. للنشر على Google Play يجب إنشاء `keystore` خاص وتعديل `android/app/build.gradle.kts` (القسم `signingConfigs`). لا تستخدم مفتاح debug للنشر العام.

> **ملاحظة الصلاحيات (Linux / macOS):** إذا ظهرت رسالة `Permission denied` تخص `gradlew` بعد نقل المشروع، نفّذ:
> ```bash
> chmod +x android/gradlew
> ```

### بديل: البناء في السحابة عبر GitHub Actions

إذا لم يتوفر لديك جهاز كمبيوتر عليه Flutter، يمكنك رفع المشروع إلى مستودع GitHub ثم تشغيل ملف البناء الجاهز:

1. ارفع محتويات مجلد `hassan_altamimi_ocr` إلى مستودع GitHub (الفرع الرئيسي `main`).
2. من تبويب **Actions** اختر **Build Android APK** ثم **Run workflow**.
3. بعد انتهاء البناء حمّل الملف `hassan-altamimi-ocr-apk` من قسم **Artifacts**؛ يحتوي على `app-release.apk`.

الملف الجاهز موجود في `.github/workflows/build-apk.yml` ويستخدم Flutter 3.50.4 وJava 17، وينزّل نماذج اللغة تلقائياً عبر `tool/fetch_tessdata.sh` قبل البناء (لذلك لا تُرفع ملفات `.traineddata` الكبيرة إلى المستودع).

---

## ما الموجود في المشروع؟

```
hassan_altamimi_ocr/
├── lib/
│   ├── main.dart                         # نقطة البداية والثيم واللغة العربية (RTL)
│   ├── models/saved_note.dart            # نموذج النص المحفوظ
│   ├── services/notes_repository.dart    # قاعدة بيانات SQLite المحلية
│   ├── screens/
│   │   ├── main_navigation_screen.dart   # التنقل + شريط الحقوق
│   │   ├── scanner_screen.dart           # الكاميرا/الاستوديو + استخراج النص
│   │   └── saved_notes_screen.dart       # المحفوظات: عرض/نسخ/مشاركة/حذف
│   └── utils/                            # الألوان + المشاركة
├── assets/
│   ├── tessdata_config.json              # قائمة ملفات اللغة المطلوبة لمكتبة tesseract_ocr
│   └── tessdata/                         # تُنزَّل نماذج اللغة هنا عبر tool/fetch_tessdata.sh
│       ├── ara.traineddata               # نموذج اللغة العربية (tessdata_best)
│       └── eng.traineddata               # نموذج اللغة الإنجليزية (tessdata_best)
├── tool/fetch_tessdata.sh                # تنزيل نماذج اللغة (يستخدمه GitHub Actions أيضاً)
├── android/                              # مشروع أندرويد كامل (Kotlin DSL)
├── test/saved_note_test.dart             # اختبارات بسيطة للنموذج
├── pubspec.yaml
└── README.md
```

---

## التعديلات التي أُجريت على الكود الأصلي في `File.txt`

الكود الموجود في الملف النصي لم يكن يعمل كما هو، وتم إصلاح ما يلي:

1. **الكود الأصلي مكسور في النص:** يحتوي على عبارات `Use code with caution.` وسطور مثل `icon: const Icon(Icons.save),` خارج مكانها الصحيح (بدون إزاحة)، وهذا يمنع الترجمة. تمت إعادة كتابة الكود كاملاً وبشكل منظم في ملفات منفصلة.
2. **استبدال مكتبة متوقفة:** مكتبة `flutter_tesseract_ocr` أصبحت **discontinued** والبديل المقترح من pub.dev هو `tesseract_ocr` (الإصدار 0.6.0). تم تحديث الاستدعاء إلى:
   ```dart
   TesseractOcr.extractText(
     imagePath,
     config: OCRConfig(
       language: 'ara+eng',
       engine: OCREngine.tesseract,
       options: {TesseractConfig.preserveInterwordSpaces: '1'},
     ),
   )
   ```
3. **ملفات اللغة و`tessdata_config.json`:** المكتبة الجديدة تحتاج إلى `assets/tessdata_config.json` يذكر أسماء ملفات `.traineddata`، وإلى تعريف كل ملف في `pubspec.yaml`. تمت إضافتها فعلياً إلى المشروع (وليس مجرد شرح في README)، لذلك سيعمل الاستخراج بدون إنترنت.
4. **SQLite بدلاً من SharedPreferences:** النص المرفق يذكر SQLite لكن الكود استخدم `shared_preferences`. تم تنفيذ `NotesRepository` باستخدام `sqflite` مع جدول `notes` ومعرّفات تلقائية، والحذف يتم بالمعرّف بدلاً من الفهرس.
5. **إصلاح حفظ النصوص:** الكود الأصلي كان يحفظ `List<Map<String, String>>` كنص JSON داخل SharedPreferences دون معالجة أخطاء. الآن الحفظ والإضافة والحذف كلها عبر قاعدة البيانات مع حالات تحميل وخطأ وإعادة محاولة.
6. **`share_plus` الجديدة:** تم استخدام `SharePlus.instance.share(ShareParams(...))` بدلاً من `Share.share` القديم، مع تحديد `sharePositionOrigin` لدعم iPad.
7. **الحفاظ على حالة شاشة المسح:** تم استخدام `IndexedStack` بدلاً من إعادة إنشاء الشاشات في كل `build`، حتى لا يضيع النص المستخرج عند الانتقال إلى المحفوظات والعودة.
8. **معالجة الأخطاء و`mounted`:** تمت إضافة فحوصات `mounted` / `context.mounted` بعد كل عملية غير متزامنة، ورسائل عربية واضحة لأخطاء الكاميرا والأذونات وملفات OCR، مع منع الضغط المتكرر أثناء المعالجة.
9. **واجهة عربية صحيحة (RTL):** تمت إضافة `flutter_localizations` وتحديد `locale: Locale('ar')`، وإصلاح النص المقلوب `':لغة النص في الصورة'` ليصبح `DropdownButtonFormField` بعنوان صحيح.
10. **تحسينات إضافية:** معاينة الصورة المختارة، تأكيد قبل الحذف، نسخ/مشاركة من المحفوظات، تنسيق التاريخ، زر حفظ مع مؤشر تحميل، وشاشة فارغة/خطأ أوضح.
11. **إعدادات أندرويد كاملة:** تم إنشاء `android/` كاملاً (Gradle wrapper + AGP 9.3.1 + Kotlin 2.4.20) بمعرّف التطبيق `com.hassan.altamimi.ocr` واسم العرض `Hassan Altamimi OCR`. لا يوجد إذن `INTERNET` في نسخة الإصدار؛ المعالجة محلية بالكامل.

---

## ملاحظات مهمة

- **حجم التطبيق:** نماذج `tessdata_best` (عربي + إنجليزي) حجمها حوالي 28 MB. إذا أردت APK أصغر وأسرع يمكنك استبدال الملفين بنسختي `tessdata_fast` من مستودع Tesseract مع الحفاظ على نفس الأسماء:
  - `https://github.com/tesseract-ocr/tessdata_fast/raw/main/ara.traineddata`
  - `https://github.com/tesseract-ocr/tessdata_fast/raw/main/eng.traineddata`
  ثم `flutter clean && flutter pub get && flutter build apk --release`.
- **دقة القراءة العربية:** اختر اللغة الصحيحة قبل المسح (عربي فقط أو عربي + إنجليزي)، والتقط الصورة بإضاءة جيدة وبشكل مستقيم، ويفضّل أن يملأ النص معظم الصورة. يمكن لاحقاً إضافة مكتبة `image_cropper` لقص الصورة قبل القراءة.
- **الأذونات:** `image_picker` يستخدم واجهة اختيار الصور في النظام والكاميرا عبر Intent، ولا يحتاج إلى أذونات تخزين/كاميرا في `AndroidManifest.xml`. إذا رفض المستخدم إذن الكاميرا أو الصور ستظهر رسالة توضيحية.
- **iOS:** لم يتم إنشاء مجلد `ios/` لأن البناء يحتاج إلى macOS/Xcode. يمكن إضافته لاحقاً على جهاز Mac عبر `flutter create --platforms=ios .` ثم اتباع تعليمات إعداد Swift Package Manager الخاصة بمكتبة `tesseract_ocr`.
- **لا يوجد اتصال بالإنترنت وقت التشغيل:** الكاميرا/المعرض يعملان محلياً، وTesseract يقرأ ملفات اللغة من داخل التطبيق، والنصوص تحفظ في SQLite على الهاتف.
