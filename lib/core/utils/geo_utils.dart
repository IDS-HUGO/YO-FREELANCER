// ============================================================================
// YO-FREELANCER — UTILIDADES DE GEOLOCALIZACIÓN, HAVERSINE Y VALIDACIÓN HORARIA
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'dart:convert';
import 'dart:math' as math;
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class GeoLocationResult {
  final double latitude;
  final double longitude;
  final String formattedAddress;
  final String? municipality;
  final String? stateName;

  const GeoLocationResult({
    required this.latitude,
    required this.longitude,
    required this.formattedAddress,
    this.municipality,
    this.stateName,
  });
}

class GeoUtils {
  GeoUtils._();

  /// Calcula la distancia exacta en kilómetros entre dos coordenadas GPS (Fórmula de Haversine).
  static double distanceKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLng = _deg2rad(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(lat1)) *
            math.cos(_deg2rad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _deg2rad(double deg) => deg * (math.pi / 180.0);

  static String formatDistance(double km) {
    if (km < 1.0) {
      final meters = (km * 1000).round().clamp(50, 999);
      return '$meters m';
    }
    return '${km.toStringAsFixed(1)} km';
  }

  /// Valida estrictamente que una fecha/hora programada no sea de ayer ni
  /// anterior a la hora actual. Devuelve `null` si es válida, o el mensaje de error.
  static String? validateFutureSchedule(DateTime scheduledDateTime) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final scheduledDay = DateTime(
      scheduledDateTime.year,
      scheduledDateTime.month,
      scheduledDateTime.day,
    );

    if (scheduledDay.isBefore(todayStart)) {
      return 'No puedes agendar tareas ni servicios en fechas pasadas (ayer o días anteriores).';
    }

    if (!scheduledDateTime.isAfter(now.add(const Duration(minutes: 1)))) {
      return 'La hora seleccionada ya pasó. Elige una hora posterior a la hora actual.';
    }

    return null;
  }

  /// Obtiene la posición GPS actual del usuario y resuelve calle, municipio y estado.
  static Future<GeoLocationResult?> detectCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return await reverseGeocode(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  /// Convierte latitud y longitud a dirección legible (municipio, colonia, estado).
  static Future<GeoLocationResult> reverseGeocode(double lat, double lng) async {
    // 1. Intento nativo con paquete geocoding
    try {
      final placemarks = await geocoding.placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[
          if (p.thoroughfare != null && p.thoroughfare!.isNotEmpty) p.thoroughfare!,
          if (p.subThoroughfare != null && p.subThoroughfare!.isNotEmpty) p.subThoroughfare!,
          if (p.subLocality != null && p.subLocality!.isNotEmpty) p.subLocality!,
          if (p.locality != null && p.locality!.isNotEmpty) p.locality!,
          if (p.administrativeArea != null && p.administrativeArea!.isNotEmpty) p.administrativeArea!,
        ];
        if (parts.isNotEmpty) {
          return GeoLocationResult(
            latitude: lat,
            longitude: lng,
            formattedAddress: parts.join(', '),
            municipality: p.locality?.isNotEmpty == true ? p.locality : p.subAdministrativeArea,
            stateName: p.administrativeArea,
          );
        }
      }
    } catch (_) {
      // Fallback HTTP Nominatim (para Web / Desktop Linux)
    }

    // 2. Fallback HTTP OpenStreetMap Nominatim
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lng&accept-language=es',
      );
      final res = await http.get(
        uri,
        headers: {'User-Agent': 'YoFreelancerApp/1.0 (soporte@yofreelancer.com)'},
      ).timeout(const Duration(seconds: 6));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final addr = data['address'] as Map<String, dynamic>? ?? {};
        final municipality = (addr['city'] ??
            addr['town'] ??
            addr['municipality'] ??
            addr['county'] ??
            addr['village']) as String?;
        final stateName = addr['state'] as String?;
        final road = addr['road'] as String?;
        final suburb = (addr['suburb'] ?? addr['neighbourhood']) as String?;

        final shortParts = <String>[
          if (road != null) road,
          if (suburb != null) suburb,
          if (municipality != null) municipality,
          if (stateName != null) stateName,
        ];

        return GeoLocationResult(
          latitude: lat,
          longitude: lng,
          formattedAddress: shortParts.isNotEmpty
              ? shortParts.join(', ')
              : (data['display_name'] as String? ??
                  '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}'),
          municipality: municipality,
          stateName: stateName,
        );
      }
    } catch (_) {}

    return GeoLocationResult(
      latitude: lat,
      longitude: lng,
      formattedAddress: 'GPS: ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
    );
  }
}
