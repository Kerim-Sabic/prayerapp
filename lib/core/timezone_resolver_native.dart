import 'package:flutter_timezone/flutter_timezone.dart';

import 'timezone_resolver.dart';

class _NativeTimezoneResolver implements TimezoneResolver {
  @override
  Future<String> resolveLocalTimeZoneId() async {
    final info = await FlutterTimezone.getLocalTimezone();
    return info.identifier;
  }
}

TimezoneResolver createPlatformTimezoneResolver() => _NativeTimezoneResolver();
