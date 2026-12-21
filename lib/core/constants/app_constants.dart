class AppConstants {
  const AppConstants._();

  static const String currencyCode = 'OMR';

  static const List<String> shipmentSteps = <String>[
    'step_created',
    'step_picked_up',
    'step_in_transit',
    'step_arrived_branch',
    'step_delivered',
  ];
}
