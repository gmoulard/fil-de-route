import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Mode choisi à la construction (NL-D-127, NL-D-129) : --dart-define=FILDEROUTE_MODE=reel
// donne la vraie application (org.moulard.filderoute, « Fil de Route ») ; sinon la
// démonstration (org.moulard.filderoute.demo, « Fil de Route démo »), installable à
// côté de la vraie. Flutter passe les --dart-define à Gradle en base64.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.filter { it.isNotEmpty() }
        ?.associate {
            val d = String(Base64.getDecoder().decode(it))
            d.substringBefore("=") to d.substringAfter("=")
        } ?: emptyMap()
val modeReel = dartDefines["FILDEROUTE_MODE"] == "reel"

android {
    namespace = "org.moulard.filderoute"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "org.moulard.filderoute"
        if (!modeReel) applicationIdSuffix = ".demo"
        manifestPlaceholders["appLabel"] = if (modeReel) "Fil de Route" else "Fil de Route démo"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Clé de signature fixe de la production (NL-D-145) : fichier et mots de
    // passe donnés par le workflow « AppAndroidAPK » à partir des secrets
    // ANDROID_KEYSTORE_BASE64, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS et
    // ANDROID_KEY_PASSWORD. Sans eux (poste de développement, démonstration),
    // clé de débogage comme avant.
    val cleProduction = System.getenv("FILDEROUTE_KEYSTORE")?.let { file(it) }?.takeIf { it.exists() }
    signingConfigs {
        if (cleProduction != null) {
            create("production") {
                storeFile = cleProduction
                storePassword = System.getenv("FILDEROUTE_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("FILDEROUTE_KEY_ALIAS")
                // Clé PKCS12 de keytool : même mot de passe que le fichier ;
                // ANDROID_KEY_PASSWORD absent ou vide : celui du fichier.
                keyPassword = System.getenv("FILDEROUTE_KEY_PASSWORD")?.takeIf { it.isNotEmpty() }
                    ?: System.getenv("FILDEROUTE_KEYSTORE_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                if (cleProduction != null && modeReel) signingConfigs.getByName("production")
                else signingConfigs.getByName("debug")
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

dependencies {
    // Canaux natifs (MainActivity.kt) : autorisations, FileProvider, notifications.
    implementation("androidx.core:core-ktx:1.16.0")
}
