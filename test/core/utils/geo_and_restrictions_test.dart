import 'package:flutter_test/flutter_test.dart';
import 'package:yofreelancer/core/utils/geo_utils.dart';
import 'package:yofreelancer/features/legal/domain/privacy_notices.dart';

void main() {
  group('GeoUtils — Radar municipal y restricción de fechas pasadas', () {
    test('Calcula distancia Haversine y filtra tareas de otros estados', () {
      // Centro de CDMX (Zócalo) -> Guadalajara (~460 km)
      final distCdmxGdl = GeoUtils.distanceKm(19.4326, -99.1332, 20.6597, -103.3496);
      expect(distCdmxGdl, greaterThan(450));
      expect(distCdmxGdl <= 10.0, isFalse);

      // Mismo municipio (ej. Colonia Roma a Condesa ~1.5 km)
      final distLocal = GeoUtils.distanceKm(19.4194, -99.1626, 19.4115, -99.1743);
      expect(distLocal, lessThan(3.0));
      expect(distLocal <= 10.0, isTrue);
      expect(GeoUtils.formatDistance(0.35), '350 m');
      expect(GeoUtils.formatDistance(4.2), '4.2 km');
    });

    test('Rechaza agendar tareas para ayer o fechas/horas anteriores a ahora', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final errYesterday = GeoUtils.validateFutureSchedule(yesterday);
      expect(errYesterday, isNotNull);

      final twoHoursAgo = DateTime.now().subtract(const Duration(hours: 2));
      final errPastHour = GeoUtils.validateFutureSchedule(twoHoursAgo);
      expect(errPastHour, isNotNull);

      final tomorrow = DateTime.now().add(const Duration(days: 1, hours: 2));
      final errFuture = GeoUtils.validateFutureSchedule(tomorrow);
      expect(errFuture, isNull);
    });
  });

  group('Avisos de Privacidad LFPDPPP', () {
    test('Provee aviso integral y avisos específicos por servicio', () {
      expect(PrivacyNotices.integralClauses, isNotEmpty);
      for (final scope in PrivacyScope.values) {
        final summary = PrivacyNotices.summaryForScope(scope);
        expect(summary, isNotEmpty);
      }
    });
  });
}
