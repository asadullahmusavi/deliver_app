import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class AppFormatters {
  const AppFormatters._();

  static String formatOmr(double amount, {required String localeCode}) {
    final NumberFormat formatter = NumberFormat('#,##0.000', localeCode);
    final String formatted = formatter.format(amount);
    return '$formatted ${AppConstants.currencyCode}';
  }

  static double parseDouble(dynamic value, {double fallback = 0.0}) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? fallback;
    }
    return fallback;
  }

  static int parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? fallback;
    }
    return fallback;
  }
}