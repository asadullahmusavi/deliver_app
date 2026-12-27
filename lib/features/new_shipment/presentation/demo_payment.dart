import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';

/// A read-only preview of payment options. No collection is initiated.
class DemoPayment extends StatelessWidget {
  const DemoPayment(this.loc, {super.key});
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    return Card(
      child: Column(children: [
        ListTile(
          leading: const Icon(Icons.payments_outlined),
          title: Text(tr('cash')),
          selected: true,
          trailing: const Icon(Icons.check_circle_outline),
        ),
        ListTile(
          enabled: false,
          leading: const Icon(Icons.wallet_outlined),
          title: Text(tr('credit')),
          subtitle: Text(tr('unavailable')),
        ),
      ]),
    );
  }
}
