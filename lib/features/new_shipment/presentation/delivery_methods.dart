import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';

class DeliveryMethods extends StatelessWidget {
  const DeliveryMethods(this.loc,
      {required this.pickup,
      required this.onChange,
      this.allowBranch = true,
      super.key});
  final AppLocaleController loc;
  final bool pickup, allowBranch;
  final ValueChanged<bool> onChange;
  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: const Color(0xffedf0f6),
          borderRadius: BorderRadius.circular(15)),
      child: Row(children: [
        for (final branch in [true, false])
          Expanded(
              child: Semantics(
                  button: true,
                  selected: pickup == branch,
                  child: Material(
                    key: ValueKey(branch ? 'method-branch' : 'method-home'),
                    elevation: pickup == branch ? 2 : 0,
                    shadowColor: Colors.black26,
                    color: pickup == branch ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: branch && !allowBranch
                          ? null
                          : () => onChange(branch),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 5),
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                        branch
                                            ? Icons.storefront_outlined
                                            : Icons.home_outlined,
                                        size: 17),
                                    const SizedBox(width: 6),
                                    Text(
                                        tr(branch
                                            ? 'branch_pickup'
                                            : 'home_delivery'),
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700)),
                                  ]))),
                    ),
                  ))),
      ]),
    );
  }
}
