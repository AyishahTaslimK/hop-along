import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: read from android/key.properties, which is never committed
// (see docs/deferred/STORE.md STORE-7 for how to create the upload keystore).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

fun keystoreValue(name: String): String =
    keystoreProperties.getProperty(name)
        ?: throw GradleException("$name is missing from android/key.properties: see docs/deferred/STORE.md STORE-7")

android {
    namespace = "com.sixthhat.hopalong"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.sixthhat.hopalong"
        // Android 10 and up (docs/ARCHITECTURE.md).
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // A Play bundle must carry the upload key: fail at build time, not at upload.
    // assembleRelease (local `flutter run --release`) keeps the debug fallback.
    if (!keystorePropertiesFile.exists() &&
        gradle.startParameter.taskNames.any { it.contains("bundleRelease", ignoreCase = true) }
    ) {
        throw GradleException("android/key.properties missing: see docs/deferred/STORE.md STORE-7")
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreValue("keyAlias")
                keyPassword = keystoreValue("keyPassword")
                storeFile = file(keystoreValue("storeFile"))
                storePassword = keystoreValue("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // With android/key.properties: the upload key. Without it (a
            // fresh clone), the debug key, so a local release build still
            // runs; such a build cannot be uploaded to Play.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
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
