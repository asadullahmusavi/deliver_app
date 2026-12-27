import '../../../core/config/env.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

typedef AccessOptions = ({bool registration, bool recovery, bool sms});

/// Optional server features, separate from ordinary bearer-token login.
class AccountAccess {
  const AccountAccess(this.client);
  final ApiClient client;

  Future<AccessOptions> options() async {
    try {
      final data = await client.getJson(ApiEndpoints.capabilities);
      if (data['registration'] is! bool) {
        throw const FormatException('Missing registration availability');
      }
      return (
        registration: data['registration'] == true,
        recovery: data['recovery'] == true,
        sms: AppEnv.hosted ? data['sms'] == true : data['sms'] != false,
      );
    } on AppException catch (error) {
      // A missing hosted route cannot confirm signup or SMS support. Keep
      // the legacy fallback only for explicitly configured older servers.
      if (AppEnv.hosted) rethrow;
      if (error.statusCode == 404 || error.statusCode == 405) {
        return (registration: true, recovery: false, sms: true);
      }
      rethrow;
    }
  }

  Future<String> request({required bool recovery, required String value}) async {
    final result = await client.postJson(
        recovery ? ApiEndpoints.requestRecovery : ApiEndpoints.requestEnrollment,
        data: recovery ? {'email': value.trim()} : {'current_password': value});
    final id = result['challenge_id'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('No verification challenge');
    }
    return id;
  }

  Future<void> complete(String id, String code, {String? password}) async {
    final recovery = password != null;
    final result = await client.postJson(
        recovery ? ApiEndpoints.resetPassword : ApiEndpoints.verifyEnrollment,
        data: {
          'challenge_id': id,
          'code': code,
          if (recovery) ...{
            'password': password,
            'password_confirmation': password,
          },
        });
    if (result[recovery ? 'reset' : 'phone_verified'] != true) {
      throw const FormatException('Verification was not confirmed');
    }
  }
}
