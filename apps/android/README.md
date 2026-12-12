# Linkeout Android App

This is a native Android application written in **Java** with Android framework views defined in XML. Kotlin and Jetpack Compose are intentionally not used in this language experiment.

## Toolchain

- Android Studio with support for Android Gradle Plugin 9.4.0.
- JDK 17 for Gradle.
- Gradle 9.6.0.
- Android SDK Platform 37.

The AGP and Gradle versions are pinned in the project build files. Install the Android SDK platform from Android Studio's SDK Manager if it is not already present.

## Open and run

1. Open this `apps/android` directory in Android Studio.
2. Allow Gradle project sync to complete.
3. Create or select an Android emulator running a supported Android version, or connect a USB-debugging-enabled device.
4. Run the `app` configuration.

The initial screen is a native Java/XML shell. Company search is not connected to the backend yet.
