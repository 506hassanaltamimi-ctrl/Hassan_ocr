plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.hassan.altamimi.ocr"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.hassan.altamimi.ocr"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // توقيع نسخة الإصدار بمفتاح debug حتى تعمل أوامر flutter run --release و flutter build apk.
            // عند النشر على Google Play استبدل هذا بإعداد keystore خاص بك.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // تعطيل فحوصات Lint أثناء بناء release:
    // مهمة lintVitalAnalyzeRelease تنهار بخطأ داخلي في Lint مع بعض إصدارات AGP/JDK
    // (NoSuchMethodError: List.removeLast) وهذا لا يؤثر على صحة التطبيق أو عمله.
    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
