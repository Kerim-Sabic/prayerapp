import 'timezone_resolver.dart';

class _StubTimezoneResolver implements TimezoneResolver {
  @override
  Future<String> resolveLocalTimeZoneId() async => 'UTC';
}

TimezoneResolver createPlatformTimezoneResolver() => _StubTimezoneResolver();
