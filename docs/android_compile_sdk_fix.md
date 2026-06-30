# Android compileSdk 36 fix

Current Flutter/plugin combinations can fail with:

```text
Dependency ':flutter_plugin_android_lifecycle' requires libraries and applications that depend on it to compile against version 36 or later.
:file_picker is currently compiled against android-34.
```

Run this after `flutter create .`:

```bash
chmod +x scripts/fix_android_compile_sdk.sh
./scripts/fix_android_compile_sdk.sh
flutter clean
flutter pub get
flutter run -d emulator-5554
```

The script patches:

- `android/app/build.gradle.kts` or `android/app/build.gradle`
- generated local Android build files, if present
- the local Pub cache Android build files for `file_picker` and `flutter_plugin_android_lifecycle`, if your Flutter setup still builds those plugin subprojects with SDK 34

Install SDK 36 if Android Studio has not installed it yet:

```bash
~/Library/Android/sdk/cmdline-tools/latest/bin/sdkmanager "platforms;android-36" "build-tools;36.0.0"
```
