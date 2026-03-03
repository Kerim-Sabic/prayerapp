import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../core/app_data.dart';
import '../core/app_types.dart';
import '../widgets/location_status_chip.dart';
import '../widgets/prayer_reminder_editor.dart';
import '../widgets/prayer_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final settings = controller.settings;

    return ListView(
      padding: PrayerLayout.pagePadding(context),
      children: <Widget>[
        PrayerPageBody(
          children: <Widget>[
            Reveal(
              child: PrayerPageHeader(
                eyebrow: 'Settings',
                title: 'Power is exposed without making the app feel like a control panel',
                subtitle:
                    'Prayer calculation, reminder timing, Quran journey defaults, location strategy, and motion remain adjustable with direct explanation.',
                trailing: LocationStatusChip(location: controller.resolvedLocation),
              ),
            ),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 1080;
                final blocks = <Widget>[
                  _SettingsBlock(
                    title: 'Location accuracy',
                    subtitle: 'Choose how aggressively the app refreshes device positioning.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SegmentedButton<AppLocationMode>(
                          showSelectedIcon: false,
                          segments: AppLocationMode.values
                              .map(
                                (mode) => ButtonSegment<AppLocationMode>(
                                  value: mode,
                                  label: Text(mode == AppLocationMode.device ? 'Device' : 'Preset'),
                                ),
                              )
                              .toList(),
                          selected: <AppLocationMode>{settings.locationMode},
                          onSelectionChanged: (selection) => controller.setLocationMode(selection.first),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<AppLocationAccuracyMode>(
                          initialValue: settings.locationAccuracyMode,
                          decoration: const InputDecoration(labelText: 'Accuracy strategy'),
                          items: AppLocationAccuracyMode.values
                              .map(
                                (mode) => DropdownMenuItem<AppLocationAccuracyMode>(
                                  value: mode,
                                  child: Text(mode.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.setLocationAccuracyMode(value);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        Text(
                          settings.locationAccuracyMode.subtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        if (settings.locationMode == AppLocationMode.preset)
                          DropdownButtonFormField<String>(
                            initialValue: settings.presetCityId,
                            decoration: const InputDecoration(labelText: 'Preset city'),
                            items: cityPresets
                                .map(
                                  (preset) => DropdownMenuItem<String>(
                                    value: preset.id,
                                    child: Text('${preset.city}, ${preset.region}'),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                controller.setPresetCity(value);
                              }
                            },
                          ),
                        const SizedBox(height: 14),
                        FilledButton.tonalIcon(
                          onPressed: controller.refreshAll,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Refresh location and prayer plan'),
                        ),
                      ],
                    ),
                  ),
                  _SettingsBlock(
                    title: 'Prayer calculation',
                    subtitle: 'Method, madhab, and high-latitude handling.',
                    child: Column(
                      children: <Widget>[
                        DropdownButtonFormField<AppCalculationMethod>(
                          initialValue: settings.calculationMethod,
                          decoration: const InputDecoration(labelText: 'Calculation method'),
                          items: AppCalculationMethod.values
                              .map(
                                (method) => DropdownMenuItem<AppCalculationMethod>(
                                  value: method,
                                  child: Text(method.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.setCalculationMethod(value);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        SegmentedButton<AppMadhab>(
                          showSelectedIcon: false,
                          segments: AppMadhab.values
                              .map(
                                (madhab) => ButtonSegment<AppMadhab>(
                                  value: madhab,
                                  label: Text(madhab == AppMadhab.shafi ? 'Shafi' : 'Hanafi'),
                                ),
                              )
                              .toList(),
                          selected: <AppMadhab>{settings.madhab},
                          onSelectionChanged: (selection) => controller.setMadhab(selection.first),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<AppHighLatitudeRule>(
                          initialValue: settings.highLatitudeRule,
                          decoration: const InputDecoration(labelText: 'High-latitude rule'),
                          items: AppHighLatitudeRule.values
                              .map(
                                (rule) => DropdownMenuItem<AppHighLatitudeRule>(
                                  value: rule,
                                  child: Text(rule.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.setHighLatitudeRule(value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  PrayerReminderEditor(
                    settings: settings,
                    permissionSnapshot: controller.notificationPermissions,
                    platformReadiness: controller.platformReadiness,
                    onEnableAllChanged: controller.setNotificationsEnabled,
                    onPrayerEnabledChanged: controller.setReminderEnabledForPrayer,
                    onPrayerOffsetChanged: controller.setReminderOffset,
                    onSnoozeChanged: controller.setReminderSnoozeMinutes,
                  ),
                  _SettingsBlock(
                    title: 'Capability status',
                    subtitle: 'Platform-specific behavior is surfaced directly instead of implied.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _CapabilityLine(
                          title: 'Notifications',
                          body: controller.platformReadiness.notificationDetail,
                        ),
                        const SizedBox(height: 14),
                        _CapabilityLine(
                          title: 'Exact timing',
                          body: controller.platformReadiness.exactAlarmDetail,
                        ),
                        const SizedBox(height: 14),
                        _CapabilityLine(
                          title: 'Qibla compass',
                          body: controller.platformReadiness.compassDetail,
                        ),
                        const SizedBox(height: 14),
                        _CapabilityLine(
                          title: 'Desktop install',
                          body: controller.platformReadiness.nativeDesktopDetail,
                        ),
                      ],
                    ),
                  ),
                  _SettingsBlock(
                    title: 'Quran journey',
                    subtitle: 'Reader defaults, translation, reciter, and reading cadence.',
                    child: Column(
                      children: <Widget>[
                        DropdownButtonFormField<AppTranslation>(
                          initialValue: settings.translation,
                          decoration: const InputDecoration(labelText: 'Translation'),
                          items: AppTranslation.values
                              .map(
                                (translation) => DropdownMenuItem<AppTranslation>(
                                  value: translation,
                                  child: Text(translation.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.setTranslation(value);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<AppReciter>(
                          initialValue: settings.reciter,
                          decoration: const InputDecoration(labelText: 'Reciter'),
                          items: AppReciter.values
                              .map(
                                (reciter) => DropdownMenuItem<AppReciter>(
                                  value: reciter,
                                  child: Text(reciter.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.setReciter(value);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<QuranViewMode>(
                          initialValue: settings.defaultQuranView,
                          decoration: const InputDecoration(labelText: 'Default Quran view'),
                          items: QuranViewMode.values
                              .map(
                                (mode) => DropdownMenuItem<QuranViewMode>(
                                  value: mode,
                                  child: Text(mode.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              controller.setDefaultQuranView(value);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'Daily page goal',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                            DropdownButton<int>(
                              value: settings.dailyPageGoal,
                              items: List<DropdownMenuItem<int>>.generate(
                                20,
                                (index) => DropdownMenuItem<int>(
                                  value: index + 1,
                                  child: Text('${index + 1} pages'),
                                ),
                              ),
                              onChanged: (value) {
                                if (value != null) {
                                  controller.setDailyPageGoal(value);
                                }
                              },
                            ),
                          ],
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: settings.autoFollowPlayback,
                          title: const Text('Auto-follow active ayah'),
                          subtitle: const Text('Keep the currently playing ayah in view while audio moves through the queue.'),
                          onChanged: controller.setAutoFollowPlayback,
                        ),
                      ],
                    ),
                  ),
                  _SettingsBlock(
                    title: 'Companion defaults',
                    subtitle: 'Choose which companion tool opens first.',
                    child: DropdownButtonFormField<CompanionSection>(
                      initialValue: settings.companionLastTab,
                      decoration: const InputDecoration(labelText: 'Default companion section'),
                      items: CompanionSection.values
                          .map(
                            (section) => DropdownMenuItem<CompanionSection>(
                              value: section,
                              child: Text(section.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.setCompanionSection(value);
                        }
                      },
                    ),
                  ),
                  _SettingsBlock(
                    title: 'Theme and motion',
                    subtitle: 'Tone down movement or switch visual mode without affecting content density.',
                    child: Column(
                      children: <Widget>[
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: settings.darkMode,
                          title: const Text('Use night theme'),
                          subtitle: const Text('Richer brass, jade, and clay accents for low light.'),
                          onChanged: controller.setDarkMode,
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: settings.motionReduced,
                          title: const Text('Reduce motion'),
                          subtitle: const Text('Cuts back transitional motion and keeps state shifts calmer.'),
                          onChanged: controller.setMotionReduced,
                        ),
                      ],
                    ),
                  ),
                  _GuidanceBlock(
                    title: 'Why location matters',
                    body:
                        'Prayer times and the Qibla bearing depend on the coordinates currently in use. The app shows whether those coordinates came from a fresh device fix, cached device fix, or preset city.',
                  ),
                  _GuidanceBlock(
                    title: 'Why exact alarms matter',
                    body:
                        'On Android, exact alarms affect whether reminders can fire at the intended minute. If the OS blocks them, the app surfaces that state directly instead of pretending reminders are active.',
                  ),
                  _GuidanceBlock(
                    title: 'Why compass calibration matters',
                    body:
                        'The Qibla target is geometric, but the phone heading still depends on local sensor quality. The Qibla screen exposes calibration state and falls back to a precise static bearing when needed.',
                  ),
                  _GuidanceBlock(
                    title: 'How Quran progress is tracked',
                    body:
                        'Quran journey progress is local-first. The app tracks pages touched per day, current streaks, best streaks, last page, and khatma pacing without requiring an account.',
                  ),
                ];

                if (!wide) {
                  return Column(
                    children: blocks
                        .map(
                          (block) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: block,
                          ),
                        )
                        .toList(),
                  );
                }

                final rows = <Widget>[];
                for (var index = 0; index < blocks.length; index += 2) {
                  final left = blocks[index];
                  final right = index + 1 < blocks.length ? blocks[index + 1] : const SizedBox();
                  rows.add(
                    Padding(
                      padding: EdgeInsets.only(bottom: index + 2 >= blocks.length ? 0 : 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(child: left),
                          const SizedBox(width: 14),
                          Expanded(child: right),
                        ],
                      ),
                    ),
                  );
                }
                return Column(children: rows);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsBlock extends StatelessWidget {
  const _SettingsBlock({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PrayerPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _GuidanceBlock extends StatelessWidget {
  const _GuidanceBlock({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return PrayerPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _CapabilityLine extends StatelessWidget {
  const _CapabilityLine({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(body, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
