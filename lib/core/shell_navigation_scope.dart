import 'package:flutter/widgets.dart';

class ShellNavigationScope extends InheritedWidget {
  const ShellNavigationScope({
    required this.selectedIndex,
    required this.onSelected,
    required super.child,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static ShellNavigationScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShellNavigationScope>();
  }

  static ShellNavigationScope of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'ShellNavigationScope is not available in this context.');
    return scope!;
  }

  void goTo(int index) => onSelected(index);

  @override
  bool updateShouldNotify(covariant ShellNavigationScope oldWidget) {
    return selectedIndex != oldWidget.selectedIndex || onSelected != oldWidget.onSelected;
  }
}
