allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
    // Flutter's integration_test asks for "1.2+" and the like, for which Gradle lists the
    // versions at Maven Central on a build that has them all.
    configurations.all {
        resolutionStrategy.force(
            "androidx.test:runner:1.5.1",
            "androidx.test:rules:1.5.0",
            "androidx.test.espresso:espresso-core:3.5.0",
        )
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
