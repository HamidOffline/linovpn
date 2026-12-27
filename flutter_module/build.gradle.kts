plugins {
    id("com.android.library")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.linovpn.flutter"
    compileSdk = 37

    defaultConfig {
        minSdk = 29
    }
}

flutter {
    source = "."
}
