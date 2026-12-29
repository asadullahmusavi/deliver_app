import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';

import 'review_payments.dart';

class DemoPayment extends StatelessWidget {
  const DemoPayment(this.loc, {super.key});
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) => ReviewPayments(loc, preview: true);
}
