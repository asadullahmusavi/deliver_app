import '../config/env.dart';

class ApiEndpoints {
  const ApiEndpoints._();

  static const capabilities = '/capabilities';
  static const requestEnrollment = '/phone/request';
  static const verifyEnrollment = '/phone/verify';
  static const requestRecovery = '/password/request';
  static const resetPassword = '/password/reset';
  static const String login = '/login';
  static const register = String.fromEnvironment('REGISTRATION_PATH',
      defaultValue: AppEnv.hosted ? '/register' : '');
  static const wallet = '/wallet';
  static const me = '/me';
  static const logout = '/logout';
  static const requestOtp = '/otp/request';
  static const verifyOtp = '/otp/verify';
  static const locations = '/locations';
  static const carriers = '/carriers';
  static const checkoutQuotes = '/checkout/quotes';
  static const bookingRequests = '/booking-requests';
  static const reviewQueue = '/operations/bookings';
  static const dispatchQueue = '/operations/dispatch';
  static const deliveryQueue = '/operations/deliveries';
  static String advanceDelivery(String tracking) =>
      '$deliveryQueue/${Uri.encodeComponent(tracking)}/advance';
  static String assignDriver(String tracking) =>
      '$dispatchQueue/${Uri.encodeComponent(tracking)}/assign';
  static String reviewBooking(String id) =>
      '$reviewQueue/${Uri.encodeComponent(id)}/review';
  static String cancelBooking(String id) =>
      '$bookingRequests/${Uri.encodeComponent(id)}/cancel';
  static String cancelShipment(String trackingNumber) =>
      '$shipments/${Uri.encodeComponent(trackingNumber)}/cancel';
  static const payments = '/payments';
  static String paymentStatus(String id) =>
      '$payments/${Uri.encodeComponent(id)}';
  static const merchantApplications = '/merchant-applications';
  static const ratings = '/ratings';
  static const mapLink = '/map-link';
  static const rewards = '/rewards';
  static const referrals = '/referrals';
  static const announcements = '/announcements';
  static const devices = '/devices';
  static const removeDevice = '/devices/remove';
  static const notifications = '/notifications';
  static String markRead(int id) => '$notifications/$id/read';
  static const chat = '/chat';

  static const String shipments = '/shipments';
  static const String trackShipment = '/shipments/track';
  static const String quotes = '/shipments/quotes';
  static const String branches = '/branches';
  static const String aiCompose = '/ai/compose-orders';
}
