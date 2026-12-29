import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")

    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// Patrol says so of its own builds. A run removes the app it tested with all its data, so that app
// is never one a person uses. Also `package_name` in pubspec.yaml.
val runsScenarios = project.hasProperty("patrol-enabled")

// The release that integration_test/outlives presses and ends from another package. Signed with the debug key.
val isOutlived = project.hasProperty("outlives")

// Without that word there is no test app, so nothing can run the scenarios on the debug build.
androidComponents {
    beforeVariants { it.androidTest.enable = runsScenarios }
}

android {
    namespace = "io.github.glitchvpn.glitch"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlin {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
        }
    }

    defaultConfig {

        // The namespace above is the same id, and so is the Kotlin package under
        // android/app/src. Also in lib/data/vpn/routing_rules_service.dart
        // (`ownPackageIds`), with the debug build's suffix below, and in
        // `playPageUrl` (lib/data/updates/app_update.dart).
        applicationId = "io.github.glitchvpn.glitch"


        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Runs the scenarios of integration_test/, each in a process of its own.
        testInstrumentationRunner = "pl.leancode.patrol.PatrolJUnitRunner"

        // Supported locales
        androidResources.localeFilters.addAll(listOf("en", "ru", "tr", "zh-rCN", "es", "de"))
    }

    testOptions {
        // No clearPackageData: MIUI refuses it.
        execution = "ANDROIDX_TEST_ORCHESTRATOR"
    }

    // The Dart side reads the chosen flavour as `appFlavor` (package:flutter/services.dart), which
    // `--flavor` sets; the names below are the values it returns.
    flavorDimensions += "distribution"
    productFlavors {
        // Google Play: never installs an update itself.
        create("play") {
            dimension = "distribution"
        }
        // GitHub Releases: downloads an update's APK and hands it to the installer, so its flavour
        // manifest alone declares REQUEST_INSTALL_PACKAGES.
        create("github") {
            dimension = "distribution"
        }
    }

    // `--split-per-abi` also makes one APK with all three ABIs, from the same compiled Dart and core.
    splits.abi.isUniversalApk = true

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { path -> file(path as String) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    if (isOutlived) sourceSets["release"].res.srcDir("src/outlives/res")

    buildTypes {
        debug {
            applicationIdSuffix = if (runsScenarios) ".scenarios" else ".debug"
        }
        release {
            signingConfig = signingConfigs.getByName(if (isOutlived) "debug" else "release")
            if (isOutlived) applicationIdSuffix = ".outlives"
        }
    }
    

    packaging {
        jniLibs {
            useLegacyPackaging = true

            // Flutter refuses a bundle whose libflutter.so or libapp.so kept symbols, so only the
            // core, a prebuilt Go library, skips AGP's strip.
            keepDebugSymbols.add("**/libglitchcore.so")

            // The core ships for armeabi-v7a, arm64-v8a and x86_64: a plugin's library for another
            // ABI left in would let a phone of that ABI install a build that cannot load the core.
            // Flutter's own libraries follow `--target-platform` (docs/map/release.md).
            excludes += listOf("lib/armeabi/**", "lib/x86/**")
        }
        resources {

            excludes.addAll(listOf(
                "/META-INF/{AL2.0,LGPL2.1}",
                "/META-INF/DEPENDENCIES",
                "/META-INF/LICENSE",
                "/META-INF/LICENSE.txt",
                "/META-INF/NOTICE",
                "/META-INF/NOTICE.txt"
            ))

            pickFirsts.addAll(listOf(
                "**/*.so",
                "**/libc++_shared.so"
            ))
        }
    }
    

    sourceSets {
        getByName("main") {
            jniLibs.srcDirs("src/main/jniLibs")
            assets.srcDirs("src/main/assets")
        }

        getByName("debug") {
            jniLibs.srcDirs("src/debug/jniLibs")
        }
        getByName("release") {
            jniLibs.srcDirs("src/release/jniLibs")
        }
    }
}

// Android installs no APK over one with a higher version code, and an update leads from the universal APK to an ABI's
// own, so every APK of a build carries one code. Flutter gives a split one 1000 to 4000 more than the universal one;
// this runs after its plugin and wins. The base is above every code published with those additions;
// .github/workflows/release.yml holds each APK to it.
android.applicationVariants.configureEach {
    if (flavorName != "github") return@configureEach
    val sharedVersionCode = 10000 + versionCode
    outputs.forEach { output ->
        (output as com.android.build.gradle.api.ApkVariantOutput).versionCodeOverride = sharedVersionCode
    }
}

dependencies {    
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")


    // Legacy native AAR removed; functionality provided by glitch_vpn_core plugin


    implementation("net.sourceforge.streamsupport:android-retrofuture:1.7.4")
    implementation("net.sourceforge.streamsupport:android-retrostreams:1.7.4")
    implementation("org.slf4j:slf4j-api:2.0.12")
    implementation("com.google.code.findbugs:jsr305:3.0.2")
    

    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.0")

    

    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.work:work-runtime-ktx:2.9.1")
    implementation("androidx.activity:activity-ktx:1.7.2")
    implementation("androidx.fragment:fragment-ktx:1.6.1")
    implementation("com.google.android.material:material:1.12.0")
    implementation("com.google.code.gson:gson:2.10.1")

    testImplementation("junit:junit:4.13.2")
    androidTestUtil("androidx.test:orchestrator:1.5.1")
}

flutter {
    source = "../.."
}
