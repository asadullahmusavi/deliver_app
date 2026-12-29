import 'package:flutter/material.dart';

import '../core/config/env.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/theme/portal_style.dart';
import '../features/account/presentation/inbox_controller.dart';

/// The wordmark doubles as the account menu so the map stays unobstructed.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.loc,
    required this.branches,
    required this.inbox,
    required this.openInbox,
    required this.logout,
  });

  final AppLocaleController loc;
  final InboxController? inbox;
  final VoidCallback branches, openInbox, logout;

  Widget _surface(Widget child) => Container(
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xf5ffffff),
          borderRadius: BorderRadius.circular(16),
          boxShadow: PortalStyle.shadow,
        ),
        child: Material(color: Colors.transparent, child: child),
      );

  Widget _button(
    String label,
    String tooltip,
    VoidCallback action,
    double width,
  ) =>
      _surface(
        Tooltip(
          message: tooltip,
          excludeFromSemantics: tooltip == label,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: action,
            child: SizedBox(
              width: width,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: width < 60 ? 16 : 13,
                      fontWeight: FontWeight.w700,
                      color: PortalStyle.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final logo = _surface(
      PopupMenuButton<String>(
        tooltip: MaterialLocalizations.of(context).showMenuTooltip,
        position: PopupMenuPosition.under,
        onSelected: (value) => value == 'inbox' ? openInbox() : logout(),
        itemBuilder: (_) => [
          if (inbox != null)
            PopupMenuItem(
              value: 'inbox',
              child: Text('${tr("notifications")} (${inbox!.unread})'),
            ),
          PopupMenuItem(value: 'logout', child: Text(tr('logout'))),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              textDirection: TextDirection.ltr,
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/brand/treends.png',
                  height: 21,
                  semanticLabel: 'Treends',
                ),
                const _WordmarkDivider(),
                Text(
                  tr('sub_brand'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: PortalStyle.ink,
                  ),
                ),
                if (AppEnv.demo)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xfffff2db),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tr('demo_tag'),
                      style: const TextStyle(
                        color: Color(0xff955809),
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: inbox == null
                ? logo
                : ListenableBuilder(
                    listenable: inbox!,
                    child: logo,
                    builder: (_, child) => Badge(
                      backgroundColor: PortalStyle.gold,
                      isLabelVisible: inbox!.unread > 0,
                      child: child,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        _button(
          loc.isArabic ? 'EN' : 'ع',
          loc.isArabic ? 'English' : 'عربي',
          loc.toggleLocale,
          40,
        ),
        const SizedBox(width: 8),
        _button(tr('branches'), tr('branches'), branches, 82),
      ],
    );
  }
}

class _WordmarkDivider extends StatelessWidget {
  const _WordmarkDivider();
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 18,
        color: const Color(0xffd4d8e2),
        margin: const EdgeInsets.symmetric(horizontal: 8),
      );
}
