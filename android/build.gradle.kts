import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory

plugins {
    // 🔧 Plugins principais — sem versões fixas
    id("com.android.application") apply false
    id("org.jetbrains.kotlin.android") apply false

    // 🔥 Plugin do Google Services (Firebase) — sem versão fixa
    id("com.google.gms.google-services") apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 🏗️ Define novo diretório de build (mantém o projeto limpo)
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

// 🧹 Tarefa clean
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
