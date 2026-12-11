# Native Setup: Biometrics, Camera, Gallery & Secure Storage

The `rewards_sdk` relies on hardware-backed secure storage and local biometric/passcode authentication, while the full UI flows require camera QR scanning and photo-library QR image import.

## Required Flutter Dependencies

Add these packages alongside `rewards_sdk` in `pubspec.yaml`:

```yaml
dependencies:
  rewards_sdk: ...
  qr_flutter: ^4.1.0
  mobile_scanner: ^7.4.2
  image_picker: ^1.2.2
```

*(If using GetX for state management and routing, also include `get: ^4.7.2`.)*

---

## Android Configuration

### 1. Permissions & Application Hardening (`android/app/src/main/AndroidManifest.xml`)
Declare camera, biometric, and internet permissions, mark camera hardware optional, and disable Android auto-backup (`INTERNET` is required in the main manifest for release builds; debug builds inherit it from `android/app/src/debug/AndroidManifest.xml`, while `CAMERA`, `USE_BIOMETRIC`, `hardware.camera` (`required="false"`), and `android:allowBackup="false"` must always be in `android/app/src/main/AndroidManifest.xml`):

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.USE_BIOMETRIC" />
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
    <application
        android:allowBackup="false"
        ...>
        ...
    </application>
</manifest>
```

### 2. MainActivity (`android/app/src/main/kotlin/.../MainActivity.kt`)
Ensure `MainActivity` extends `FlutterFragmentActivity` for `BiometricPrompt` support:

```kotlin
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity: FlutterFragmentActivity()
```

### 3. Minimum SDK Version (`android/app/build.gradle` or `build.gradle.kts`)
Ensure `minSdk >= 23` (via `flutter.minSdkVersion` if `>= 23`, or explicitly `minSdk = 23` / `maxOf(flutter.minSdkVersion, 23)`).

### 4. KeyStore Options
The SDK automatically utilizes Android KeyStore with AES-256-GCM hardware backing when available.

---

## iOS Configuration

### 1. Info.plist (`ios/Runner/Info.plist`)
Add Face ID, Camera, and Photo Library usage description strings:

```xml
<key>NSFaceIDUsageDescription</key>
<string>Confirm your reviewed Rewards transfer with device authentication.</string>
<key>NSCameraUsageDescription</key>
<string>Scan a Builder Rewards QR code.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Select a Builder Rewards QR image.</string>
```

### 2. Keychain Access Groups
Keypairs and seed secrets are saved with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`.
