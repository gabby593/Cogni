// android/settings.gradle.kts
pluginManagement {
    val flutterSdkPath = run {
        val p = java.util.Properties()
        file("local.properties").inputStream().use { p.load(it) }
        val path = p.getProperty("flutter.sdk")
        require(path != null) { "flutter.sdk not set in local.properties" }
        path
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
    id("com.google.gms.google-services") version "4.4.2" apply false
}

// 🔧 CAMBIO CLAVE: no usar FAIL_ON_PROJECT_REPOS porque Flutter agrega maven()
dependencyResolutionManagement {
    // Antes: repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    // Ahora:
    repositoriesMode.set(RepositoriesMode.PREFER_PROJECT)
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
        // Flutter agrega automáticamente su propio repositorio maven()
    }
}

rootProject.name = "login"
include(":app")
