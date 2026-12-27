import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/localization/oman.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../core/utils/oman_phone.dart';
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

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: ExcludeSemantics(
          child:
              Text(text, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      );

  Widget fields(Map<int, String>? regions) {
    final tr = widget.loc.tr;
    return Form(
      key: form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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
        Text(tr(regions == null ? 'merchant_help' : 'merchant_apply_help'),
            style: const TextStyle(color: PortalStyle.muted)),
        const SizedBox(height: 16),
        _label(tr('name')),
        Semantics(
          label: tr('name'),
          child: TextFormField(
            key: const ValueKey('merchant_name'),
            decoration:
                InputDecoration(hintText: tr('store_name'), errorMaxLines: 3),
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            onChanged: (value) => name = value,
            validator: (value) {
              final entered = (value ?? '').trim();
              if (entered.isEmpty) return tr('required');
              return entered.runes.length > 100 ? tr('auth_name_length') : null;
            },
          ),
        ),
        const SizedBox(height: 14),
        _label(tr('merchant_mobile')),
        Semantics(
          label: tr('merchant_mobile'),
          child: TextFormField(
            key: const ValueKey('merchant_phone'),
            decoration: const InputDecoration(
                hintText: '9xxxxxxx',
                hintTextDirection: TextDirection.ltr,
                errorMaxLines: 3,
                prefixIcon: Center(
                    widthFactor: 1.6,
                    child: Text('+968', textDirection: TextDirection.ltr))),
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            inputFormatters: [OmanPhone.formatter],
            onChanged: (value) => phone = OmanPhone.local(value) ?? '',
            validator: (value) => OmanPhone.local(value ?? '') != null
                ? null
                : tr('eight_digits'),
          ),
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
            menuMaxHeight: 320,
            items: [
              for (final entry in regions.entries)
                DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value,
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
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
