plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.englishbd.videocompressor"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.englishbd.videocompressor"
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

    val uploadStore = providers.environmentVariable("VC_UPLOAD_KEYSTORE").orNull
    val uploadAlias = providers.environmentVariable("VC_UPLOAD_KEY_ALIAS").orNull
    val uploadStorePassword = providers.environmentVariable("VC_UPLOAD_STORE_PASSWORD").orNull
    val uploadKeyPassword = providers.environmentVariable("VC_UPLOAD_KEY_PASSWORD").orNull
    val uploadSigning = if (
        !uploadStore.isNullOrBlank() && !uploadAlias.isNullOrBlank() &&
        !uploadStorePassword.isNullOrBlank() && !uploadKeyPassword.isNullOrBlank()
    ) {
        signingConfigs.create("videoCompressorUpload") {
            storeFile = file(uploadStore)
            keyAlias = uploadAlias
            storePassword = uploadStorePassword
            keyPassword = uploadKeyPassword
        }
    } else null

    buildTypes {
        debug {
            manifestPlaceholders["admobAppId"] = "ca-app-pub-3940256099942544~3347511713"
        }
        release {
            signingConfig = uploadSigning
            manifestPlaceholders["admobAppId"] = "ca-app-pub-7179434912496551~3430403029"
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
    implementation("androidx.media3:media3-transformer:1.11.1")
    implementation("androidx.media3:media3-effect:1.11.1")
    implementation("androidx.core:core-ktx:1.16.0")
}
