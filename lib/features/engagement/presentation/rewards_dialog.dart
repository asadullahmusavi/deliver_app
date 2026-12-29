import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../data/engagement_repository.dart';
import 'rewards_summary.dart';
import 'share_invite.dart' if (dart.library.js_interop) 'share_invite_web.dart';

typedef Invitation = ({String code, String? link});

Future<void> showRewards(
  BuildContext context,
  AppLocaleController loc,
  RewardsBalance balance, {
  Future<Invitation> Function()? invite,
  Future<void> Function(String)? claim,
  Invitation? existing,
  bool requestCode = false,
}) =>
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x800b183b),
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child:
            _RewardsDialog(loc, balance, invite, requestCode, existing, claim),
      ),
    );

class _RewardsDialog extends StatefulWidget {
  const _RewardsDialog(this.loc, this.balance, this.invite, this.requestCode,
      this.existing, this.claim);
  final Future<void> Function(String)? claim;
  final Invitation? existing;
  final AppLocaleController loc;
  final RewardsBalance balance;
  final Future<Invitation> Function()? invite;
  final bool requestCode;
  @override
  State<_RewardsDialog> createState() => _RewardsDialogState();
}

class _RewardsDialogState extends State<_RewardsDialog> {
  final rulesKey = GlobalKey();
  final inviteKey = GlobalKey();
  Invitation? invitation;
  bool get canInvite =>
      widget.balance.active && widget.balance.invitationsEnabled;

  void reveal(bool invite) {
    final target = (invite ? inviteKey : rulesKey).currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target,
          duration: const Duration(milliseconds: 220), alignment: .4);
    }
    if (invite && canInvite && invitation == null) request();
  }

  bool loading = false, failed = false;
  String? feedback;
  bool get demo => widget.invite == null;
  String tr(String key) => widget.loc.tr(key);
  @override
  void initState() {
    super.initState();
    if (demo) {
      invitation = (code: 'TREENDS30', link: null);
    } else if (canInvite && widget.existing != null) {
      invitation = widget.existing;
    } else if (widget.requestCode && canInvite) {
      request();
    }
  }

  Future<void> request() async {
    if (loading || !canInvite || invitation != null) return;
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      invitation = await widget.invite!();
    } on Exception {
      failed = true;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> share(Invitation invite) async {
    final text = widget.loc.tr('invite_message', params: {'code': invite.code});
    final message = invite.link == null ? text : '$text\n${invite.link}';
    if (await shareInvite(message)) return;
    try {
      await Clipboard.setData(
          ClipboardData(text: invite.link == null ? invite.code : message));
      if (mounted) setState(() => feedback = 'reward_copied');
    } catch (_) {
      if (mounted) setState(() => feedback = 'referral_copy_failed');
    }
  }

  Widget rule(IconData icon, String title, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 17, color: PortalStyle.blue),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: Text(title)),
            const SizedBox(width: 8),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xffab6100),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget referral() {
    final current = invitation;
    return Container(
      key: inviteKey,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xfffff8ee),
        border: Border.all(color: const Color(0xfff5dbb0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: RewardsSummary.gold,
                foregroundColor: Colors.white,
                child: Icon(Icons.person_add_alt_1_outlined, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(demo || widget.balance.friendBonus > 0
                          ? 'reward_invite'
                          : 'referral_invite'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xff603505),
                        fontSize: 14,
                      ),
                    ),
                    if (demo || widget.balance.referralBonus > 0)
                      Text(
                        demo ||
                                (widget.balance.friendBonus == 20 &&
                                    widget.balance.referralBonus == 30)
                            ? tr('reward_demo_terms')
                            : widget.loc.tr('reward_terms', params: {
                                'n': '${widget.balance.referralBonus}'
                              }),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xff704111),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (loading)
            const LinearProgressIndicator()
          else if (current == null) ...[
            if (failed) Text(tr('request_failed')),
            FilledButton(
              onPressed: request,
              child: Text(tr(failed ? 'retry' : 'reward_get_code')),
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xffe1bd7a)),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Semantics(
                      label: '${tr("referral_code")} ${current.code}',
                      child: SelectableText(
                        current.code,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: Color(0xff563405),
                          fontSize: 14,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 106),
                  child: FilledButton(
                    onPressed: () => share(current),
                    style: FilledButton.styleFrom(
                      backgroundColor: PortalStyle.ink,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(tr('reward_share')),
                  ),
                ),
              ],
            ),
          if (feedback != null)
            Semantics(liveRegion: true, child: Text(tr(feedback!))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.balance;
    String points(int n) => '+$n ${tr("points_suffix")}';
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: PortalStyle.ink,
                  fontSize: 13,
                ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr('rewards_title'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                RewardsSummary(widget.loc, b,
                    preview: demo, open: reveal, insideDialog: true),
                const SizedBox(height: 8),
                if (b.active &&
                    (b.perShipment > 0 ||
                        b.threshold > 0 ||
                        (canInvite && b.referralBonus > 0)))
                  Container(
                    key: rulesKey,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: PortalStyle.line),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    child: Column(
                      children: [
                        if (b.active && b.perShipment > 0)
                          rule(
                            Icons.inventory_2_outlined,
                            tr('reward_completed'),
                            points(b.perShipment),
                          ),
                        if (canInvite && b.referralBonus > 0) ...[
                          if (b.perShipment > 0) const Divider(height: 1),
                          rule(
                            Icons.person_add_alt_1_outlined,
                            tr('reward_first'),
                            points(b.referralBonus),
                          ),
                        ],
                        if (b.active && b.threshold > 0) ...[
                          if (b.perShipment > 0 ||
                              (canInvite && b.referralBonus > 0))
                            const Divider(height: 1),
                          rule(
                            Icons.card_giftcard,
                            widget.loc.tr(
                              'reward_every',
                              params: {'n': '${b.threshold}'},
                            ),
                            tr('reward_free'),
                          ),
                        ],
                      ],
                    ),
                  ),
                if (canInvite)
                  referral()
                else
                  Padding(
                      key: inviteKey,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(tr('reward_invites_off'),
                          textAlign: TextAlign.center)),
                if (canInvite && widget.claim != null)
                  _ClaimInvite(widget.loc, widget.claim!),
                if (demo)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      tr('reward_demo_note'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: PortalStyle.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: PortalStyle.ink,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(tr('reward_ok')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClaimInvite extends StatefulWidget {
  const _ClaimInvite(this.loc, this.claim);
  final AppLocaleController loc;
  final Future<void> Function(String) claim;
  @override
  State<_ClaimInvite> createState() => _ClaimInviteState();
}

class _ClaimInviteState extends State<_ClaimInvite> {
  String code = '';
  bool busy = false, accepted = false, failed = false;
  Future<void> submit() async {
    if (busy || code.trim().isEmpty) return;
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      await widget.claim(code);
      accepted = true;
    } on Exception {
      failed = true;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    if (accepted) {
      return Semantics(liveRegion: true, child: Text(tr('claim_done')));
    }
    return ExpansionTile(
        title: Text(tr('claim_code'), style: const TextStyle(fontSize: 13)),
        children: [
          TextField(
              enabled: !busy,
              autocorrect: false,
              textDirection: TextDirection.ltr,
              onChanged: (v) => setState(() => code = v),
              onSubmitted: (_) => submit(),
              decoration: InputDecoration(
                  labelText: tr('claim_code'),
                  errorText: failed ? tr('claim_error') : null,
                  errorMaxLines: 3)),
          FilledButton(
              onPressed: busy || code.trim().isEmpty ? null : submit,
              child: Text(tr('confirm')))
        ]);
  }
}
