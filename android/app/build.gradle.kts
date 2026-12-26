plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.muhammadalam.harf"
    compileSdk = flutter.compileSdkVersion
    // Flutter's default NDK (r28) links native code with 16 KB page alignment.
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.muhammadalam.harf"
        // Android 7.0+.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    packaging {
        // Keep native libraries uncompressed and page-aligned in the APK
        // (required for 16 KB page-size devices).
        jniLibs {
            useLegacyPackaging = false
        }
    }

    buildTypes {
        release {
            // No release keystore yet: release APKs are signed with the debug key
            // so they install directly. Replace with a real signingConfig before
            // publishing to Google Play.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
