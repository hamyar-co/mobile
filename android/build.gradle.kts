allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

// Force every plugin subproject (connectivity_plus, flutter_secure_storage,
// image_picker_android, etc.) to compile against API 36. Several of the
// transitive androidx dependencies they pull in now require compileSdk ≥ 34
// and complain loudly ("requires libraries and applications that depend on
// it to compile against version 34 or later"). Without this, the AAR
// metadata check fails the release build.
subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.gradle.LibraryExtension>("android") {
            compileSdk = 36
        }
    }
}

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
