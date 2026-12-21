import 'package:flutter/material.dart';
import '../../core/localization/app_locale_controller.dart';

class RequestFeedback extends StatelessWidget {
  const RequestFeedback(this.loc, {this.retry, super.key});
  final AppLocaleController loc;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(retry == null ? Icons.inbox_outlined : Icons.cloud_off_outlined,
              size: 36),
          const SizedBox(height: 12),
          Text(loc.tr(retry == null ? 'empty' : 'request_failed'),
              textAlign: TextAlign.center),
          if (retry != null)
            TextButton(onPressed: retry, child: Text(loc.tr('retry'))),
        ],
      ),
    );
  }
}
