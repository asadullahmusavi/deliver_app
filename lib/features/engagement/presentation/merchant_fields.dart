import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/localization/oman.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/oman_phone.dart';
import '../../../shared/widgets/portal_choices.dart';

class MerchantPreferences {
  int? governorateId = 1;
  String channel = 'social', monthly = '1–20', callback = 'afternoon';

  Map<String, dynamic> toJson() => {
        'governorate_id': governorateId,
        'channel': channel,
        'monthly': monthly,
        'callback': callback,
      };
}

/// The same contact fields serve account registration and the signed-in
/// application. The enclosing form owns submission and the draft.
class MerchantFields extends StatefulWidget {
  const MerchantFields(this.loc,
      {required this.name,
      required this.phone,
      required this.preferences,
      this.regions,
      this.restoreRegion = false,
      this.personal = false,
      this.preview = false,
      this.next = false,
      super.key});

  final AppLocaleController loc;
  final TextEditingController name, phone;
  final MerchantPreferences preferences;
  final Map<int, String>? regions;
  final bool personal, preview, next, restoreRegion;

  @override
  State<MerchantFields> createState() => _MerchantFieldsState();
}

class _MerchantFieldsState extends State<MerchantFields> {
  @override
  void initState() {
    super.initState();
    // The signed-in form must use the ID from this server. If Muscat
    // isn't listed, leave the choice open until the user picks a region.
    final regions = widget.regions;
    if (regions != null && !widget.restoreRegion) {
      widget.preferences.governorateId = regions.entries
          .where((e) => e.value == widget.loc.tr('Muscat'))
          .firstOrNull
          ?.key;
    }
  }

  Widget _label(String key, Widget field) {
    final caption = widget.loc.tr(key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
            child: Text(caption,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800))),
        const SizedBox(height: 6),
        Semantics(label: caption, child: field),
      ],
    );
  }

  Widget _choices(String key, List<String> values, String selected,
      ValueChanged<String> select) {
    final tr = widget.loc.tr;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 10),
      Text(tr(key),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      PortalChoices(
          values, selected, (value) => setState(() => select(value)), tr,
          labelDirection: key == 'monthly' ? TextDirection.ltr : null),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final preferences = widget.preferences;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const countryCode = _PhonePrefix();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!widget.personal) ...[
        Wrap(spacing: 7, runSpacing: 6, children: [
          for (final key in ['free_signup', 'no_registration', 'no_fees'])
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                  color: const Color(0xFFECF2FC),
                  borderRadius: BorderRadius.circular(16)),
              child: Text(tr(key),
                  style: const TextStyle(
                      color: Color(0xFF204FA4),
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ),
        ]),
        const SizedBox(height: 9),
        Text(tr(widget.preview ? 'merchant_help' : 'merchant_apply_help'),
            style: const TextStyle(color: PortalStyle.muted, fontSize: 15)),
        const SizedBox(height: 12),
      ],
      _label(
          'name',
          TextFormField(
            key: const ValueKey('merchant_name'),
            controller: widget.name,
            decoration: InputDecoration(
                hintText: tr(widget.personal ? 'name' : 'store_name'),
                errorMaxLines: 3),
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            validator: (value) {
              final entered = (value ?? '').trim();
              if (entered.isEmpty) return tr('required');
              return entered.runes.length > 100 ? tr('auth_name_length') : null;
            },
          )),
      const SizedBox(height: 12),
      _label(
          'merchant_mobile',
          TextFormField(
            key: const ValueKey('merchant_phone'),
            controller: widget.phone,
            decoration: InputDecoration(
                hintText: '9xxxxxxx',
                hintTextDirection: TextDirection.ltr,
                errorMaxLines: 3,
                prefixIcon: rtl ? null : countryCode,
                suffixIcon: rtl ? countryCode : null),
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            textInputAction:
                widget.next ? TextInputAction.next : TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            inputFormatters: [OmanPhone.formatter],
            validator: (value) => OmanPhone.local(value ?? '') != null
                ? null
                : tr('eight_digits'),
          )),
      if (!widget.personal) ...[
        const SizedBox(height: 12),
        _label(
            'governorate',
            DropdownButtonFormField<int>(
              initialValue: preferences.governorateId,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              menuMaxHeight: 320,
              borderRadius: BorderRadius.circular(14),
              items: [
                for (final entry in (widget.regions ?? governorates).entries)
                  DropdownMenuItem(
                    value: entry.key,
                    child: Text(
                        widget.regions == null ? tr(entry.value) : entry.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => preferences.governorateId = value,
              validator: (value) => value == null ? tr('required') : null,
            )),
        _choices(
            'channel',
            const [
              'social',
              'online_store',
              'home_seller',
              'shop',
              'other_channel'
            ],
            preferences.channel,
            (v) => preferences.channel = v),
        _choices('monthly', const ['1–20', '21–100', '101+'],
            preferences.monthly, (v) => preferences.monthly = v),
        _choices('callback', const ['morning', 'afternoon', 'evening'],
            preferences.callback, (v) => preferences.callback = v),
      ],
    ]);
  }
}

class _PhonePrefix extends StatelessWidget {
  const _PhonePrefix();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(left: 1, right: 12, top: 1, bottom: 1),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        decoration: const BoxDecoration(
          color: PortalStyle.mist,
          borderRadius: BorderRadius.horizontal(left: Radius.circular(13)),
        ),
        child: const Text('+968',
            textDirection: TextDirection.ltr,
            style: TextStyle(color: PortalStyle.muted, fontSize: 15)),
      );
}
