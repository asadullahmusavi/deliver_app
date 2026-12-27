import 'package:flutter/material.dart';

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
  final message = await showDialog<String>(
    context: context,
    builder: (_) => MerchantSignup(loc,
        repository: client == null ? null : EngagementRepository(client)),
  );
  if (context.mounted && message != null) {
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
  final name = TextEditingController();
  final phone = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.repository != null) loadLocations();
  }

  Future<void> loadLocations() => locations
      .run(() => widget.repository!.governorates(arabic: widget.loc.isArabic));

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
    final status = await repository.apply(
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
        status == MerchantStatus.approved
            ? 'merchant_approved'
            : 'merchant_pending');
  }

  @override
  Widget build(BuildContext context) {
    final preview = widget.repository == null;
    return ListenableBuilder(
      listenable: locations,
      builder: (context, _) => ActionDialog(
        widget.loc,
        title: 'merchant_title',
        wideForm: true,
        action: 'submit',
        preview: preview,
        submit: preview || locations.data != null ? submit : null,
        content: locations.busy
            ? const LinearProgressIndicator()
            : locations.failed
                ? RequestFeedback(widget.loc, retry: loadLocations)
                : Form(
                    key: form,
                    child: MerchantFields(widget.loc,
                        name: name,
                        phone: phone,
                        preferences: preferences,
                        regions: locations.data,
                        preview: preview),
                  ),
      ),
    );
  }
}
