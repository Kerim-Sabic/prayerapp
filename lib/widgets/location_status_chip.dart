import 'package:flutter/material.dart';

import '../core/app_types.dart';
import 'prayer_ui.dart';

class LocationStatusChip extends StatelessWidget {
  const LocationStatusChip({
    required this.location,
    super.key,
  });

  final LocationSnapshot? location;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (location == null) {
      return PrayerBadge(
        label: 'Location pending',
        icon: Icons.place_rounded,
        tint: scheme.surface,
      );
    }

    final sourceTint = switch (location!.source) {
      LocationSnapshotSource.freshDevice => scheme.primaryContainer,
      LocationSnapshotSource.lastKnownDevice => scheme.secondaryContainer,
      LocationSnapshotSource.preset => scheme.tertiaryContainer,
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        PrayerBadge(
          label: location!.label,
          icon: Icons.place_rounded,
        ),
        PrayerBadge(
          label: '${location!.sourceLabel} / ${location!.freshnessLabel}',
          icon: Icons.gps_fixed_rounded,
          tint: sourceTint,
        ),
        if (location!.fallbackReason != null)
          PrayerBadge(
            label: 'Fallback active',
            icon: Icons.info_outline_rounded,
            tint: scheme.tertiaryContainer,
          ),
      ],
    );
  }
}
