# Delivery Portal

Treends / Masar is a bilingual Flutter app for Android and web. The repository does not contain an iOS runner.

## Run and verify

Use a Flutter installation compatible with pubspec.lock (Flutter 3.47+, Dart 3.13+).

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

With no API_BASE_URL the app opens a labeled preview. Try MSR-2612-4710. Shipments, branches and quotes use samples. Masar AI can use local inference in debug builds. New Shipment opens an interactive map. Choose a destination by name, paste coordinates or tap the map. Compare carriers, add orders and use sample recipient data to review. The simulated phone step accepts four digits, sends no SMS and never authenticates a live session. Payment and donation choices are previews only. No account, tracking record, charge or shipment is created. Opening the route planner loads OpenStreetMap tiles and sends coordinates to the public OSRM router. Use sample locations for testing.

## Local Masar AI on Windows

Install [Ollama for Windows](https://ollama.com/download/windows). Connect a trusted USB debugging device or start the emulator. Run these in Windows PowerShell from the project folder, replacing DEVICE_ID with the ID printed by Flutter.

```powershell
flutter devices
powershell.exe -NoProfile -File .\tool\run-masar.ps1 -Device DEVICE_ID
```

Use `-Device chrome` for the PC browser. The launcher downloads qwen3:4b-instruct-2507-q4_K_M once (about 2.5 GB), starts Ollama if necessary, and runs Flutter in debug mode. Keep the PC running. For Android the launcher forwards device port 11434 to the PC over ADB. Other apps on that device could reach the local API while forwarding is active. Only use trusted devices. Press q to quit and remove the forwarding created by the script. After an interrupted session run `adb -s DEVICE_ID reverse --remove tcp:11434` if needed. Keep the server on loopback.

Messages go to the local model when you press Send. Use sample data. No external API key or paid model subscription is needed. The chat retains up to 20 exchanges in memory and sends the most recent three with each question. New chat clears the app's conversation. Responses are informational drafts. Review all values manually. There is no connection to booking or payments.

Edit `lib/features/masar_ai/domain/shipping_prompt.dart` to adjust bilingual examples and instructions. Carrier examples come from the demo planner. This is prompt customization, with no model weight changes. Run `dart run tool/check_masar.dart` with the model running to check English and Arabic replies.

Local chat is enabled only in debug builds without API_BASE_URL. To use the original text preview pass `--dart-define=MASAR_LOCAL_AI=false`. Release builds without a backend use the preview. A configured live backend retains its existing authenticated draft endpoint.

## Live API assumptions

Pass --dart-define=API_BASE_URL=https://your-host.example/v1 at build or run time with your actual HTTPS service. This enables the sign-in screen and disables sample records. The following paths come from the mobile client and need verification against the deployed service.

| Method | Path | Expected response |
| --- | --- | --- |
| POST | /auth/login | token or access_token string for identifier and password |
| GET | /shipments | shipments array with tracking_number, status, direction, from_city, to_city, price_omr and detail fields |
| GET | /shipments/track | shipment or data object for tracking_number, null or 404 for no match |
| GET | /branches | branches array of names or objects with name and city |
| POST | /ai/compose-orders | drafts array of strings or recipient, city and contents objects for prompt |
| POST | /shipments/quotes | quotes array with carrier, price_omr and eta_hours for from, to, branch, branch_pickup, orders and sort |

Lists also accept items or data wrappers. Quotes send decimal coordinate pairs as strings. A selected branch is a label, not a verified geocoded destination. Picking it does not reposition the map. The live client previews quotes only. There is no verified booking, payment, cancellation, reward or account registration contract. Session restoration checks local token presence. A 401 from an authenticated request closes the current session and returns to sign-in.

## Android release

Replace the example application ID before distribution. Provide an untracked android/key.properties with storeFile (absolute path), storePassword, keyAlias and keyPassword. Without it release outputs are unsigned. Never commit keys or passwords. Test a signed release on a physical device before distribution.

## Typography

The full [Vazirmatn variable font](https://github.com/rastikerdar/vazirmatn/tree/6e553e33489a8f9dfaccc76860a2e3f3c1e66de7/fonts/variable) is bundled for English and Arabic, including the Masar AI theme. The SIL Open Font License is included in assets/fonts/OFL.txt. Map tiles contain their own rendered labels.
