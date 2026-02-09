// android/app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.login"          // cámbialo a tu paquete real
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "com.example.login"  // cámbialo igual que namespace
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
    }

 buildTypes {
        debug {
            // En debug NO reduzcas recursos ni código
            isMinifyEnabled = false
            // Asegúrate que esté apagado:
            // (Si no lo tenías, agrégalo; si estaba en otro lado, sobreescribe aquí)
            // shrinkResources provoca el error si está true sin minify
            // Por defecto es false, pero lo dejamos explícito
            // Disponible en AGP moderno:
            // shrinkResources = false
        }
        release {
            // Si quieres shrinking de recursos en release:
            // Activa primero el code shrinking (R8)
            isMinifyEnabled = true
            // Y recién ahí puedes:
            // shrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            // Si aún no tienes firma release, puedes seguir con la de debug:
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.1.0")

    // Firebase BOM (alinear versiones)
    implementation(platform("com.google.firebase:firebase-bom:33.3.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-messaging")

    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")

    // Otras dependencias las gestiona Flutter automáticamente
}
