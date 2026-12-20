import 'package:flutter/material.dart';
import '../../core/localization/app_locale_controller.dart';
import '../../core/theme/app_colors.dart';

class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({
    required this.localeController,
    super.key,
  });

  final AppLocaleController localeController;

  @override
  Widget build(BuildContext context) {
    final bool isArabic = localeController.isArabic;
    return OutlinedButton.icon(
      onPressed: localeController.toggleLanguage,
      icon: const Icon(Icons.translate, size: 16),
      label: Text(isArabic ? 'EN' : 'العربية'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        side: const BorderSide(color: AppColors.borderLight),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}