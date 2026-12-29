import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/config/env.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/checkout_input.dart';
import 'booking_reference_storage.dart'
    if (dart.library.js_interop) 'booking_reference_storage_web.dart';

/// Store only an opaque request ID. Contact and address fields stay in memory.
/// A restart can check the original request without replaying a booking.
class BookingRecovery {
  BookingRecovery._(
      this._client, this._key, this.accountId, this.sender, this.needsContact);

  static final _volatile = <String, String>{};
  final ApiClient _client;
  final String _key;
  final int accountId;
  final String sender;
  final bool needsContact;
  bool volatileOnly = false;

  static Future<BookingRecovery> open(ApiClient client) async {
    final profile = await client.getJson(ApiEndpoints.me);
    final user = profile['id'];
    if (user is! int || user <= 0) {
      throw const FormatException('Missing checkout account');
    }
    final portal = base64Url.encode(utf8.encode(AppEnv.apiBaseUrl));
    final phone = profile['phone']?.toString() ?? '';
    final available = profile['has_pickup_phone'];
    final name = profile['name'];
    return BookingRecovery._(
        client,
        'masar_booking_${portal}_$user',
        user,
        name is String ? name.trim() : '',
        available is bool ? !available : !CheckoutInput.validPhone(phone));
  }

  Future<String?> pending() async {
    try {
      final value = await bookingReferences.read(key: _key);
      return value ?? _volatile[_key];
    } on UnsupportedError {
      volatileOnly = true;
      return _volatile[_key];
    } on MissingPluginException {
      // Platforms without a secure storage plugin can only protect this run.
      volatileOnly = true;
      return _volatile[_key];
    }
  }

  Future<void> reserve(String reference) async {
    final previous = await pending();
    if (previous != null && previous != reference) {
      throw const AppException(
          message: 'Resolve previous booking first', code: 'booking_pending');
    }
    if (previous == reference) return;
    if (volatileOnly) {
      _volatile[_key] = reference;
    } else {
      await bookingReferences.write(key: _key, value: reference);
    }
  }

  Future<void> clear(String reference) async {
    if (await pending() != reference) return;
    if (!volatileOnly) await bookingReferences.delete(key: _key);
    _volatile.remove(_key);
  }

  /// A null receipt requires an explicit server confirmation under owner lock.
  /// Timeouts, malformed replies and missing endpoints must leave the key intact.
  Future<String?> receipt(String reference) async {
    final reply = await _client.getJson(
        '${ApiEndpoints.bookingRequests}/recover',
        queryParameters: {'client_request_id': reference});
    if (reply['found'] == false) return null;
    final id = reply['batch_id'];
    if (reply['found'] != true ||
        id is! String ||
        !RegExp(r'^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$')
            .hasMatch(id)) {
      throw const FormatException('Invalid recovered booking');
    }
    return id;
  }
}
