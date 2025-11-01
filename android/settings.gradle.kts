pluginManagement {
    val flutterSdkPath =
        run {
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
        gradlePluginPortal()
        // ✅ Thêm repo cục bộ Flutter
        maven {
            url = uri("${settingsDir}/../build/host/outputs/repo")
        }
    }
}

dependencyResolutionManagement {
    // ✅ Bắt buộc Flutter mới dùng FAIL_ON_PROJECT_REPOS hoặc PREFER_SETTINGS
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        google()
        mavenCentral()
        // ✅ Thêm repo Flutter SDK cục bộ
        maven {
            url = uri("${settingsDir}/../build/host/outputs/repo")
        }
        // ✅ Repo online của Flutter (bắt buộc cho build release)
        maven {
            url = uri("https://storage.googleapis.com/download.flutter.io")
        }
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"

    id("com.android.application") version "8.7.1" apply false

    // START: FlutterFire Configuration
    id("com.google.gms.google-services") version "4.3.15" apply false
    // END: FlutterFire Configuration

    // ✅ Cập nhật Kotlin lên >=2.1.0 để tránh cảnh báo
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

include(":app")
