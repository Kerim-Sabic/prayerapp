@JS('Intl.DateTimeFormat')
library;

import 'dart:js_interop';

import 'timezone_resolver.dart';

@JS()
extension type _DateTimeFormat._(JSObject _) implements JSObject {
  external factory _DateTimeFormat();
  external _ResolvedOptions resolvedOptions();
}

@JS()
extension type _ResolvedOptions._(JSObject _) implements JSObject {
  external JSString? get timeZone;
}

class _WebTimezoneResolver implements TimezoneResolver {
  @override
  Future<String> resolveLocalTimeZoneId() async {
    try {
      final identifier = _DateTimeFormat().resolvedOptions().timeZone?.toDart;
      if (identifier != null && identifier.isNotEmpty) {
        return identifier;
      }
    } catch (_) {
      // Fall through to UTC if the browser API is unavailable.
    }
    return 'UTC';
  }
}

TimezoneResolver createPlatformTimezoneResolver() => _WebTimezoneResolver();
