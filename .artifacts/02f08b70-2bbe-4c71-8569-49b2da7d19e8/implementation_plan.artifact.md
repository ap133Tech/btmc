# Enable Core Library Desugaring

Enable core library desugaring in the Android module to support Java 8+ features required by `flutter_local_notifications`.

## User Review Required

> [!IMPORTANT]
> I am adding `com.android.tools:desugar_jdk_libs:2.1.2`. If your project requires a specific version of the desugaring library, please let me know.

## Proposed Changes

### Android App Module

#### [MODIFY] [android/app/build.gradle.kts](file:///Users/akshaypathania/StudioProjects/cpma/android/app/build.gradle.kts)

- Enable `isCoreLibraryDesugaringEnabled` in `compileOptions`.
- Add `dependencies` block with `coreLibraryDesugaring` for `com.android.tools:desugar_jdk_libs:2.1.2`.

## Verification Plan

### Automated Tests
- Run `./gradlew :app:assembleDebug` to verify the build completes successfully.

### Manual Verification
- Verify that the app builds and runs without the desugaring error.
