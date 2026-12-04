plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services") apply false
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val inventoryLab = providers.gradleProperty("cyberUdayInventoryLab").orNull == "true"
if (!inventoryLab) {
    apply(plugin = "com.google.gms.google-services")
} else {
    require(providers.gradleProperty("cyberUdayLabOutput").isPresent) {
        "The Android inventory lab requires a separate Gradle output directory."
    }
    require(providers.gradleProperty("target").orNull?.endsWith(
        "/test/support/android_inventory_lab.dart",
    ) == true) { "Use the dedicated Android inventory lab entry point." }
}

android {
    namespace = "com.example.cyberuday"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Keep this application ID aligned with Firebase Android app and OAuth clients.
        applicationId = "com.example.cyberuday"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        buildConfigField(
            "long",
            "CYBER_UDAY_MAX_FILE_SIZE_BYTES",
            "26214400L",
        )
    }

    buildTypes {
        debug {
            if (inventoryLab) {
                applicationIdSuffix = ".inventorylab"
            }
        }
        release {
            // Local release builds use debug signing until a Play Store keystore is configured.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    if (inventoryLab) {
        sourceSets["debug"].apply {
            manifest.srcFile("src/inventoryLab/AndroidManifest.xml")
            res.srcDir("src/inventoryLab/res")
        }
    }
}

androidComponents {
    if (inventoryLab) {
        beforeVariants(selector().all()) { variant ->
            if (variant.buildType != "debug") variant.enable = false
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.android.tools.build:apksig:8.11.1")
    testImplementation("junit:junit:4.13.2")
}
