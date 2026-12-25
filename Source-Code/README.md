# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Authentication

The app opens on the sign-in screen. Choose **Create account** for a new account.
The Java API is in `../backend` and uses H2 for local development. Java 17 or
newer is required to run it. The access token is held in memory for the active
app session and is not persisted between launches.

Start the API in a separate PowerShell window:

```powershell
cd backend
# Ensure JAVA_HOME points to an installed JDK 17 or newer.
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$env:AUTH_TOKEN_SECRET = [Convert]::ToBase64String($bytes)
.\mvnw.cmd spring-boot:run
```

For Flutter web, the app uses `http://localhost:8081` by default. The Android
emulator uses `http://10.0.2.2:8081`. For a different API address, run Flutter
with `--dart-define=AUTH_API_BASE_URL=http://your-server:8081`. The default
cleartext Android network rule only permits the emulator host; use HTTPS for
other devices and production deployments.

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

