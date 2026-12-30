import 'package:flutter/material.dart';
import 'merchant_access.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../core/utils/oman_phone.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../data/engagement_repository.dart';
import 'action_dialog.dart';
import 'merchant_fields.dart';

Future<void> showMerchantSignup(BuildContext context, AppLocaleController loc,
    {bool previewOnly = false}) async {
  final client = previewOnly ? null : LiveScope.maybeOf(context);
  final scope = MerchantScope.maybeOf(context);
  final access = scope?.access;
  if (!previewOnly && access != null && !access.editable) return;
  final message = await showDialog<String>(
    context: context,
    builder: (_) => MerchantSignup(loc,
        repository: client == null ? null : EngagementRepository(client)),
  );
  if (context.mounted && message != null) {
    if (client != null) {
      // The application response is authoritative even before the next refresh.
      scope?.submitted(message == 'merchant_approved'
          ? MerchantAccess.approved
          : MerchantAccess.pending);
    }
    final overlay =
        Scaffold.maybeOf(context)?.widget.bottomNavigationBar == null &&
            MediaQuery.sizeOf(context).height >= 300 &&
            MediaQuery.viewInsetsOf(context).bottom == 0;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      margin:
          EdgeInsets.fromLTRB(12, 8, 12, overlay ? PortalStyle.dockSpace : 12),
      content: Text(loc.tr(message)),
    ));
  }
}

class MerchantSignup extends StatefulWidget {
  const MerchantSignup(this.loc, {this.repository, super.key});
  final AppLocaleController loc;
  final EngagementRepository? repository;
  @override
  State<MerchantSignup> createState() => _MerchantSignupState();
}

class _MerchantSignupState extends State<MerchantSignup> {
  final form = GlobalKey<FormState>();
  final locations = LoadState<Map<int, String>>();
  final preferences = MerchantPreferences();
  String? status;
  final name = TextEditingController();
  final phone = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.repository != null) loadLocations();
  }

  Future<void> loadLocations() => locations.run(() async {
        final repository = widget.repository!;
        final saved = await repository.merchantApplication();
        if (!mounted) return <int, String>{};
        status = saved['status'] as String?;
        if (status == 'approved') return <int, String>{};
        final regions =
            await repository.governorates(arabic: widget.loc.isArabic);
        if (!mounted) return regions;
        name.text = saved['name'] as String? ?? '';
        phone.text = OmanPhone.local(saved['phone'] as String? ?? '') ?? '';
        if (status == 'pending' || status == 'rejected') {
          final id = saved['governorate_id'];
          preferences.governorateId =
              id is int && regions.containsKey(id) ? id : null;
          preferences.channel = saved['channel'] as String;
          preferences.monthly = saved['monthly'] as String;
          preferences.callback = saved['callback'] as String;
        }
        return regions;
      });

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    locations.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final invalid = form.currentState?.validateGranularly();
    if (invalid == null) return;
    if (invalid.isNotEmpty) {
      // The submit action may be well below the first missing field.
      final first = invalid.first;
      await WidgetsBinding.instance.endOfFrame;
      if (first.mounted) {
        await Scrollable.ensureVisible(first.context, alignment: .25);
      }
      return;
    }
    final repository = widget.repository;
    if (repository == null) {
      Navigator.pop(context, 'merchant_done');
      return;
    }
    final submitted = await repository.apply(
      name: name.text,
      phone: OmanPhone.local(phone.text)!,
      governorateId: preferences.governorateId!,
      channel: preferences.channel,
      monthly: preferences.monthly,
      callback: preferences.callback,
    );
    if (!mounted) return;
    Navigator.pop(
        context,
        submitted == MerchantStatus.approved
            ? 'merchant_approved'
            : status == 'pending'
                ? 'merchant_updated'
                : 'merchant_pending');
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.repository == null;
    return ListenableBuilder(
      listenable: locations,
      builder: (context, _) {
        if (status == 'approved' && !locations.busy) {
          return AlertDialog(
            title: Text(widget.loc.tr('merchant_state_approved')),
            content: Text(widget.loc.tr('merchant_approved')),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(widget.loc.tr('close'))),
            ],
          );
        }
        return ActionDialog(
          widget.loc,
          title: status == 'pending'
              ? 'merchant_edit'
              : status == 'rejected'
                  ? 'merchant_reapply'
                  : 'merchant_title',
          wideForm: true,
          action: status == 'pending' ? 'merchant_update' : 'submit',
          preview: preview,
          submit: preview || locations.data != null ? submit : null,
          content: locations.busy
              ? const LinearProgressIndicator()
              : locations.failed
                  ? RequestFeedback(widget.loc, retry: loadLocations)
                  : Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (status == 'pending' || status == 'rejected')
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(widget.loc.tr(status == 'pending'
                                  ? 'merchant_pending_edit'
                                  : 'merchant_rejected')),
                            ),
                          MerchantFields(widget.loc,
                              name: name,
                              phone: phone,
                              preferences: preferences,
                              restoreRegion: status != null,
                              regions: locations.data,
                              preview: preview),
                        ],
                      ),
                    ),
        );
      },
    );
  }
}

/// Used on the home banner, shipment list and account page. Pending merchants
/// can correct their existing application without creating another one.
class MerchantAction extends StatelessWidget {
  const MerchantAction(this.loc, this.access, {this.onDark = false, super.key});
  final AppLocaleController loc;
  final MerchantAccess access;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MerchantBadge(loc, access),
            if (access.editable || access == MerchantAccess.unavailable)
              TextButton(
                  style: onDark
                      ? TextButton.styleFrom(foregroundColor: Colors.white)
                      : null,
                  onPressed: access == MerchantAccess.unavailable
                      ? MerchantScope.maybeOf(context)?.refresh
                      : () => showMerchantSignup(context, loc),
                  child: Text(loc.tr(switch (access) {
                    MerchantAccess.pending => 'merchant_edit',
                    MerchantAccess.rejected => 'merchant_reapply',
                    MerchantAccess.unavailable => 'wallet_retry',
                    _ => 'merchant_create',
                  }))),
          ]);
}
