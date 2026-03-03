import 'timezone_resolver_stub.dart'
    if (dart.library.js_interop) 'timezone_resolver_web.dart'
    if (dart.library.io) 'timezone_resolver_native.dart';

abstract class TimezoneResolver {
  Future<String> resolveLocalTimeZoneId();
}

TimezoneResolver createTimezoneResolver() => createPlatformTimezoneResolver();
