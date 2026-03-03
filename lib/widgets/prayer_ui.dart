import 'dart:ui';

import 'package:flutter/material.dart';

enum PrayerWindowClass {
  compact,
  medium,
  expanded,
}

abstract final class PrayerLayout {
  static PrayerWindowClass classForWidth(double width) {
    if (width >= 1180) {
      return PrayerWindowClass.expanded;
    }
    if (width >= 760) {
      return PrayerWindowClass.medium;
    }
    return PrayerWindowClass.compact;
  }

  static EdgeInsets pagePadding(
    BuildContext context, {
    double compactBottom = 248,
    double mediumBottom = 36,
    double expandedBottom = 36,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    return switch (classForWidth(width)) {
      PrayerWindowClass.compact => EdgeInsets.fromLTRB(20, 24, 20, compactBottom),
      PrayerWindowClass.medium => EdgeInsets.fromLTRB(28, 28, 28, mediumBottom),
      PrayerWindowClass.expanded => EdgeInsets.fromLTRB(36, 32, 36, expandedBottom),
    };
  }

  static int columnsForWidth(
    double width, {
    int compact = 1,
    int medium = 2,
    int expanded = 3,
  }) {
    return switch (classForWidth(width)) {
      PrayerWindowClass.compact => compact,
      PrayerWindowClass.medium => medium,
      PrayerWindowClass.expanded => expanded,
    };
  }
}

class PrayerPageBody extends StatelessWidget {
  const PrayerPageBody({
    required this.children,
    super.key,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class PrayerPageHeader extends StatelessWidget {
  const PrayerPageHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.trailing,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 860;
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(eyebrow.toUpperCase(), style: textTheme.labelMedium),
            const SizedBox(height: 10),
            Text(title, style: textTheme.displaySmall),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Text(subtitle, style: textTheme.bodyLarge),
            ),
          ],
        );

        if (trailing == null) {
          return content;
        }

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              content,
              const SizedBox(height: 16),
              trailing!,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: content),
            const SizedBox(width: 16),
            trailing!,
          ],
        );
      },
    );
  }
}

class PrayerPanel extends StatelessWidget {
  const PrayerPanel({
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.accent,
    this.gradient,
    this.blur = 16,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? accent;
  final Gradient? gradient;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient ??
                LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    scheme.surface.withValues(alpha: 0.92),
                    scheme.surface.withValues(alpha: 0.76),
                  ],
                ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: (accent ?? scheme.outlineVariant).withValues(alpha: 0.55),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: scheme.shadow.withValues(alpha: 0.12),
                blurRadius: 36,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

class Reveal extends StatefulWidget {
  const Reveal({
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.04),
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Offset offset;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _visible = true);
        }
      });
      return;
    }

    Future<void>.delayed(widget.delay, () {
      if (mounted) {
        setState(() => _visible = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duration = disableAnimations ? Duration.zero : const Duration(milliseconds: 500);
    return AnimatedSlide(
      duration: duration,
      curve: Curves.easeOutCubic,
      offset: _visible ? Offset.zero : widget.offset,
      child: AnimatedOpacity(
        duration: duration,
        curve: Curves.easeOut,
        opacity: _visible ? 1 : 0,
        child: widget.child,
      ),
    );
  }
}

class PrayerBadge extends StatelessWidget {
  const PrayerBadge({
    required this.label,
    this.icon,
    this.tint,
    super.key,
  });

  final String label;
  final IconData? icon;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = tint ?? scheme.primaryContainer;
    final onBase = ThemeData.estimateBrightnessForColor(base) == Brightness.dark
        ? Colors.white
        : scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: base.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: base.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: onBase),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: onBase),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
        ...?trailing == null ? null : <Widget>[trailing!],
      ],
    );
  }
}
