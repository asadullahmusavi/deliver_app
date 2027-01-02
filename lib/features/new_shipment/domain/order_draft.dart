import 'package:latlong2/latlong.dart';
import '../../branches/domain/branch.dart';
import 'carrier_quote.dart';
import 'checkout_draft.dart';
import 'checkout_stop.dart';
import 'oman_place.dart';

class OrderDraft {
  Place? selectedPickup;
  final livePickup = PickupDraft();

  bool get sameStops =>
      selectedPickup != null &&
      selectedPickup!.point == destination &&
      !distinctNamedAreas(selectedPickup, selectedPlace);

  bool get incompleteRoute =>
      selectedPickup == null || destination == null || sameStops;

  LatLng? destination;
  Place? selectedPlace;
  String address = '';
  // A pin change invalidates its quotes, not the recipient's parcel count.
  int parcelCount = 1;
  Branch? liveBranch;
  final liveRecipient = RecipientDraft();
  String recipient = '';
  String phone = '';
  String contents = '';
  String collection = '';
  bool cod = false;
  bool pickup = false;
  String carrier = 'Daleeli';

  List<CarrierQuote> get options => [
        if (pickup) const CarrierQuote('Genakom VIP', 4.5, 4, service: 'vip'),
        CarrierQuote('Daleeli', pickup ? 1.6 : 1.7, 48),
        CarrierQuote('Masar', pickup ? 1.7 : 1.8, 12),
        CarrierQuote('Wasalli', pickup ? 1.9 : 2.1, 24),
        CarrierQuote('Asyad', pickup ? 2.0 : 2.3, 24),
      ];

  CarrierQuote get quote => options.firstWhere((q) => q.carrier == carrier);
  int get baisa => (quote.priceOmr * 1000).round();
}

class DemoBasket {
  final orders = [OrderDraft()];
  int active = 0;
  bool donation = false;

  OrderDraft get current => orders[active];
  bool get ready => orders.every((order) => order.destination != null);
  int get shipping => orders.fold<int>(0, (sum, order) => sum + order.baisa);
  static const pickupFee = 500;
  int get total => shipping + pickupFee + (donation ? 100 : 0);

  Map<String, int> get byCarrier {
    final totals = <String, int>{};
    for (final order in orders) {
      totals.update(order.carrier, (value) => value + order.baisa,
          ifAbsent: () => order.baisa);
    }
    return totals;
  }

  void add() {
    orders.add(OrderDraft());
    active = orders.length - 1;
  }

  void remove(int index) {
    if (orders.length == 1) return;
    orders.removeAt(index);
    if (active >= orders.length || index < active) active--;
  }

  static String amount(int baisa) => '${(baisa / 1000).toStringAsFixed(3)} OMR';
}
