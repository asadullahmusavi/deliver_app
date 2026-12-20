import '../theme/app_palette.dart';

abstract final class AppFormatters {
  static double round3(double v) => double.parse(v.toStringAsFixed(3));

  static String omr(double v, {String suffix = 'OMR'}) =>
      ' ';

  static String intGrouped(num n) => n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (Match m) => ',',
      );

  static double quoteOmr(
    int carrierIndex, {
    required double weightKg,
    required bool homeDelivery,
    required int orders,
    required int fragileCount,
  }) {
    final double base = AppPalette.carrierAt(carrierIndex).baseOmr;
    return round3(
      base +
          (0.32 * weightKg) +
          (homeDelivery ? 0.65 : 0.0) +
          (0.20 * fragileCount) +
          (0.15 * (orders - 1)),
    );
  }
}