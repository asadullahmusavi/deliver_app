class ApiEndpoints {
  const ApiEndpoints._();

  static const String login = '/login';
  static const register = String.fromEnvironment('REGISTRATION_PATH');
  static const String shipments = '/shipments';
  static const String trackShipment = '/shipments/track';
  static const String quotes = '/shipments/quotes';
  static const String branches = '/branches';
  static const String aiCompose = '/ai/compose-orders';
}
