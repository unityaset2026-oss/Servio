import java.util.Base64
import java.util.Properties
import org.gradle.api.tasks.compile.JavaCompile

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val releaseKeystoreFile = if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use(keystoreProperties::load)
    val configuredStoreFile = keystoreProperties.getProperty("storeFile")
    configuredStoreFile?.let { rootProject.file(it) }
} else {
    null
}

val hasReleaseSigning = releaseKeystoreFile?.exists() == true

fun extractDartDefine(name: String): String? {
    return if (project.hasProperty("dart-defines")) {
        project.property("dart-defines").toString()
            .split(",")
            .mapNotNull { encoded: String ->
                try {
                    String(Base64.getDecoder().decode(encoded)).split("=", limit = 2)
                } catch (_: Exception) { null }
            }
            .firstOrNull { it.size == 2 && it[0] == name }
            ?.get(1)
    } else {
        null
    }
}

fun stripIntegrationTestRegistrant() {
    val registrant = file("src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java")
    if (!registrant.exists()) return

    val integrationTestBlock = """
    try {
      flutterEngine.getPlugins().add(new dev.flutter.plugins.integration_test.IntegrationTestPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin integration_test, dev.flutter.plugins.integration_test.IntegrationTestPlugin", e);
    }
"""

    val updated = registrant.readText().replace(integrationTestBlock, "")
    if (updated != registrant.readText()) {
        registrant.writeText(updated)
    }
}

// Prefer an Android-specific key when provided. Otherwise fall back to the
// package-bound key generated from google-services.json so Android release
// builds do not accidentally use a key restricted for another platform.
val googleMapsApiKey: String = extractDartDefine("GOOGLE_MAPS_ANDROID_API_KEY")
    ?: "@string/google_api_key"

android {
    namespace = "com.servio.servio"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.servio.servio"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["googleMapsApiKey"] = googleMapsApiKey
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = releaseKeystoreFile
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Fall back to the debug key only when a local release keystore
            // has not been configured yet.
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

tasks.withType<JavaCompile>().configureEach {
    doFirst {
        stripIntegrationTestRegistrant()
    }
}
