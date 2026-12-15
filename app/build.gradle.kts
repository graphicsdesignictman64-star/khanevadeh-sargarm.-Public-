plugins {
    id("com.android.application")
}
android {
    namespace = "ir.familyfun.app"
    compileSdk = 35
    defaultConfig {
        // Unique package ID keeps Shabneshin install/update identity separate from Family Fun.
        applicationId = "ir.shabneshin.app"
        minSdk = 23
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }
}
