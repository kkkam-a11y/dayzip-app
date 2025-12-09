import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localProperties.load(FileInputStream(localPropertiesFile))
}

// *** 아까 제가 이 두 줄을 빼먹었습니다. 죄송합니다! ***
val flutterVersionCode = localProperties.getProperty("flutter.versionCode")
val flutterVersionName = localProperties.getProperty("flutter.versionName")

android {
    namespace = "com.example.dayzip" // 형, 여기 패키지명 확실하죠?
    compileSdk = 36
    ndkVersion = "27.0.12077973" // flutter.ndkVersion 대신 명시적으로 넣는 게 안전합니다.

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    sourceSets {
        getByName("main").java.srcDirs("src/main/kotlin")
    }

    defaultConfig {
        applicationId = "com.example.dayzip" 
        minSdk = flutter.minSdkVersion // flutter.minSdkVersion 대신 숫자로 넣었습니다 (Firebase 최소 23 권장)
        targetSdk = 34
        versionCode = flutterVersionCode?.toInt() ?: 1
        versionName = flutterVersionName ?: "1.0"
    }

    buildTypes {
        release {
            isShrinkResources = false
            isMinifyEnabled = false
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // 🔥 Firebase BOM 추가
    implementation(platform("com.google.firebase:firebase-bom:32.7.0"))
}
