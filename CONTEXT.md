# delivery_portal Context

- **Remote / Baseline:** `https://github.com/asadullahmusavi/deliver_app.git` (`main`, commit `7edcea5`)
- **Stack:** Flutter, Clean Architecture, `ChangeNotifier`, `flutter_map`, `latlong2` (`hide Path`), OSRM, Oman/OMR domain
- **Entry & Shell:** `lib/main.dart`, `lib/app/app.dart`, `lib/shell/app_shell.dart`, `lib/features/shell/presentation/main_shell_screen.dart`
- **Key Map & Shipment Files:**
  - `lib/shared/widgets/oman_route_map.dart`
  - `lib/features/new_shipment/presentation/new_shipment_screen.dart`
  - `lib/features/new_shipment/presentation/new_shipment_controller.dart`
  - `lib/features/shipments/` & `lib/features/branches/` & `lib/features/masar_ai/`
- **Rules:** PowerShell 5.1 UTF-8 without BOM edits; `flutter analyze` must stay at 0 issues; never commit `.env` or API keys.