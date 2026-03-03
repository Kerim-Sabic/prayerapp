import 'package:flutter/material.dart';

import '../core/app_types.dart';

class CompanionTabs extends StatelessWidget {
  const CompanionTabs({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final CompanionSection selected;
  final ValueChanged<CompanionSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<CompanionSection>(
      showSelectedIcon: false,
      segments: CompanionSection.values
          .map(
            (section) => ButtonSegment<CompanionSection>(
              value: section,
              label: Text(section.label),
            ),
          )
          .toList(),
      selected: <CompanionSection>{selected},
      onSelectionChanged: (selection) => onSelected(selection.first),
    );
  }
}
