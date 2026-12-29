import java.security.KeyStore
import java.security.MessageDigest
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Keep the Android-restricted Maps key out of source and Dart defines.
val mapsKey = providers.environmentVariable("GOOGLE_MAPS_ANDROID_KEY")
    .orElse(providers.gradleProperty("GOOGLE_MAPS_ANDROID_KEY"))
    .orElse("").get().trim()

val signingFile = rootProject.file("key.properties")
val signing = Properties()
if (signingFile.exists()) {
    signingFile.inputStream().use { signing.load(it) }
}

val releaseId = providers.gradleProperty("masarReleaseApplicationId").orNull?.trim()
val preview = providers.gradleProperty("masarPreview").orNull == "true"
val firebase = Properties()
providers.gradleProperty("masarFirebaseProperties").orNull?.let { path ->
    file(path).inputStream().use { firebase.load(it) }
}
val signingReady = listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
    .all { !signing.getProperty(it).isNullOrBlank() }
val store = if (signingReady) file(signing.getProperty("storeFile")) else null

android {
    namespace = "com.example.delivery_portal"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        resValues = true
    }

    defaultConfig {
        // Keep debug and existing installs stable until an operator specifies an ID.
        applicationId = releaseId ?: "com.example.delivery_portal"
        if (preview) applicationIdSuffix = ".preview"
        resValue("string", "masar_maps_key", mapsKey)
        if (firebase.isNotEmpty()) {
            val expected = applicationId + (if (preview) ".preview" else "")
            require(firebase.getProperty("package_name") == expected) {
                "Firebase package_name must match the Android application ID."
            }
            listOf("google_app_id", "google_api_key", "gcm_defaultSenderId", "project_id").forEach { key ->
                val value = requireNotNull(firebase.getProperty(key)) { "Missing Firebase Android setting " + key }
                require(value.isNotBlank())
                resValue("string", key, value)
            }
        }
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (signingReady) {
            create("release") {
                keyAlias = signing.getProperty("keyAlias")
                keyPassword = signing.getProperty("keyPassword")
                storeFile = store
                storePassword = signing.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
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

dependencies {
    implementation("com.google.android.gms:play-services-maps:20.0.0")
    implementation("com.google.firebase:firebase-messaging:24.1.0")
}

// A release must have an explicitly confirmed package and signing certificate.
// Debug and preview development do not require any signing configuration.
val verifyMasarRelease = tasks.register("verifyMasarRelease") {
    doLast {
        require(!preview && !releaseId.isNullOrBlank()) {
            "Confirm masarReleaseApplicationId and disable masarPreview before distribution."
        }
        val signerFile = store
        require(signerFile != null && signerFile.isFile) { "Provide a complete android/key.properties." }
        val expected = signing.getProperty("expectedSigningSha256", "").replace(":", "").trim()
        require(expected.matches(Regex("[a-fA-F0-9]{64}"))) {
            "Set expectedSigningSha256 to the approved signing certificate fingerprint."
        }
        val keyStore = KeyStore.getInstance(signerFile, signing.getProperty("storePassword").toCharArray())
        val alias = signing.getProperty("keyAlias")
        require(keyStore.isKeyEntry(alias)) { "Signing alias has no private key." }
        val actual = MessageDigest.getInstance("SHA-256").digest(keyStore.getCertificate(alias).encoded)
            .joinToString("") { "%02x".format(it) }
        require(actual.equals(expected, ignoreCase = true)) {
            "The signing certificate does not match the approved fingerprint."
        }
    }
}
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    dependsOn(verifyMasarRelease)
}
