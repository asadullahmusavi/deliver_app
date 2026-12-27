import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../account/data/account_repository.dart';
import '../data/account_access.dart';
import 'access_dialog.dart';

class PhoneEnrollment extends StatefulWidget {
  const PhoneEnrollment(this.loc, this.client, {required this.profile, super.key});
  final AppLocaleController loc;
  final ApiClient client;
  final AccountProfile profile;

  @override
  State<PhoneEnrollment> createState() => _PhoneEnrollmentState();
}

class _PhoneEnrollmentState extends State<PhoneEnrollment> {
  bool verified = false;

  Future<void> verify() async {
    final result = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AccessDialog(widget.loc, AccountAccess(widget.client),
            phone: widget.profile.phone));
    if (result == 'verified' && mounted) setState(() => verified = true);
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    if (verified || widget.profile.phoneVerified) {
      return Semantics(liveRegion: true, child: Text(tr('access_verified')));
    }
    if (!widget.profile.canVerifyPhone || widget.profile.phone == null) {
      return const SizedBox.shrink();
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(tr('access_use_email')),
      OutlinedButton.icon(
        icon: const Icon(Icons.phone_android_rounded),
        onPressed: verify,
        label: Text(tr('access_verify')),
      ),
    ]);
  }
}
