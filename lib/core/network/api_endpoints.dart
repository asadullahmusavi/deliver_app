class ApiEndpoints {
  const ApiEndpoints._();

  static const String login = '/login';
  static const register = String.fromEnvironment('REGISTRATION_PATH');
  static const me = '/me';
  static const logout = '/logout';
  static const requestOtp = '/otp/request';
  static const verifyOtp = '/otp/verify';
  static const locations = '/locations';
  static const carriers = '/carriers';
  static const checkoutQuotes = '/checkout/quotes';
  static const bookingRequests = '/booking-requests';
  static const payments = '/payments';
  static String paymentStatus(String id) =>
      '$payments/${Uri.encodeComponent(id)}';
  static const merchantApplications = '/merchant-applications';
  static const ratings = '/ratings';
  static const rewards = '/rewards';
  static const referrals = '/referrals';
  static const announcements = '/announcements';
  static const notifications = '/notifications';
  static String markRead(int id) => '$notifications/$id/read';
  static const chat = '/chat';

  static const String shipments = '/shipments';
  static const String trackShipment = '/shipments/track';
  static const String quotes = '/shipments/quotes';
  static const String branches = '/branches';
  static const String aiCompose = '/ai/compose-orders';
}
