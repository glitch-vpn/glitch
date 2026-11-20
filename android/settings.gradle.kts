pluginManagement {
    // Flutter records outputs by the path text it was started with. A junction or a
    // symlink is the same directory and a different path, so comparing the file
    // identity would let the build through. The check is before includeBuild so a
    // linked checkout stops before that build starts.
    val startedAndroidDirectory = settingsDir.toPath().toAbsolutePath().normalize()
    val resolvedAndroidDirectory = startedAndroidDirectory.toRealPath()
    if (startedAndroidDirectory != resolvedAndroidDirectory) {
        val folderToBuildFrom = requireNotNull(resolvedAndroidDirectory.parent)
        val folderThisBuildStartedFrom = requireNotNull(startedAndroidDirectory.parent)
        throw GradleException(
            "Build from $folderToBuildFrom.\n" +
                "This build started from $folderThisBuildStartedFrom, a link to that folder. " +
                "A build through a link leaves the app without its fonts and native libraries.\n" +
                "Change to $folderToBuildFrom and build from there. A terminal or an editor opened on the link is still on it.",
        )
    }

    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.13.1" apply false
    id("org.jetbrains.kotlin.android") version "2.3.0" apply false
}

dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}

include(":app")
