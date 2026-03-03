import 'dart:async';
import 'dart:math' as math;

import 'package:compassx/compassx.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../widgets/prayer_ui.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  StreamSubscription<CompassXEvent>? _compassSubscription;

  CompassXEvent? _compassEvent;
  String? _sensorError;
  double _displayHeading = 0;

  bool get _supportsSensorMode {
    if (kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppController>().refreshLocationForQibla();
      }
    });
    unawaited(_prepareCompass());
  }

  Future<void> _prepareCompass() async {
    if (!_supportsSensorMode) {
      return;
    }

    await _lockPortraitOrientations();
    await _requestHeadingPermissionIfNeeded();

    _compassSubscription = CompassX.events.listen(
      (event) {
        final unwrapped = _unwrapHeading(_displayHeading, event.heading);
        final smoothed = _displayHeading == 0 ? unwrapped : _displayHeading + (unwrapped - _displayHeading) * 0.18;
        if (!mounted) {
          return;
        }
        setState(() {
          _compassEvent = event;
          _sensorError = null;
          _displayHeading = smoothed;
        });
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!mounted) {
          return;
        }
        setState(() {
          _sensorError = '$error';
        });
      },
    );
  }

  Future<void> _requestHeadingPermissionIfNeeded() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
  }

  Future<void> _lockPortraitOrientations() async {
    await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  Future<void> _restoreOrientations() async {
    await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    if (_supportsSensorMode) {
      unawaited(_restoreOrientations());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final direction = controller.qiblaDirection;
    final location = controller.resolvedLocation;
    final scheme = Theme.of(context).colorScheme;
    final sensorExpected = controller.platformReadiness.compassSensorSupported;
    final sensorLive = sensorExpected && _compassEvent != null && _sensorError == null;
    final accuracyLabel = _accuracyLabel(_compassEvent);
    final relativeTurn = direction == null
        ? null
        : _normalizeDelta(direction - (sensorLive ? _displayHeading : 0));

    return ListView(
      padding: PrayerLayout.pagePadding(context),
      children: <Widget>[
        PrayerPageBody(
          children: <Widget>[
            Reveal(
              child: PrayerPageHeader(
                eyebrow: 'Qibla compass',
                title: 'A live directional tool instead of a static bearing card',
                subtitle:
                    'On phones, the dial uses device heading data and calibration signals. On desktop and web, the underlying Qibla bearing still remains visible and precise.',
                trailing: PrayerBadge(
                  label: sensorLive
                      ? 'Sensor live'
                      : sensorExpected
                          ? 'Bearing fallback'
                          : 'Static bearing',
                  icon: sensorLive ? Icons.sensors_rounded : Icons.explore_rounded,
                ),
              ),
            ),
            const SizedBox(height: 22),
            if (_compassEvent?.shouldCalibrate == true) ...<Widget>[
              Reveal(
                delay: const Duration(milliseconds: 70),
                child: PrayerPanel(
                  gradient: LinearGradient(
                    colors: <Color>[
                      scheme.tertiaryContainer.withValues(alpha: 0.82),
                      scheme.surface.withValues(alpha: 0.88),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.sync_alt_rounded, color: scheme.onTertiaryContainer),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Calibration needed', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              'Move the phone in a figure-eight pattern and step away from metal surfaces to improve heading confidence.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            Reveal(
              delay: const Duration(milliseconds: 90),
              child: PrayerPanel(
                accent: scheme.primary,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    scheme.surface.withValues(alpha: 0.88),
                    scheme.primaryContainer.withValues(alpha: 0.78),
                    scheme.secondaryContainer.withValues(alpha: 0.7),
                  ],
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 900;
                    final dial = SizedBox(
                      width: compact ? double.infinity : 380,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _QiblaDial(
                          direction: direction,
                          heading: sensorLive ? _displayHeading : null,
                          sensorLive: sensorLive,
                          relativeTurn: relativeTurn,
                        ),
                      ),
                    );

                    final details = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: <Widget>[
                            PrayerBadge(
                              label: direction == null
                                  ? 'Unavailable'
                                  : '${direction.toStringAsFixed(1)} deg',
                              icon: Icons.explore_rounded,
                            ),
                            PrayerBadge(
                              label: controller.qiblaCompassPoint,
                              icon: Icons.navigation_rounded,
                              tint: scheme.secondaryContainer,
                            ),
                            PrayerBadge(
                              label: accuracyLabel,
                              icon: Icons.tune_rounded,
                              tint: scheme.primaryContainer,
                            ),
                            if (location != null)
                              PrayerBadge(
                                label: location.label,
                                icon: Icons.place_rounded,
                                tint: scheme.surface,
                              ),
                            if (location != null)
                              PrayerBadge(
                                label: '${location.sourceLabel} / ${location.freshnessLabel}',
                                icon: Icons.gps_fixed_rounded,
                                tint: scheme.tertiaryContainer,
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text('Direction', style: Theme.of(context).textTheme.labelMedium),
                        const SizedBox(height: 8),
                        Text(
                          direction == null
                              ? 'Location needed'
                              : sensorLive
                                  ? _turnInstruction(relativeTurn!)
                                  : controller.qiblaCompassPoint,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          sensorLive
                              ? 'Hold the phone upright and rotate until the Qibla marker reaches the top guide.'
                              : 'The dial is showing the exact Qibla bearing from your current prayer location.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: <Widget>[
                            FilledButton.tonalIcon(
                              onPressed: controller.refreshLocationForQibla,
                              icon: const Icon(Icons.my_location_rounded),
                              label: const Text('Refresh high accuracy'),
                            ),
                            if (!sensorLive)
                              const PrayerBadge(
                                label: 'Fallback mode',
                                icon: Icons.explore_rounded,
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            color: scheme.surface.withValues(alpha: 0.72),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _InfoLine(
                                label: 'Compass mode',
                                value: sensorLive
                                    ? 'Real-time heading'
                                    : sensorExpected
                                        ? 'Bearing fallback'
                                        : 'Static bearing',
                              ),
                              _InfoLine(
                                label: 'Sensor accuracy',
                                value: accuracyLabel,
                              ),
                              _InfoLine(
                                label: 'Heading',
                                value: sensorLive
                                    ? '${(_displayHeading % 360).toStringAsFixed(1)} deg'
                                    : 'Unavailable',
                              ),
                              _InfoLine(
                                label: 'Location',
                                value: location?.detail ?? 'Set a location in settings.',
                              ),
                              _InfoLine(
                                label: 'Freshness',
                                value: location == null
                                    ? 'Unavailable'
                                    : '${location.freshnessLabel} / ${location.sourceLabel}',
                              ),
                            ],
                          ),
                        ),
                      ],
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          details,
                          const SizedBox(height: 22),
                          dial,
                        ],
                      );
                    }

                    return Row(
                      children: <Widget>[
                        Expanded(child: details),
                        const SizedBox(width: 24),
                        dial,
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            Reveal(
              delay: const Duration(milliseconds: 160),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cards = <Widget>[
                    _QiblaNoteCard(
                      title: 'Sensor layer',
                      body: sensorLive
                          ? 'Heading updates are live. On Android, location permission improves true-north quality.'
                          : controller.platformReadiness.compassDetail,
                    ),
                    _QiblaNoteCard(
                      title: 'Calibration',
                      body: _compassEvent?.shouldCalibrate == true
                          ? 'Calibration is currently needed. Use a figure-eight motion and keep distance from cases, desks, and cables.'
                          : 'When the phone is stable and away from metal objects, heading confidence becomes much cleaner.',
                    ),
                    _QiblaNoteCard(
                      title: 'Cross-device',
                      body: 'Phones get the premium live compass. Tablets, desktop, and web still get a correct Qibla bearing and directional guidance.',
                    ),
                    if (location?.fallbackReason != null)
                      _QiblaNoteCard(
                        title: 'Location fallback',
                        body: location!.fallbackReason!,
                      ),
                  ];

                  if (constraints.maxWidth < 900) {
                    return Column(
                      children: cards
                          .map((card) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: card,
                              ))
                          .toList(),
                    );
                  }

                  return Row(
                    children: <Widget>[
                      for (var i = 0; i < cards.length; i++) ...<Widget>[
                        Expanded(child: cards[i]),
                        if (i != cards.length - 1) const SizedBox(width: 12),
                      ],
                    ],
                  );
                },
              ),
            ),
            if (_sensorError != null) ...<Widget>[
              const SizedBox(height: 18),
              Reveal(
                delay: const Duration(milliseconds: 220),
                child: PrayerPanel(
                  child: Text(
                    _sensorError!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  static double _unwrapHeading(double current, double next) {
    final normalizedCurrent = current % 360;
    final delta = _normalizeDelta(next - normalizedCurrent);
    return current + delta;
  }

  static double _normalizeDelta(double value) {
    return ((value + 540) % 360) - 180;
  }

  static String _turnInstruction(double delta) {
    final amount = delta.abs().round();
    if (amount <= 5) {
      return 'Aligned';
    }
    return delta > 0 ? 'Turn right $amount deg' : 'Turn left $amount deg';
  }

  static String _accuracyLabel(CompassXEvent? event) {
    if (event == null) {
      return 'Unavailable';
    }
    if (event.accuracy < 0) {
      return 'Unknown';
    }
    if (event.accuracy <= 8) {
      return 'High';
    }
    if (event.accuracy <= 18) {
      return 'Good';
    }
    return 'Low';
  }
}

class _QiblaDial extends StatelessWidget {
  const _QiblaDial({
    required this.direction,
    required this.heading,
    required this.sensorLive,
    required this.relativeTurn,
  });

  final double? direction;
  final double? heading;
  final bool sensorLive;
  final double? relativeTurn;

  @override
  Widget build(BuildContext context) {
    final aligned = sensorLive && relativeTurn != null && relativeTurn!.abs() <= 5;

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Positioned.fill(
          child: CustomPaint(
            painter: _QiblaDialPainter(
              direction: direction,
              heading: heading,
              sensorLive: sensorLive,
              scheme: Theme.of(context).colorScheme,
            ),
          ),
        ),
        Container(
          width: 118,
          height: 118,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: <Color>[
                Theme.of(context).colorScheme.primaryContainer,
                Theme.of(context).colorScheme.secondaryContainer,
              ],
            ),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                aligned ? Icons.check_circle_rounded : Icons.crop_square_rounded,
                size: 30,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
              const SizedBox(height: 6),
              Text(
                aligned ? 'Aligned' : 'Kaaba',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QiblaDialPainter extends CustomPainter {
  const _QiblaDialPainter({
    required this.direction,
    required this.heading,
    required this.sensorLive,
    required this.scheme,
  });

  final double? direction;
  final double? heading;
  final bool sensorLive;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = scheme.outlineVariant,
    );
    canvas.drawCircle(
      center,
      radius - 24,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..color = scheme.surface.withValues(alpha: 0.78),
    );

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: <Color>[
          scheme.primary.withValues(alpha: 0.12),
          scheme.primary,
          scheme.secondary,
          scheme.primary.withValues(alpha: 0.12),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius - 24));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 24),
      -math.pi / 2,
      math.pi * 1.2,
      false,
      arcPaint,
    );

    final currentHeading = heading ?? 0;
    for (var angle = 0; angle < 360; angle += 10) {
      final major = angle % 30 == 0;
      final theta = _radians(angle - currentHeading - 90);
      final outerPoint = Offset(center.dx + math.cos(theta) * radius, center.dy + math.sin(theta) * radius);
      final innerRadius = radius - (major ? 20 : 12);
      final innerPoint = Offset(
        center.dx + math.cos(theta) * innerRadius,
        center.dy + math.sin(theta) * innerRadius,
      );
      canvas.drawLine(
        innerPoint,
        outerPoint,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2
          ..color = scheme.outline.withValues(alpha: 0.8),
      );
    }

    if (direction != null) {
      final qiblaTheta = _radians(direction! - currentHeading - 90);
      final tip = Offset(
        center.dx + math.cos(qiblaTheta) * (radius - 34),
        center.dy + math.sin(qiblaTheta) * (radius - 34),
      );
      final left = Offset(
        center.dx + math.cos(qiblaTheta + math.pi * 0.57) * 36,
        center.dy + math.sin(qiblaTheta + math.pi * 0.57) * 36,
      );
      final right = Offset(
        center.dx + math.cos(qiblaTheta - math.pi * 0.57) * 36,
        center.dy + math.sin(qiblaTheta - math.pi * 0.57) * 36,
      );

      final pointer = Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(center.dx, center.dy)
        ..lineTo(right.dx, right.dy)
        ..close();

      canvas.drawPath(
        pointer,
        Paint()
          ..style = PaintingStyle.fill
          ..color = scheme.primary,
      );
    }

    if (sensorLive) {
      final northTheta = _radians(-currentHeading - 90);
      final north = Offset(
        center.dx + math.cos(northTheta) * (radius - 10),
        center.dy + math.sin(northTheta) * (radius - 10),
      );
      canvas.drawCircle(
        north,
        8,
        Paint()..color = scheme.secondary,
      );
    }

    final guidePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..color = scheme.tertiary;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 4),
      -math.pi / 2 - 0.12,
      0.24,
      false,
      guidePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _QiblaDialPainter oldDelegate) {
    return oldDelegate.direction != direction ||
        oldDelegate.heading != heading ||
        oldDelegate.sensorLive != sensorLive ||
        oldDelegate.scheme != scheme;
  }

  double _radians(double degrees) => degrees * math.pi / 180;
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 112,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _QiblaNoteCard extends StatelessWidget {
  const _QiblaNoteCard({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return PrayerPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
