import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/config/env.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/theme/portal_style.dart';
import '../features/account/presentation/inbox_controller.dart';
import '../shared/widgets/portal_brand.dart';

class PortalHeader extends StatelessWidget {
  const PortalHeader(
      {required this.loc,
      required this.dark,
      required this.branches,
      required this.logout,
      required this.inbox,
      required this.openInbox,
      super.key});
  final AppLocaleController loc;
  final bool dark;
  final VoidCallback branches;
  final VoidCallback logout;
  final InboxController? inbox;
  final VoidCallback openInbox;

  @override
  Widget build(BuildContext context) {
    final color = dark ? Colors.white : PortalStyle.ink;
    final surface = dark ? const Color(0xFF142043) : Colors.white;
    final compact = MediaQuery.sizeOf(context).width < 580;
    final tr = loc.tr;
    Widget action(IconData icon, String label, VoidCallback tap,
            {bool showLabel = false}) =>
        DecoratedBox(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: PortalStyle.shadow),
          child: Material(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Tooltip(
                message: label,
                child: InkWell(
                    onTap: tap,
                    child: Container(
                      height: 44,
                      padding:
                          EdgeInsets.symmetric(horizontal: compact ? 11 : 13),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(icon, size: 19, color: color),
                        if (showLabel) ...[
                          const SizedBox(width: 7),
                          Text(label,
                              style: TextStyle(
                                  fontSize: 13,
                                  color: color,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ]),
                    ))),
          ),
        );
    return Row(children: [
      Expanded(
          child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                    color: dark ? Colors.transparent : surface,
                    borderRadius: BorderRadius.circular(17),
                    boxShadow: dark ? null : PortalStyle.shadow),
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(children: [
                      if (dark) ...[
                        const MasarOrb(size: 34),
                        const SizedBox(width: 7),
                        Text(tr('ai_title'),
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                color: color)),
                      ] else
                        PortalWordmark(loc),
                      if (AppEnv.demo || kDebugMode) ...[
                        const SizedBox(width: 9),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                              color: const Color(0xFFFFF2D9),
                              borderRadius: BorderRadius.circular(7)),
                          child: Text(
                              AppEnv.demo
                                  ? tr('demo_tag')
                                  : AppEnv.endpointLabel,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF924B00))),
                        ),
                      ],
                    ])),
              ))),
      const SizedBox(width: 8),
      action(Icons.translate_rounded, loc.isArabic ? 'EN' : 'عربي',
          loc.toggleLocale,
          showLabel: !compact),
      const SizedBox(width: 8),
      action(Icons.storefront_outlined, tr('branches'), branches,
          showLabel: !compact),
      const SizedBox(width: 8),
      if (inbox case final model?) ...[
        ListenableBuilder(
          listenable: model,
          builder: (context, _) => Badge.count(
            count: model.unread,
            isLabelVisible: model.unread > 0,
            backgroundColor: PortalStyle.gold,
            textColor: PortalStyle.ink,
            child: action(Icons.notifications_none_rounded, tr('notifications'),
                openInbox),
          ),
        ),
        const SizedBox(width: 8),
      ],
      action(Icons.logout, tr('logout'), logout),
    ]);
  }
}
