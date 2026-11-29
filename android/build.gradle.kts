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
    project.evaluationDependsOn(":app")
}

// Some plugins (flutter_secure_storage 9, geolocator_android 4) still compile as Java 8: javac's "obsolete" warning is theirs.
subprojects {
    tasks.withType<JavaCompile>().configureEach { options.compilerArgs.add("-Xlint:-options") }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
