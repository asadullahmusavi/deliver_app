class CarrierQuote {
  const CarrierQuote(this.carrier, this.priceOmr, this.hours, {this.service});
  final String? service;
  final String carrier;
  final double priceOmr;
  final int hours;

  factory CarrierQuote.fromJson(dynamic row) {
    if (row is Map<String, dynamic>) {
      final name = row['carrier'];
      final price = double.tryParse('${row['price_omr'] ?? row['price']}');
      final hours = int.tryParse('${row['eta_hours']}');
      if (name is String && name.trim().isNotEmpty &&
          price != null && price.isFinite && price >= 0 &&
          hours != null && hours > 0) {
        final service = row['service'];
        return CarrierQuote(name.trim(), price, hours,
            service: service is String && const {'standard', 'vip'}.contains(service)
                ? service
                : null);
      }
    }
    throw const FormatException('Invalid quote');
  }

  static int byPrice(CarrierQuote a, CarrierQuote b) =>
      a.priceOmr.compareTo(b.priceOmr);

  static int byTime(CarrierQuote a, CarrierQuote b) =>
      a.hours == b.hours ? byPrice(a, b) : a.hours.compareTo(b.hours);
}
