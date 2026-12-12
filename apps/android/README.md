# Linkeout Android App

This is a native Android application written in **Java** with Android framework views defined in XML. Kotlin and Jetpack Compose are intentionally not used in this language experiment.

## Toolchain

- Android Studio with support for Android Gradle Plugin 9.4.0.
- JDK 17 for Gradle.
- Gradle 9.6.0 (pinned by the Gradle Wrapper).
- Android SDK Platform 37.

Install the Android SDK platform from Android Studio's SDK Manager if it is not already present.

## Open and run

1. Open this `apps/android` directory in Android Studio.
2. Allow Gradle project sync to complete.
3. Create or select an Android emulator running a supported Android version, or connect a USB-debugging-enabled device.
4. Run the `app` configuration.

You can also build from the repository root using the checked-in wrapper:

**Windows PowerShell**

```powershell
cd apps/android
.\gradlew.bat assembleDebug
```

**Linux / macOS / WSL 2**

```bash
cd apps/android
./gradlew assembleDebug
```

The initial screen is a native Java/XML shell. Company search is not connected to the backend yet.
