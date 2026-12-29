import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/load_state.dart';
import '../data/engagement_repository.dart';
import 'rewards_dialog.dart';
import 'rewards_summary.dart';

class AccountRewards extends StatefulWidget {
  const AccountRewards(this.loc, this.client, {this.onDonation, super.key});
  final ValueChanged<String?>? onDonation;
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

  Future<void> refresh() async {
    await balance.run(repository.rewards);
    if (mounted) widget.onDonation?.call(balance.data?.donated);
  }

  Future<void> claim(String code) async {
    await repository.claim(code);
    if (mounted) await refresh();
  }

  Future<void> openRewards(bool requestCode) async {
    if (balance.data == null) await refresh();
    final data = balance.data;
    if (!mounted || data == null) return;
    await showRewards(context, widget.loc, data,
        claim: data.canClaim ? claim : null,
        invite: invite,
        existing: _code,
        requestCode: requestCode);
  }

  @override
  void dispose() {
    balance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: balance,
      builder: (context, _) {
        final data = balance.data;
        return RewardsSummary(
          widget.loc,
          data,
          preview: false,
          loading: balance.busy,
          refresh: refresh,
          open: balance.busy ? null : openRewards,
        );
      },
    );
  }
}
