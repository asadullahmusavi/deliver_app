import 'package:flutter/foundation.dart';

import 'shipment_entity.dart';

abstract class ShipmentsRepository {
  Future<List<ShipmentEntity>> fetchShipments();
  Future<ShipmentEntity?> trackShipment(String trackingNumber);
}

/// Live screens use one account-scoped repository. A change made from a
/// notification can invalidate a list that is still mounted beneath the inbox.
abstract class ObservableShipmentsRepository extends ChangeNotifier
    implements ShipmentsRepository {
  void invalidateShipments() {
    // A request may finish after logout, when the shell has been disposed.
    if (hasListeners) notifyListeners();
  }
}
