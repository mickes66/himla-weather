import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.himlaweather.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Fast för alltid: Android och Play känner igen appen på det.
        applicationId = "com.himlaweather.app"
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

    // Releasenyckeln: android/key.properties (inte i git) pekar på
    // keystoren och har lösenordet. Utan den (t.ex. F-Droid, som signerar
    // själv) blir releasen debugsignerad; testversion.sh vägrar sådana.
    val keyFile = rootProject.file("key.properties")
    val release = keyFile.exists()
    if (release) {
        val key = Properties().apply { keyFile.inputStream().use { load(it) } }
        signingConfigs {
            create("release") {
                storeFile = file(key.getProperty("storeFile"))
                storePassword = key.getProperty("storePassword")
                keyAlias = key.getProperty("keyAlias")
                keyPassword = key.getProperty("keyPassword")
            }
        }
    }

    // Inget krypterat beroendeblock (bara Google kan läsa det) i
    // signeringsblocket: IzzyOnDroid och F-Droid flaggar det.
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (release) "release" else "debug")
            proguardFiles("proguard-rules.pro")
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
    // Regnnotisens kontroll var 15:e minut i bakgrunden (RainCheck.kt).
    implementation("androidx.work:work-runtime:2.12.0")
    // Notistexterna testas mot samma fall som appens (RainCheckTest.kt).
    testImplementation("junit:junit:4.13.2")
    // Riktig org.json i testerna (Androids är bara stubbar där), för
    // SMHI:s varningar (WarningCheckTest.kt).
    testImplementation("org.json:json:20240303")
}
