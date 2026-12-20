import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../domain/shipment_entity.dart';

class ShipmentDetailSheet extends StatelessWidget {
  const ShipmentDetailSheet({
    required this.shipment,
    required this.localeController,
    super.key,
  });

  final ShipmentEntity shipment;
  final AppLocaleController localeController;

  @override
  Widget build(BuildContext context) {
    final String localeCode = localeController.locale.languageCode;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    shipment.trackingNumber,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                Text(
                  AppFormatters.formatOmr(shipment.priceOmr, localeCode: localeCode),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.royalBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(': '),
            const Text(': '),
            const Text(': '),
            const Text(': '),
            const Text(': '),
            const Text(': '),
            const SizedBox(height: 16),
            ...List.generate(AppConstants.shipmentSteps.length, (int index) {
              final bool done = index <= shipment.stepIndex;
              final String key = AppConstants.shipmentSteps[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: <Widget>[
                    Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 18,
                      color: done ? AppColors.success : AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(localeController.tr(key))),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}