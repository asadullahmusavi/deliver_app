/// Session-only checkout inputs. Never copy contact data from a demo order.
class PickupDraft {
  String contactName = '', contactPhone = '';
  String details = '';
  String? donationOmr;
  // Null until the customer chooses a method for this shipment.
  bool? preferredCredit;
}

class RecipientDraft {
  String details = '';
  String name = '';
  String phone = '';
  String contents = '';
  String goods = '';
  bool cod = false;
}
