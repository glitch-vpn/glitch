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

android {
    namespace = "app.glitch.vpn"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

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

        // Also in lib/data/vpn/routing_rules_service.dart (`ownPackageIds`), with
        // the debug build's suffix below.
        applicationId = "app.glitch.vpn"


        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Supported locales
        androidResources.localeFilters.addAll(listOf("en", "ru", "tr", "zh-rCN", "es", "de"))
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { path -> file(path as String) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
        }
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
    

    packaging {
        jniLibs {
            useLegacyPackaging = true

            // Flutter refuses a bundle whose libflutter.so or libapp.so kept symbols, so only the
            // core, a prebuilt Go library, skips AGP's strip.
            keepDebugSymbols.add("**/libglitchcore.so")

            // The core ships for arm64-v8a and x86_64 only: a plugin's 32-bit library left in would
            // let a 32-bit phone install a build that cannot load the core. Flutter's own
            // libraries follow `--target-platform` (docs/map/release.md).
            excludes += listOf("lib/armeabi-v7a/**", "lib/armeabi/**", "lib/x86/**")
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
    

    splits {
        abi {
            isEnable = false
            isUniversalApk = false
            reset()
            include("arm64-v8a", "armeabi-v7a", "x86", "x86_64")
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
    implementation("androidx.activity:activity-ktx:1.7.2")
    implementation("androidx.fragment:fragment-ktx:1.6.1")
    implementation("com.google.android.material:material:1.12.0")
    implementation("com.google.code.gson:gson:2.10.1")
}

flutter {
    source = "../.."
}
