import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// AdMob application id for the manifest placeholder: this app's real id,
// committed in android/gradle.properties. A non-blank ADMOB_APP_ID_ANDROID
// env var overrides it only in release_proof.yml, which explicitly injects
// Google test ids for emulator proof; CI/release builds set no such env.
// A blank env var must never mask the committed real id, and there is no
// test-id fallback in the release path.
val admobAppId: String =
    (System.getenv("ADMOB_APP_ID_ANDROID")?.trim()?.takeIf { it.isNotEmpty() }
        ?: (project.findProperty("ADMOB_APP_ID_ANDROID") as String?)?.trim())
        ?.takeIf { it.startsWith("ca-app-pub-") }
        ?: throw GradleException(
            "ADMOB_APP_ID_ANDROID is missing. Set it in android/gradle.properties."
        )

android {
    namespace = "com.roidnet.nclexrn"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    lint {
        checkReleaseBuilds = false
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.roidnet.nclexrn"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = admobAppId
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
