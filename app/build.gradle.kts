plugins {
    id("com.android.application")
}
android {
    namespace = "ir.familyfun.app"
    compileSdk = 35
    defaultConfig {
        applicationId = "ir.familyfun.app"
        minSdk = 23
        targetSdk = 28
        versionCode = 2
        versionName = "0.2.0"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }
}
