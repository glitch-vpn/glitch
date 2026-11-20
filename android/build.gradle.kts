import com.android.build.api.dsl.ApplicationExtension
import com.android.build.api.variant.LibraryAndroidComponentsExtension

allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")

    pluginManager.withPlugin("com.android.library") {
        val appNdkVersion = rootProject.project(":app").extensions.getByType<ApplicationExtension>().ndkVersion
        extensions.getByType<LibraryAndroidComponentsExtension>().finalizeDsl {
            it.ndkVersion = appNdkVersion
        }
    }
}

// Force compileSdk 36 for plugins that ship with lower (e.g. fluttertoast at 33)
gradle.afterProject {
    val android = extensions.findByType<com.android.build.gradle.BaseExtension>()
    if (android != null && name != "app") {
        android.compileSdkVersion(36)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
