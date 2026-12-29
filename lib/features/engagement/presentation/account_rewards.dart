import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../data/engagement_repository.dart';
import 'rewards_dialog.dart';
import 'rewards_summary.dart';

class AccountRewards extends StatefulWidget {
  const AccountRewards(this.loc, this.client, {super.key});
  final AppLocaleController loc;
  final ApiClient client;

  @override
  State<AccountRewards> createState() => _AccountRewardsState();
}

class _AccountRewardsState extends State<AccountRewards> {
  late final repository = EngagementRepository(widget.client);
  final balance = LoadState<RewardsBalance>();
  Invitation? _code;
  Future<Invitation>? _pending;

  Future<Invitation> invite() async {
    if (_code != null) return _code!;
    try {
      return _code = await (_pending ??= repository.invite());
    } finally {
      _pending = null;
    }
  }

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() => balance.run(repository.rewards);

  @override
  void dispose() {
    balance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return ListenableBuilder(
      listenable: balance,
      builder: (context, _) {
        final data = balance.data;
        if (balance.busy) return const LinearProgressIndicator();
        if (data == null || balance.failed) {
          return Row(
            children: [
              Expanded(
                child: Text(
                  tr('request_failed'),
                  style: const TextStyle(color: PortalStyle.ink),
                ),
              ),
              IconButton(
                onPressed: refresh,
                tooltip: tr('retry'),
                icon: const Icon(Icons.refresh),
              ),
            ],
          );
        }
        return RewardsSummary(
          widget.loc,
          data,
          preview: false,
          refresh: refresh,
          open: (requestCode) => showRewards(
            context,
            widget.loc,
            data,
            invite: invite,
            requestCode: requestCode,
          ),
        );
      },
    );
  }
}
