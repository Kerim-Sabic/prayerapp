import 'package:flutter/material.dart';

import '../core/app_types.dart';
import '../core/prayer_reminder_scheduler.dart';
import 'prayer_ui.dart';

class PrayerReminderEditor extends StatelessWidget {
  const PrayerReminderEditor({
    required this.settings,
    required this.permissionSnapshot,
    required this.platformReadiness,
    required this.onEnableAllChanged,
    required this.onPrayerEnabledChanged,
    required this.onPrayerOffsetChanged,
    required this.onSnoozeChanged,
    super.key,
  });

  final AppSettings settings;
  final ReminderPermissionSnapshot permissionSnapshot;
  final PlatformReadiness platformReadiness;
  final ValueChanged<bool> onEnableAllChanged;
  final void Function(String prayerKey, bool value) onPrayerEnabledChanged;
  final void Function(String prayerKey, int value) onPrayerOffsetChanged;
  final ValueChanged<int> onSnoozeChanged;

  @override
  Widget build(BuildContext context) {
    final supported = permissionSnapshot.supported;
    return PrayerPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Prayer reminders', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(permissionSnapshot.detail, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              PrayerBadge(
                label: supported ? 'Local scheduling supported' : 'Unsupported here',
                icon: supported ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                tint: supported
                    ? Theme.of(context).colorScheme.secondaryContainer
                    : Theme.of(context).colorScheme.tertiaryContainer,
              ),
              PrayerBadge(
                label: permissionSnapshot.notificationsGranted ? 'Notifications granted' : 'Notifications blocked',
                icon: permissionSnapshot.notificationsGranted
                    ? Icons.check_circle_rounded
                    : Icons.block_rounded,
              ),
              if (platformReadiness.exactAlarmControlSupported)
                PrayerBadge(
                  label: permissionSnapshot.exactAlarmsGranted ? 'Exact alarms ready' : 'Exact alarms blocked',
                  icon: permissionSnapshot.exactAlarmsGranted
                      ? Icons.alarm_on_rounded
                      : Icons.alarm_off_rounded,
                  tint: permissionSnapshot.exactAlarmsGranted
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.tertiaryContainer,
                ),
            ],
          ),
          const SizedBox(height: 16),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: settings.notificationsEnabled,
            title: const Text('Enable local prayer reminders'),
            subtitle: const Text('Device-scheduled reminders with exact-time support when available.'),
            onChanged: supported ? onEnableAllChanged : null,
          ),
          const Divider(height: 28),
          ...supportedReminderPrayers.map((prayer) {
            final key = prayerKey(prayer);
            final config = settings.perPrayerReminderConfig[key] ?? PrayerReminderConfig.defaults;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.6),
                  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(prayerLabelFromKey(key), style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            config.offsetMinutes == 0
                                ? 'At prayer time'
                                : '${config.offsetMinutes} min before',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: config.enabled,
                      onChanged: supported ? (value) => onPrayerEnabledChanged(key, value) : null,
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<int>(
                      value: config.offsetMinutes,
                      items: allowedReminderOffsets
                          .map(
                            (offset) => DropdownMenuItem<int>(
                              value: offset,
                              child: Text(offset == 0 ? 'At time' : '$offset min'),
                            ),
                          )
                          .toList(),
                      onChanged: supported && config.enabled
                          ? (value) {
                              if (value != null) {
                                onPrayerOffsetChanged(key, value);
                              }
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          SectionTitle(
            title: 'Snooze',
            subtitle: 'Used when the notification action is tapped.',
            trailing: DropdownButton<int>(
              value: settings.reminderDefaults.snoozeMinutes,
              items: allowedSnoozeMinutes
                  .map(
                    (minutes) => DropdownMenuItem<int>(
                      value: minutes,
                      child: Text('$minutes min'),
                    ),
                  )
                  .toList(),
              onChanged: supported
                  ? (value) {
                      if (value != null) {
                        onSnoozeChanged(value);
                      }
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
