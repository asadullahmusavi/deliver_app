import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/localization/oman.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/portal_choices.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../data/engagement_repository.dart';
import 'action_dialog.dart';

Future<void> showMerchantSignup(BuildContext context, AppLocaleController loc,
    {bool previewOnly = false}) async {
  final client = previewOnly ? null : LiveScope.maybeOf(context);
  final message = await showDialog<String>(
    context: context,
    builder: (_) => MerchantSignup(loc,
        repository: client == null ? null : EngagementRepository(client)),
  );
  if (context.mounted && message != null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(loc.tr(message))));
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
  String region = governorates.first;
  int? governorateId;
  String name = '', phone = '';

  static const groups = {
    'channel': [
      'social',
      'online_store',
      'home_seller',
      'shop',
      'other_channel'
    ],
    'monthly': ['1–20', '21–100', '101+'],
    'callback': ['morning', 'afternoon', 'evening']
  };
  final selections = {
    for (final entry in groups.entries) entry.key: entry.value.first
  };

  @override
  void initState() {
    super.initState();
    if (widget.repository != null) loadLocations();
  }

  Future<void> loadLocations() => locations
      .run(() => widget.repository!.governorates(arabic: widget.loc.isArabic));

  @override
  void dispose() {
    locations.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (form.currentState?.validate() != true) return;
    final repository = widget.repository;
    if (repository == null) {
      Navigator.pop(context, 'merchant_done');
      return;
    }
    final status = await repository.apply(
      name: name,
      phone: phone,
      governorateId: governorateId!,
      channel: selections['channel']!,
      monthly: selections['monthly']!,
      callback: selections['callback']!,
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
        icon: Icons.storefront_outlined,
        action: 'submit',
        preview: preview,
        submit: preview || locations.data != null ? submit : null,
        content: locations.busy
            ? const LinearProgressIndicator()
            : locations.failed
                ? RequestFeedback(widget.loc, retry: loadLocations)
                : fields(locations.data),
      ),
    );
  }

  Widget fields(Map<int, String>? regions) {
    final tr = widget.loc.tr;
    return Form(
      key: form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (regions == null) ...[
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final key in ['free_signup', 'no_registration', 'no_fees'])
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                    color: PortalStyle.mist,
                    borderRadius: BorderRadius.circular(14)),
                child: Text(tr(key),
                    style: const TextStyle(
                        color: Color(0xFF204FA4),
                        fontWeight: FontWeight.w700,
                        fontSize: 12)),
              ),
          ]),
          const SizedBox(height: 12),
        ],
        Text(tr(regions == null ? 'merchant_help' : 'merchant_apply_help'),
            style: const TextStyle(color: PortalStyle.muted)),
        const SizedBox(height: 16),
        TextFormField(
          decoration: InputDecoration(
              labelText: tr('store_name'),
              prefixIcon: const Icon(Icons.person_outline)),
          textInputAction: TextInputAction.next,
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          onChanged: (value) => name = value,
          validator: (v) => (v ?? '').trim().isEmpty ? tr('required') : null,
        ),
        const SizedBox(height: 14),
        TextFormField(
          decoration: InputDecoration(
              labelText: tr('phone'),
              prefixIcon: const Center(
                  widthFactor: 1.6,
                  child: Text('+968', textDirection: TextDirection.ltr))),
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
            LengthLimitingTextInputFormatter(8),
          ],
          // Arabic and Persian digits start at U+0660 and U+06F0.
          // Their last hexadecimal digit gives the value required by Laravel.
          onChanged: (value) => phone = value.replaceAllMapped(
              RegExp('[٠-٩۰-۹]'), (m) => (m[0]!.codeUnitAt(0) % 16).toString()),
          validator: (v) => v?.length == 8 ? null : tr('eight_digits'),
        ),
        const SizedBox(height: 14),
        if (regions == null)
          PortalSelect(
              governorates, region, (s) => setState(() => region = s), tr,
              caption: tr('governorate'))
        else
          DropdownButtonFormField<int>(
            isExpanded: true,
            decoration: InputDecoration(labelText: tr('governorate')),
            items: [
              for (final entry in regions.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: (value) => governorateId = value,
            validator: (value) => value == null ? tr('required') : null,
          ),
        for (final entry in groups.entries) ...[
          const SizedBox(height: 12),
          Text(tr(entry.key),
              style: const TextStyle(fontWeight: FontWeight.w800)),
          PortalChoices(entry.value, selections[entry.key]!,
              (s) => setState(() => selections[entry.key] = s), tr),
        ],
      ]),
    );
  }
}
