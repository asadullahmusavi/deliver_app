import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../data/push_session.dart';

class PushControl extends StatelessWidget {
  const PushControl(this.loc, this.client, {required this.enabled, super.key});
  final AppLocaleController loc;
  final ApiClient client;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final session = PushSession.of(client);
    if (session == null) return const SizedBox.shrink();
    return ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          if (!session.supported || (!enabled && !session.active)) {
            return const SizedBox.shrink();
          }
          return Card(
              child: Column(children: [
            SwitchListTile(
              title: Text(loc.tr('push_title')),
              subtitle: Text(loc.tr(session.error ?? 'push_description')),
              value: session.active,
              onChanged: session.busy ? null : session.change,
            ),
            if (session.error != null && !session.busy)
              TextButton(
                onPressed: session.retry,
                child: Text(loc.tr('retry')),
              ),
          ]));
        });
  }
}
