plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.mu_career_pat_offline"
    compileSdk = 34           // ✅ Fixed: specify compileSdk manually
    ndkVersion = "26.1.10909125"  // ✅ Optional: match your installed NDK version (or remove line)

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.mu_career_pat_offline"
        minSdk = 21              // ✅ You can adjust if Flutter complains
        targetSdk = 34           // ✅ Recommended
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        getByName("release") {
            // TODO: Add your own signing config for the release build.
            // Using debug keys for now so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}
