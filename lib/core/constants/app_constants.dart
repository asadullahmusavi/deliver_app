class AppConstants {
  const AppConstants._();

  static const String currencyCode = 'OMR';
  static const int rewardsGoalShipments = 10;
  static const int pointsPerShipment = 10;
  static const int pointsPerInvite = 30;
  static const int freeShipmentPoints = 100;

  static const List<String> partners = <String>[
    'Genakom',
    'Asyad',
    'Wasalli',
    'Daleeli',
    'Masar',
  ];

  static const List<String> shipmentSteps = <String>[
    'step_created',
    'step_picked_up',
    'step_in_transit',
    'step_arrived_branch',
    'step_delivered',
  ];
}