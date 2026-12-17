import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// ========= KEYS ==========
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {

    // 🔥 ВАЖЛИВО: namespace НЕ МОЖЕ бути com.example
    namespace = "ua.asfinia.mitsuri"

    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // ========= Java 8+ + Desugaring (для локальних нотіфікацій) 🔥 =========
    compileOptions {
        // тут залишаємо 11 як було
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11

        // 🟣 ОБОВ'ЯЗКОВО для flutter_local_notifications
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // 🔥 ВАЖЛИВО: applicationId мусить бути УНІКАЛЬНОЮ
        applicationId = "ua.asfinia.mitsuri"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

// =================================================
// 🔥 ДЛЯ LOCAL NOTIFICATIONS (ОБОВ'ЯЗКОВО)
// =================================================
dependencies {
    // для розгортання Java 8 функцій
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")

    // local_auth (відбиток/Face ID): BiometricPrompt потребує AppCompat-теми на Android ≤ 8
    implementation("androidx.appcompat:appcompat:1.7.0")
}
