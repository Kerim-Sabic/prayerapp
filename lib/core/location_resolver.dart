import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'app_types.dart';

abstract class LocationResolver {
  LocationSnapshot resolvePreset(CityPreset preset);
  Future<LocationSnapshot?> resolveLastKnownDevice({
    required CityPreset fallbackPreset,
    required String deviceTimeZoneId,
  });
  Future<LocationSnapshot> resolveCurrentDevice({
    required CityPreset fallbackPreset,
    required String deviceTimeZoneId,
    required bool highAccuracy,
  });
}

class GeolocatorLocationResolver implements LocationResolver {
  @override
  LocationSnapshot resolvePreset(CityPreset preset) {
    return LocationSnapshot(
      label: preset.city,
      detail: '${preset.region} / ${preset.timeZoneId}',
      latitude: preset.latitude,
      longitude: preset.longitude,
      timeZoneId: preset.timeZoneId,
      source: LocationSnapshotSource.preset,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<LocationSnapshot?> resolveLastKnownDevice({
    required CityPreset fallbackPreset,
    required String deviceTimeZoneId,
  }) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return null;
    }

    final permission = await _ensurePermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getLastKnownPosition();
    if (position == null) {
      return null;
    }

    return _snapshotFromPosition(
      position: position,
      source: LocationSnapshotSource.lastKnownDevice,
      timeZoneId: deviceTimeZoneId,
    );
  }

  @override
  Future<LocationSnapshot> resolveCurrentDevice({
    required CityPreset fallbackPreset,
    required String deviceTimeZoneId,
    required bool highAccuracy,
  }) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw StateError('Location services are disabled. Choose a preset city in Settings.');
    }

    final permission = await _ensurePermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError('Location permission was denied. Choose a preset city in Settings.');
    }

    final accuracy = highAccuracy ? LocationAccuracy.bestForNavigation : LocationAccuracy.medium;
    final settings = LocationSettings(
      accuracy: accuracy,
      timeLimit: Duration(seconds: highAccuracy ? 14 : 8),
    );

    final position = await Geolocator.getCurrentPosition(locationSettings: settings);
    return _snapshotFromPosition(
      position: position,
      source: LocationSnapshotSource.freshDevice,
      timeZoneId: deviceTimeZoneId,
    );
  }

  Future<LocationPermission> _ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }

  Future<LocationSnapshot> _snapshotFromPosition({
    required Position position,
    required LocationSnapshotSource source,
    required String timeZoneId,
  }) async {
    final label = await _reverseGeocode(position.latitude, position.longitude);
    final accuracy = position.accuracy.isFinite ? position.accuracy : null;
    final detailParts = <String>[
      '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
      timeZoneId,
      if (accuracy != null) '${accuracy.round()} m',
    ];

    return LocationSnapshot(
      label: label,
      detail: detailParts.join(' / '),
      latitude: position.latitude,
      longitude: position.longitude,
      timeZoneId: timeZoneId,
      source: source,
      timestamp: position.timestamp,
      accuracyMeters: accuracy,
    );
  }

  Future<String> _reverseGeocode(double latitude, double longitude) async {
    if (kIsWeb) {
      return 'Current location';
    }
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) {
        return 'Current location';
      }
      final place = placemarks.first;
      final locality = place.locality?.trim();
      final subLocality = place.subLocality?.trim();
      final country = place.country?.trim();
      final pieces = <String>[
        if (subLocality != null && subLocality.isNotEmpty) subLocality,
        if (locality != null && locality.isNotEmpty) locality,
        if (country != null && country.isNotEmpty) country,
      ];
      return pieces.isEmpty ? 'Current location' : pieces.join(', ');
    } catch (_) {
      return 'Current location';
    }
  }
}
