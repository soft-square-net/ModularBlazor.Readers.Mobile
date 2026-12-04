import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The tenant comes from the build's --dart-define-from-file=tenants/<tenant>.json, which Flutter hands Gradle as
// base64 "dart-defines": APP_ID, APP_NAME and SITE_HOST make one white-label app per tenant.
val dartDefines: Map<String, String> = (project.findProperty("dart-defines") as String?)
    ?.split(",")
    ?.mapNotNull { encoded ->
        val pair = String(Base64.getDecoder().decode(encoded), Charsets.UTF_8).split("=", limit = 2)
        if (pair.size == 2) pair[0] to pair[1] else null
    }
    ?.toMap()
    ?: emptyMap()

android {
    namespace = "net.softsquare.readers_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = dartDefines["APP_ID"] ?: "net.softsquare.readers.demo"
        // The launcher label, escaped for the manifest's XML.
        manifestPlaceholders["appName"] = (dartDefines["APP_NAME"] ?: "Readers")
            .replace("&", "&amp;").replace("<", "&lt;").replace("\"", "&quot;")
        // Links to the site's own pages open in the app (resolved through /v1/resolve).
        manifestPlaceholders["siteHost"] = dartDefines["SITE_HOST"] ?: "demo.localhost"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // No store signing yet: release builds use the debug key until a tenant's signing is set up.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
