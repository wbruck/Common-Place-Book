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

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    // Some plugins (file_picker 8.x) still compile against an older SDK than
    // their AndroidX dependencies allow. Raise those to the app's compileSdk.
    // Registered before evaluationDependsOn so it runs ahead of AGP's own
    // afterEvaluate work.
    afterEvaluate {
        extensions.findByType<com.android.build.api.dsl.LibraryExtension>()?.apply {
            val minCompileSdk = 36
            if ((compileSdk ?: 0) < minCompileSdk) {
                compileSdk = minCompileSdk
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
