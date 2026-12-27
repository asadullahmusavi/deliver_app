import 'package:flutter/material.dart';

import '../../core/theme/portal_style.dart';

class PortalChoices extends StatelessWidget {
  const PortalChoices(this.values, this.selected, this.onSelect, this.label,
      {this.color, this.labelDirection, super.key});
  final Iterable<String> values;
  final String selected;
  final ValueChanged<String> onSelect;
  final String Function(String) label;
  final Color Function(String)? color;
  final TextDirection? labelDirection;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 7, runSpacing: 2, children: [
        for (final value in values)
          ChoiceChip(
              label: Text(label(value), textDirection: labelDirection),
              selected: value == selected,
              showCheckmark: false,
              avatar: color != null && value.isNotEmpty
                  ? CircleAvatar(radius: 5, backgroundColor: color!(value))
                  : null,
              onSelected: (_) => onSelect(value),
              shape: const StadiumBorder(),
              selectedColor: PortalStyle.ink,
              backgroundColor: Colors.white,
              side: BorderSide(
                  color:
                      value == selected ? PortalStyle.ink : PortalStyle.line),
              labelStyle: TextStyle(
                  color: value == selected ? Colors.white : PortalStyle.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700))
      ]);
}

class PortalSelect extends StatelessWidget {
  const PortalSelect(this.values, this.selected, this.onSelect, this.label,
      {this.caption, super.key});
  final Iterable<String> values;
  final String selected;
  final ValueChanged<String> onSelect;
  final String Function(String) label;
  final String? caption;
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
      key: ValueKey(selected),
      initialValue: selected,
      isExpanded: true,
      menuMaxHeight: 320,
      decoration: InputDecoration(labelText: caption),
      borderRadius: BorderRadius.circular(16),
      items: [
        for (final value in values)
          DropdownMenuItem(
              value: value,
              child: Text(label(value),
                  maxLines: 1, overflow: TextOverflow.ellipsis))
      ],
      onChanged: (value) {
        if (value != null) onSelect(value);
      });
}
