import 'package:flutter/material.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../core/theme/app_theme.dart';
import '../features/branches/data/branches_repository_impl.dart';
import '../features/branches/presentation/branches_controller.dart';
import '../features/masar_ai/data/ai_composer_repository.dart';
import '../features/masar_ai/presentation/masar_ai_controller.dart';
import '../features/new_shipment/presentation/new_shipment_controller.dart';
import '../features/shipments/data/shipments_api.dart';
import '../features/shipments/data/shipments_repository_impl.dart';
import '../features/shipments/presentation/shipments_controller.dart';
import '../shell/app_shell.dart';

class DeliveryPortalApp extends StatefulWidget {
  const DeliveryPortalApp({required this.localeController, super.key});

  final AppLocaleController localeController;

  @override
  State<DeliveryPortalApp> createState() => _DeliveryPortalAppState();
}

class _DeliveryPortalAppState extends State<DeliveryPortalApp> {
  late final TokenStorage _tokenStorage = TokenStorage();
  late final ApiClient _apiClient = ApiClient(tokenStorage: _tokenStorage);
  late final ShipmentsController _shipmentsController = ShipmentsController(
    ShipmentsRepositoryImpl(ShipmentsApi(_apiClient)),
  );
  late final NewShipmentController _newShipmentController =
      NewShipmentController(_apiClient);
  late final MasarAiController _masarAiController =
      MasarAiController(AiComposerRepository(_apiClient));
  late final BranchesController _branchesController =
      BranchesController(BranchesRepositoryImpl(_apiClient));

  @override
  Widget build(BuildContext context) {
    final AppLocaleController loc = widget.localeController;
    return AnimatedBuilder(
      animation: loc,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: loc.tr('app_name'),
          locale: loc.locale,
          theme: AppTheme.light(),
          darkTheme: AppTheme.darkAi(),
          builder: (BuildContext context, Widget? child) {
            return Directionality(
              textDirection: loc.textDirection,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AppShell(
            localeController: loc,
            shipmentsController: _shipmentsController,
            newShipmentController: _newShipmentController,
            masarAiController: _masarAiController,
            branchesController: _branchesController,
          ),
        );
      },
    );
  }
}