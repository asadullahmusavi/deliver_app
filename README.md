# Delivery Portal

Treends / Masar is a bilingual Flutter app for Android and web. The repository does not contain an iOS runner.

## Run and verify

Use a Flutter installation compatible with pubspec.lock (Flutter 3.47+, Dart 3.13+).

```sh
flutter pub get
flutter analyze
flutter test --dart-define=MASAR_DEMO=true
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8080
```

By default the web and Android apps use `https://api.mshwaar.cloud/api/v1/masar`. Open [the local web app](http://127.0.0.1:8080) manually after starting the server. Sign in again the first time you change servers. Sessions are stored separately for each API address. Run `node tool/check-hosted-api.cjs` to check the public capabilities response and browser CORS headers without sending credentials.

For a trusted private Wi-Fi network, run `powershell.exe -NoProfile -File .\tool\run-lan.ps1 -Address 192.168.1.10` from the project. Substitute your PC's LAN address and open the printed URL on the other device. The launcher checks the hosted API before starting. Add `-Demo` to use sample data if the API is offline. Use test accounts on plain HTTP. You must sign in after each page reload. Use the APK or HTTPS for microphone and GPS access.

Use `--dart-define-from-file=tool/masar-local.json` only when testing against your local Laravel server. A custom `API_BASE_URL` must include the complete Masar route prefix. The repository ignores all generated build folders except `build/web/`. Review generated files before committing them.

### Home map and services

The New Shipment header opens the branch directory, switches language and provides inbox and sign-out actions through the Treends logo. The seven service slides use the English and Arabic translations and run on a five-second timer. Server announcements remain in the shipment panel. Sample amounts appear only in demo mode.

For web builds enable Maps JavaScript API for the Masar project and configure a browser key restricted to that API and your own web origins. Set GOOGLE_MAPS_WEB_KEY in the launch environment for tool/run-local.cmd or tool/run-lan.ps1. For release builds pass `--dart-define=GOOGLE_MAPS_WEB_KEY=...` to flutter build web. Browser keys are visible to clients. Keep server credentials out of the build.

For Android, enable Maps SDK for Android. Use a separate key restricted to that API, the actual application ID (default `com.example.delivery_portal`) and the signing certificate SHA-1. On Windows, use `keytool -list -v -alias androiddebugkey -keystore "$HOME\.android\debug.keystore" -storepass android` in PowerShell to identify the default debug certificate. Configure release and preview IDs and certificates separately.

Set the environment variable `GOOGLE_MAPS_ANDROID_KEY` before starting Flutter, or add `GOOGLE_MAPS_ANDROID_KEY=your-key` to your user-level `~/.gradle/gradle.properties` outside the repository. Rebuild the APK after changing the key. Never commit a key. Android keys are packaged in the app, so the restrictions matter.

The planner, pickup picker and branches map use the same muted Google style. Without a configured key or if initialization fails, they use light OpenStreetMap tiles. A rejected key can still produce a blank native map after initialization. Check the package, certificate, billing and API restrictions if that happens. Flutter keeps ownership of route selection, draggable pins and the pending shipment draft.

### Address selection

Search by name inside the pickup or destination page. The English and Arabic directory shows the wilayat and governorate of each result. Use **Location link** to inspect a pin and tap **Confirm** before changing the order. A name-only match is an approximate area. Use **From map** to choose the precise point.

Full coordinate links work locally. Signed-in sessions expand `maps.app.goo.gl` and `goo.gl/maps` short links through `POST /api/v1/masar/map-link` on the Laravel backend. Deploy the matching backend route before using short links. Only the short URL without its sharing parameters goes to the server. The server reads one Google redirect and never follows an arbitrary URL. Unrecognized names require coordinates or a manual pin.

### Verify the hosted checkout

A Windows Git pull only updates the PC. The hosted app sends bookings to the remote Laravel installation. After deploying backend `main`, run `node tool/check-hosted-api.cjs --require-checkout` or check that [capabilities](https://api.mshwaar.cloud/api/v1/masar/capabilities) includes `"cash_booking":"pending_review"`. This read-only check never creates an order. An older server can still return `booking_disabled` even if the current Flutter application has the latest code.

### Run Chrome and the Android emulator with local Laravel

Start MySQL for `delivery_system` and free ports 8000 and 8080. From the Flutter checkout in Windows PowerShell, run

```powershell
& { git switch main; if ($LASTEXITCODE) { return }; git pull --ff-only origin main; if (!$LASTEXITCODE) { powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tool\run-local-both.ps1 } }
```

The launcher checks for a running emulator before starting an Android virtual device. It updates Laravel from `Mosavi87/Delivery_system_backend_fork` on `main`, waits for Android to boot and forwards port 8000 with ADB. Set `MASAR_BACKEND_DIR` if the checkout is outside `D:\Delivery_system_backend_fork`. Set `ANDROID_HOME` if your SDK is outside the usual locations.

Both Flutter clients use `tool/masar-local.json` and the same API at `http://127.0.0.1:8000/api/v1/masar`. Chrome opens at `http://127.0.0.1:8080`. Missing rates produce a warning and prevent quoting until rates exist. The launcher leaves `.env` and the schema unchanged. Press `q` in each Flutter window and Ctrl+C in the Laravel window to stop.

### Test the local delivery_system rates on Windows

Start local MySQL, stop previous servers on ports 8000 and 8080, and use a local test account. Run this command from the Flutter project in PowerShell.

```powershell
.\tool\run-local.cmd
```

This starts Laravel and Flutter for this run only. Open http://127.0.0.1:8080 after Flutter is ready. To test from a phone on trusted Wi-Fi, pass the PC's private IPv4 address, for example `.\tool\run-local.cmd 192.168.3.163`, then open http://192.168.3.163:8080. Both development servers will be reachable over HTTP on that network. Stop both with Ctrl+C when finished. The default backend folder is `D:\Delivery_system_backend_fork`. Set the MASAR_BACKEND_DIR environment variable to use another checkout.

The launcher checks Laravel’s effective database configuration and counts eligible rates with the backend’s quote query in a read-only transaction. It never edits .env, runs migrations or inserts sample data. Home delivery needs an active price with a null branch ID. Branch pickup needs a matching active branch. Multiple prices for the same carrier, branch and service are excluded. The launcher uses file caching for the local test process and checks the local server’s checkout response before starting Flutter. Checkout accepts valid quotes without a booking flag and confirms submission only after receiving a booking receipt. It leaves the project configuration and the hosted server unchanged. No local prices are sent to the hosted API.

With `--dart-define=MASAR_DEMO=true` the app opens a prefilled demo login (test / test123). Demo access lasts only for the current session. It never creates an API token or contacts the login server. Try MSR-2612-4710. Shipments, branches and quotes use samples. Masar AI can connect to a Cloudflare Worker. New Shipment opens an interactive map. Choose pickup first, then destination. Use search, paste coordinates or tap the map for either stop. Compare carriers, add orders and use sample recipient data to review. Finish preview closes the review without asking for sender details or a verification code. Recipient payment on delivery and donations are previews only. No account, tracking record, charge or shipment is created. The planner loads OpenStreetMap tiles. Route previews use local estimates by default. An explicitly enabled OSRM request uses coordinates rounded to three decimals. Use sample locations for testing.

### Check parcel tracking in Chrome

Run `flutter run --debug -d chrome --dart-define=MASAR_DEMO=true` for a demo. Sign in with the prefilled account, open **All shipments** and search for **MSR-2612-4688**. Completed steps have solid blue dots. The blue ring marks the current stage. Gray dots show possible next steps. On a live shipment, use the clock to show or hide recorded timestamps.

For a Chrome check without packaging, add `[chrome only]` to a push commit message. The Flutter workflow launches the debug app in headless Chrome and tests tracking in English and Arabic. The existing verification suite still runs. This option skips the regular packaging steps for that push only. Add `[masar apk]` on main to separately upload a universal debug APK using the preview package ID. Add `[check hosted api]` for a read-only API and browser access check.

## Voice and text in Masar AI

Pick English or العربية above the composer independently of the interface language.

**Voice chat** requires a configured Masar Worker. Tap **Talk to Masar AI** or the waveform in an open conversation. Wait for **Listening**. The input bars show microphone levels. The cloud responds to your voice and pulses during playback. Tap it to finish speaking or to interrupt a reply. Masar takes turns with you and listens again after playback.

- **Auto-send** sends a turn after a pause. If the recognizer ends earlier, that also finishes the turn.
- **Review first** holds the transcript until you choose Send. Tap Edit transcript to correct it, the microphone to append a phrase, or the trash icon to clear it. The earlier take stays available in voice drafts.
- During a listening turn, say “Repeat that” or “أعد الرد” to hear the last answer again. Say “Stop listening” or “توقف عن الاستماع” to pause. These standalone commands stay out of the Worker request.
- Replay reads the last reply without another model request, then pauses. Changing the spoken language also pauses. Tap the mic to resume with your existing words.
- **CC** toggles captions. You can still review unsent text and read a reply if the speech voice is missing. Switching apps pauses voice mode. The red button returns to text chat.

Voice requests include `mode: voice`. The Worker selects a separate spoken prompt with English and Arabic correction examples. This is inference-time guidance for the existing models. Deploy the Worker after updating the prompts. Older clients continue to get formatted text drafts. Verify the deployed voice language choice with `node tool/check-cloud.mjs "$worker" --brand --voice`. This check uses scripted identity replies. Run it without `--brand` to sample model replies.

**Dictation** lets you edit before sending. Tap the mic to start, tap Stop to finish, then review and tap Send. Hold the same button to dictate or append to a draft, even when it shows Send. Slide toward the waveform and release to discard just that take. The speaker button toggles Masar’s cues. System speech sounds are controlled separately.

The recognizer provides interim words and may revise them. The app resumes after short phrase breaks, but a pause or a device limit may still end dictation. Each recording is capped at two minutes. Review names, phone numbers and amounts. Voice drafts and longer alternative readings are kept in memory in the current chat. Use the history button to recover one. Clearing the chat or closing the app removes this history. Masar does not save audio.

Use Chrome on localhost or HTTPS, or an Android device with a speech recognition service. Browser and Android speech services may process audio online. For spoken replies, enable a matching text-to-speech voice on the device. Masar sends only text to the Worker, automatically in voice chat or when you tap Send in dictation. Use sample details. If speech recognition or the selected language is unavailable, you can still type.

## Masar AI with Google Gemma 4 on Cloudflare Workers AI

Use a Cloudflare Workers Free account for quota-limited inference and Node.js 24 LTS. In Windows PowerShell, run these commands from the repository root. Allow Wrangler to open the browser and sign in to the intended Cloudflare account. Create a workers.dev subdomain if prompted.

```powershell
npx.cmd --yes wrangler@4 login
npx.cmd --yes wrangler@4 deploy --keep-vars
```

Copy the HTTPS workers.dev URL printed by the deployment. The Worker uses the AI binding. Never put an account token or provider key into Flutter. To test the service and start the Android emulator app, run the following with the emulator already open.

```powershell
$worker = Read-Host "Paste the HTTPS Worker URL"
node .\tool\check-cloud.mjs $worker
flutter run -d emulator-5554 "--dart-define=MASAR_AI_URL=$worker"
```

For Chrome use `flutter run -d chrome "--dart-define=MASAR_AI_URL=$worker"`. For an Android build include the same define in the Flutter build command. The Worker stays deployed after you close the PC. The Worker accepts https://masar.mshwaar.cloud and an optional extra WEB_ORIGIN. Run `node tool/check-cloud.mjs $worker --production` and repeat with `--voice` to check preflight and both languages after deploying. Test simulated browser speech events with `flutter test --platform chrome test/browser_voice_check.dart`. Local Flutter web ports are accepted by default.

The public /chat route is a sample-data demo. It limits requests per client and per site per Cloudflare location. Anyone who can reach it can consume your free quota. CORS is not authentication. Require user authentication before onboarding customers. Stay on Workers Free to avoid paid overages. Delete the Worker when no longer wanted with `npx.cmd --yes wrangler@4 delete`.

Sending a message shares that text and up to three previous exchanges with Cloudflare Workers AI. Avoid personal details. New chat asks before clearing the conversation, voice drafts and unsent text. Dismissing the confirmation preserves all three. Only sample quotes are used. The model cannot submit orders or payments.

Edit `lib/features/masar_ai/domain/shipping_prompt.dart` for the Arabic and English examples. After changing examples or sample rates, run `dart run tool/export_prompt.dart`, commit worker/shipping.json and redeploy. Run `node --test worker/index.test.mjs` to check the Worker without using a model. The live check above uses two requests. When Gemma returns an incomplete answer or exhausts its share of the response time, the Worker tries Mistral Small once on the same Cloudflare account. Both inferences count toward usage. Masar AI defaults to the public masar-shipping-ai.devpro0313.workers.dev Worker. Select an example to send it immediately. To keep the legacy authenticated draft endpoint, explicitly pass an empty MASAR_AI_URL in a live build.

## Live accounts and sample features

Run Laravel on `127.0.0.1:8000` and leave it running. From the Flutter project root, start Chrome with the local API preset. It points to `http://127.0.0.1:8000/api/v1/masar` and enables the registration form. Registration still requires server opt-in.

~~~powershell
flutter run -d chrome --web-hostname=127.0.0.1 --dart-define-from-file=tool/masar-local.json
~~~

Chrome opens on a separate port. If you use `-d web-server --web-port=8080`, port 8080 serves the Flutter interface. Keep the API on port 8000. When changing a Dart define, quit with `q` and run the command again. In Chrome DevTools, the login request should go to `http://127.0.0.1:8000/api/v1/masar/login`.

Use the username or email and password of an active account. The backend setup guide in [docs/masar.md](https://github.com/Mosavi87/Delivery_system_backend_fork/blob/main/docs/masar.md) includes optional local sample records. The app also supports a completely offline sample login when no API URL is provided.

### Connected sections

| Where to look | Laravel routes relative to the Masar prefix |
| --- | --- |
| Sign in, session revocation and account details | POST /login, POST /logout, GET /me |
| Optional signup and verified phone sign-in | POST /register, /otp/request, /otp/verify |
| Notification bell, read status, linked shipment | GET /notifications, POST /notifications/{id}/read, GET /shipments/track |
| Branches and the courier list | GET /branches, /carriers |
| Booking requests | GET /booking-requests?page=1 |
| All shipments and tracking | GET /shipments, /shipments/track |
| Live rates and final price | POST /shipments/quotes, /checkout/quotes |
| Pending cash requests and collection references | POST /shipments, POST /payments, GET /payments/{id} |
| Announcements and rewards | GET /announcements?locale=en or ar, GET /rewards, POST /referrals |
| Merchant signup and ratings | GET /locations, POST /merchant-applications, /ratings |
| AI drafts or optional server chat | POST /ai/compose-orders or /chat |

The bell shows the unread count on sign-in and resume. Open it to refresh your inbox and view the account. Selecting a linked message records the read state and looks up the shipment in the same account. The client uses in-app notifications. Background push needs a separate provider and device-token integration.

Authentication is scoped to the current session. A 401 closes the signed-in screens. Logout requests token revocation and clears local storage even if the server cannot be reached. An offline sign-out leaves the server token active until it expires or is revoked.

### Language, feedback and signup

English and Arabic preferences are saved on the device and restored on startup. On the web, use the same browser profile and origin, including the port. Location on the web requires HTTPS or localhost. Denying permission leaves the map and manual location search available.

Tap **Rate now** in New shipment or the rating card near the top of All shipments. Both tabs use the latest confirmed score. Signed-in users recover it from the account on restart. **Rate again** sends a new response. Tracking, rewards, merchant signup, the guide, announcements and donations appear below the New shipment form by default. All shipments also contains tracking and rewards.

Choose **Sign up as merchant** in New shipment or All shipments to request cash on delivery for a signed-in account. This submits the store or contact name, Oman mobile number, governorate, sales channel, monthly order range and callback time. Wait for a confirmed application status. The demo form only previews the flow.

On the login screen, **Sign up** opens merchant registration. Enter the contact and store details, then set the email and password for future sign-ins. **Create account and apply** submits both in one request. The merchant application stays pending until approved. Choose **Personal account** to register without requesting cash on delivery. Both flows use the +968 mobile number for contact. It does not enable SMS login. The local preset includes the registration route. To opt in for a local PowerShell session, run these commands from the Laravel project root with the database service running. Stop any previous instance listening on port 8000 before starting the server.

```powershell
$env:MASAR_REGISTRATION = "true"
php artisan config:clear
php artisan serve --no-reload --host=127.0.0.1 --port=8000
```

The `--no-reload` option passes the PowerShell setting to the PHP server even when a local `.env` file exists. Restart the server after changing the setting. No schema change is needed.

### Review a shipment

1. Choose the pickup first and the destination second using the map, search, a link or the footer. Live rates appear automatically once both points are set. Search Oman locations in Arabic or English. The location button requests a foreground position and shows it without moving either shipment pin. Use the separate route button to fit the route. The help icon scrolls to the guide and restores it if dismissed.
2. Choose home delivery or a branch and set the parcel count for this recipient. Tap anywhere on a courier card to select it. Sorting by price or time keeps your choice. Changing the route, delivery method or count clears the affected selection and requests new rates. Each recipient keeps their parcel count when a pin moves. A failed refresh keeps the previous rates and selection visible. If a refreshed service changes price or becomes unavailable, choose a rate again. Add an order for each extra recipient. **Undo removal** restores a removed order and its details.
3. Check the estimated total and points in the footer. Each rate includes pickup, so a shared booking counts the pickup fee once. Once every order has a rate, **Review & confirm** opens a separate checkout screen for recipient details and checks the final price with the server. Use **Edit delivery details** on the same screen to add building or unit details, change eligible COD amounts or opt into a donation. Use **Change location** to move a pin on the map. Recheck the price after editing. The countdown shows how long the quote remains valid. **Refresh price** requests a new quote without submitting an order. The goods amount is per parcel and stays separate from shipping.
4. Enter each recipient’s name, phone and contents and tap Complete order to submit a cash request. The app asks for a pickup contact if the account lacks a usable phone. Add precise directions or a confirmed pickup pin. The receipt is the ID in `masar_booking_requests`. Staff approval creates one `sender_shipments` pickup and a `shipments` row per parcel. Open All shipments → Booking requests to recover past request IDs, refresh status and create a missing cash reference after leaving checkout. A cash collection reference can be requested separately and its status refreshed. A pending request does not dispatch a driver, issue a tracking number or confirm payment. If the response times out, check **Booking requests**. After going back, use **Resume checkout** and **Retry** to resend the same details with the original request ID. Draft contact details stay in memory. The account-scoped request reference survives a restart for reconciliation. Resolve an uncertain submission before starting a new one.

**Demo data** marks the sample carrier panel, example map pins, preview checkout, and charity total. The guide has its own temporary route. Explore sample shipments and View demo open separate lists that never affect account totals or live rate choices. The sample checkout cannot submit an application, booking or payment. Server errors stay visible with retry controls.

### Optional configuration

- The hosted API uses `/register` when registration is enabled on the server. For custom APIs set `--dart-define=REGISTRATION_PATH=/register`.
- Phone sign-in follows the hosted SMS capability. For custom APIs use `--dart-define=MASAR_PHONE_LOGIN=true` only with an SMS provider configured in Laravel and verified phone bindings. Live phone sign-in requires a six-digit code.
- Add `--dart-define=MASAR_AI_URL=https://YOUR-WORKER.workers.dev` for direct voice and text chat, or set the Worker URL in Laravel and use `--dart-define=MASAR_API_CHAT=true` for the authenticated chat proxy. The direct Worker takes precedence. With neither option the live app uses the default Masar Worker.
- Reward balances, referral bonuses and invite links come from the server. An unset policy can legitimately display zero points or a code without a share URL.

## Android release

Debug runs keep the existing package. A release requires an explicit Gradle property `masarReleaseApplicationId` and a matching certificate. For an existing app, verify the package and signing identity with the distribution owner before setting either one. Changing these can prevent in-place updates. For a new app, register a unique production package. Use your private Gradle user properties file or the CI environment. Keep `masarPreview` off for release.

Store `storeFile` (absolute path), `storePassword`, `keyAlias`, `keyPassword` and `expectedSigningSha256` in the untracked `android/key.properties`. The fingerprint must be the approved SHA-256 certificate for the key used locally, including an upload key if Play App Signing manages production signing. Use the release owner's prior record to confirm the fingerprint. Do not commit private keys or passwords. The release task checks the package was supplied and the configured signer matches the approved fingerprint. It cannot inspect a previously distributed app. Verify an in-place update with the actual distribution channel on a test phone, retaining existing app data.

## Typography

The full [Vazirmatn variable font](https://github.com/rastikerdar/vazirmatn/tree/6e553e33489a8f9dfaccc76860a2e3f3c1e66de7/fonts/variable) is bundled for English and Arabic, including the Masar AI theme. The SIL Open Font License is included in assets/fonts/OFL.txt. Map tiles contain their own rendered labels.

## Testing a connected account

Demo uses sample records. The local preset requires Laravel on port 8000 and Android port forwarding. Check GET `/capabilities` before testing signup, check booking availability on the test server and use a persistent cache shared by requests. The Chrome automation exercises a mock API. To test real handover and cash confirmation, follow the staging procedure in the backend guide with disposable accounts.

For authenticated proxy chat, configure the same private `MASAR_AI_PROXY_TOKEN` of at least 32 characters in the Worker and Laravel. Never pass it to Flutter. Deploy the Worker changes with the proxy before relying on per-account quotas.

## Local accounts

Run the API on port 8000. For a connected Android phone use `adb -s DEVICE_ID reverse tcp:8000 tcp:8000` before running Flutter with `--dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1/masar`. The Android debug manifest permits loopback HTTP. For Chrome use the same API URL and configure CORS on the backend. Keep production traffic on HTTPS. Enter credentials on the sign-in screen.

To enable registration, configure `MASAR_REGISTRATION=true` on the Masar backend and add `--dart-define=REGISTRATION_PATH=/register` to the Flutter command. This posts name, phone, locale, email, password and password_confirmation to the configured API. For merchant signup it also sends merchant with governorate_id, channel, monthly and callback. Update the Laravel API first so it saves the phone and returns merchant_status set to pending for a submitted application. Return a token to sign in immediately or a JSON success flag set to true or a user object for a separate sign-in. Use non-2xx status codes on failure.

### Shipment operations

Sign in with a customer account and submit a request from Live rates. Under All shipments → Booking requests, a pending booking can be cancelled or reopened. Before cancelling, check the booking reference, parcel count, recipient names and destinations. An older API may only provide the reference. Once approved it lists tracking numbers for each parcel. Tap a number to open tracking history. Active details refresh every 45 seconds while visible in the foreground. The inbox checks for new notifications every minute while the app is active. Background push requires a separate integration.

Staff access is opt-in on the server. See [backend configuration](https://github.com/Mosavi87/Delivery_system_backend_fork/blob/main/docs/masar.md#staff-access) and run `php artisan masar:staff` to verify eligibility. Under Notifications, authorized staff can review another account’s requests, confirm pickup city and destination areas, approve or reject, and assign a driver. Approval creates one tracking number per parcel. Assignment closes customer cancellation. A cash collection reference is not a payment receipt. When driver access is enabled, the assigned driver uses Notifications → My deliveries to record collection, transit and either a home handover or branch arrival. A separate staff member uses Confirm deliveries to confirm actual delivery and verify any COD settlement. The customer sees these milestones in shipment tracking and in-app alerts.

Run `php artisan masar:staff` in Laravel to see the eligible User IDs. Cash bookings go to staff review without an environment switch. It requires configured MASAR_REVIEWER_IDS, MASAR_DISPATCHER_IDS, MASAR_DRIVER_IDS and MASAR_CONFIRMATION_IDS with the corresponding permissions for the full flow. Restart the server and sign back in after a configuration change. For test instructions see [both delivery methods](https://github.com/Mosavi87/Delivery_system_backend_fork/blob/main/docs/masar.md#test-both-delivery-methods).

If you need an additional unprivileged customer on your local installation, enable MASAR_REGISTRATION=true in Laravel and use --dart-define=REGISTRATION_PATH=/register when starting Flutter. Keep test records and drivers on a separate development database.


## Android shipment alerts

Background alerts are optional. The inbox and its refresh work independently. The Android app requests notification permission only after a signed-in customer chooses **Android notifications** in the account screen. Web, iOS, demo and unconfigured installations continue to use the inbox.

1. Register the exact Android package, including any preview suffix, with the project's Firebase installation. Outside the checkout, create a local Java properties file with `package_name`, `google_app_id` (mobile SDK app ID), `google_api_key` (restricted Android API key), `gcm_defaultSenderId` (project number) and `project_id`. Set the Gradle user property `masarFirebaseProperties` to its absolute path. On Windows use forward slashes. Only Android client configuration belongs in this file.
2. On Laravel enable the Firebase Cloud Messaging HTTP v1 API for the same project, provision an authorized service account and place its JSON outside the web root and repository with read access restricted to the app and workers. Set `MASAR_FIREBASE_CREDENTIALS` to that absolute path and `MASAR_PUSH=true`. Remove any old `public/firebase-auth.json` and rotate any credentials previously accessible through the website. Legacy delivery also uses the private path. Reload configuration and restart queue workers. Use the existing asynchronous queue for production. A sync queue sends after the HTTP response.
3. Test with two Android sessions. Enable one, accept permission, and confirm a committed shipment change produces a single generic alert while the app is closed. A tap opens Masar. Inspect details in the authenticated inbox. Confirm the other phone receives no alert. Check permission denial, switching the preference off, token rotation, expiry and logout. Do not print or share device tokens.

The server binds the current Android token and language to a single Masar login. Rotation syncs through the live Flutter session and again on resume. When the process is stopped, registration waits for the next launch. The server checks session ownership and expiry before delivery and removes explicitly retired tokens. Offline logout disables local display and requests deletion of the Firebase token. An unreachable server can retain the old binding until session expiry. Data-only messages carry an event type and locale. The device generates the alert text locally. Platform restrictions, force-stop, connectivity or queue failures can defer or prevent delivery. Open the inbox to see every recorded event.
