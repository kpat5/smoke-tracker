import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The Google Play upload key. DRAG_KEY_PROPERTIES holds the path of a
// properties file kept outside the repository; see the README.
val uploadKeyFile = System.getenv("DRAG_KEY_PROPERTIES")?.let { File(it) }
val uploadKey = Properties().apply {
    uploadKeyFile?.inputStream()?.use { load(it) }
}

android {
    namespace = "com.karanpatrick.smoketracker.mobile"
    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // Permanent once the app is on Google Play.
        applicationId = "com.karanpatrick.smoketracker.mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        // Google Play needs 36 for new apps; this Flutter defaults to 35.
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (uploadKeyFile != null) {
            create("upload") {
                storeFile = uploadKeyFile.resolveSibling(uploadKey.getProperty("storeFile"))
                storePassword = uploadKey.getProperty("storePassword")
                keyAlias = uploadKey.getProperty("keyAlias")
                keyPassword = uploadKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Without the upload key, sign with the debug key so test APKs
            // still build. Google Play rejects those.
            signingConfig = signingConfigs.getByName(
                if (uploadKeyFile != null) "upload" else "debug"
            )
        }
    }
}

flutter {
    source = "../.."
}
