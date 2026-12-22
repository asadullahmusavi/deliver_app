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

With no API_BASE_URL the app opens a labeled preview. Try MSR-2612-4710. Shipments, branches and quotes use samples. Masar AI can connect to a Cloudflare Worker. New Shipment opens an interactive map. Choose a destination by name, paste coordinates or tap the map. Compare carriers, add orders and use sample recipient data to review. The simulated phone step accepts four digits, sends no SMS and never authenticates a live session. Payment and donation choices are previews only. No account, tracking record, charge or shipment is created. Opening the route planner loads OpenStreetMap tiles and sends coordinates to the public OSRM router. Use sample locations for testing.

## Voice and text in Masar AI

Pick English or العربية above the composer independently of the interface language.

**Voice chat** is available with a configured Masar Worker. Tap **Talk to Masar AI** on the welcome screen or the sound wave in an existing chat. Masar greets you in the selected language. Speak when the cloud shows “Listening”. A pause sends the recognized text automatically. Tap the cloud to finish a turn early or interrupt a spoken reply. The microphone stays off during playback and reopens when the reply ends. Use **CC** to toggle captions, **Pause** to stop listening and the red button to return to the same chat. Switching away from the app pauses the session. A missing playback voice leaves captions available.

**Dictation** lets you edit before sending. Tap the mic to start, tap Stop to finish, then review and tap Send. Hold the same button to dictate or append to a draft, even when it shows Send. Slide toward the waveform and release to discard just that take. The speaker button toggles Masar’s cues. System speech sounds are controlled separately.

The recognizer provides interim words and may revise them. The app resumes after short phrase breaks, but a pause or a device limit may still end dictation. Each recording is capped at two minutes. Review names, phone numbers and amounts. Voice drafts and longer alternative readings are kept in memory in the current chat. Use the history button to recover one. Clearing the chat or closing the app removes this history. Masar does not save audio.

Use Chrome on localhost or HTTPS, or an Android device with a speech recognition service. Browser and Android speech services may process audio online. For spoken replies, enable a matching text-to-speech voice on the device. Masar sends only text to the Worker, automatically in voice chat or when you tap Send in dictation. Use sample details. If speech recognition or the selected language is unavailable, you can still type.

## Masar AI with Google Gemma 4 on Cloudflare Workers AI

Use a Cloudflare Workers Free account for quota-limited inference and Node.js 24 LTS. In Windows PowerShell, run these commands from the repository root. Allow Wrangler to open the browser and sign in to the intended Cloudflare account. Create a workers.dev subdomain if prompted.

```powershell
npx.cmd --yes wrangler@4 login
npx.cmd --yes wrangler@4 deploy
```

Copy the HTTPS workers.dev URL printed by the deployment. The Worker uses the AI binding. Never put an account token or provider key into Flutter. To test the service and start the Android emulator app, run the following with the emulator already open.

```powershell
$worker = Read-Host "Paste the HTTPS Worker URL"
node .\tool\check-cloud.mjs $worker
flutter run -d emulator-5554 "--dart-define=MASAR_AI_URL=$worker"
```

For Chrome use `flutter run -d chrome "--dart-define=MASAR_AI_URL=$worker"`. For an Android build include the same define in the Flutter build command. The Worker stays deployed after you close the PC. Set WEB_ORIGIN on the Worker for a deployed website's exact HTTPS origin. Local Flutter web ports are accepted by default.

The public /chat route is a sample-data demo. It limits requests per client and per site per Cloudflare location. Anyone who can reach it can consume your free quota. CORS is not authentication. Require user authentication before onboarding customers. Stay on Workers Free to avoid paid overages. Delete the Worker when no longer wanted with `npx.cmd --yes wrangler@4 delete`.

Sending a message shares that text and up to three previous exchanges with Cloudflare Workers AI. Avoid personal details. New chat clears the app's in-memory history. Only sample quotes are used. The model cannot submit orders or payments.

Edit `lib/features/masar_ai/domain/shipping_prompt.dart` for the Arabic and English examples. After changing examples or sample rates, run `dart run tool/export_prompt.dart`, commit worker/shipping.json and redeploy. Run `node --test worker/index.test.mjs` to check the Worker without using a model. The live check above uses two requests. When Gemma returns an incomplete answer or takes longer than 18 seconds, the Worker tries Mistral Small once on the same Cloudflare account. Both inferences count toward usage. Without MASAR_AI_URL the demo shows a setup message and a configured live portal keeps its original authenticated draft endpoint.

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
