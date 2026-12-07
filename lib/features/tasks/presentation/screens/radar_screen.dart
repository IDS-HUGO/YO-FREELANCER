import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../legal/domain/privacy_notices.dart';
import '../../../legal/presentation/widgets/privacy_consent_sheet.dart';
import '../viewmodels/radar_viewmodel.dart';
import '../widgets/task_schedule_frame.dart';

class RadarScreen extends ConsumerStatefulWidget {
  const RadarScreen({super.key});
  @override
  ConsumerState<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends ConsumerState<RadarScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final MapController _mapCtrl = MapController();
  bool _showMap = true;

  static const _radiusOptions = <double>[2, 5, 10, 15, 25, 50];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initRadar());
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  double _zoomForRadius(double radiusKm) {
    // Ajuste automático de zoom según radio municipal elegido
    return (14.2 - math.log(radiusKm) / math.ln2).clamp(8.5, 15.0);
  }

  Future<void> _initRadar({bool forceGpsPrompt = false}) async {
    final user = ref.read(currentUserProvider);
    if (forceGpsPrompt) {
      final ok = await PrivacyConsentHelper.ensureAccepted(
        context,
        scope: PrivacyScope.geolocation,
      );
      if (!ok || !mounted) return;
    }

    final detected = await GeoUtils.detectCurrentLocation();
    double? lat = detected?.latitude ?? user?.latitude;
    double? lng = detected?.longitude ?? user?.longitude;
    String? label = detected != null
        ? [detected.municipality, detected.stateName].whereType<String>().join(', ')
        : (user?.city != null ? '${user!.city}, ${user.state ?? 'MX'}' : null);

    // Fallback inicial en caso de no tener GPS habilitado aún (centro México / CDMX ajustable tocando el mapa)
    if (lat == null || lng == null) {
      lat = 19.4326;
      lng = -99.1332;
      label = 'Toca el mapa o activa GPS para centrar tu municipio';
    }

    await ref.read(radarViewModelProvider.notifier).refreshRadar(
          lat: lat,
          lng: lng,
          locationLabel: (label != null && label.isNotEmpty) ? label : 'Tu zona actual',
          yoerId: user?.id,
        );

    if (mounted) {
      try {
        final r = ref.read(radarViewModelProvider).radiusKm;
        _mapCtrl.move(LatLng(lat, lng), _zoomForRadius(r));
      } catch (_) {}
    }
  }

  Future<void> _changeRadius(double newRadius) async {
    final user = ref.read(currentUserProvider);
    await ref.read(radarViewModelProvider.notifier).refreshRadar(
          radiusKm: newRadius,
          yoerId: user?.id,
        );
    final st = ref.read(radarViewModelProvider);
    if (st.hasLocation) {
      try {
        _mapCtrl.move(LatLng(st.userLat!, st.userLng!), _zoomForRadius(newRadius));
      } catch (_) {}
    }
  }

  Future<void> _onMapTap(TapPosition _, LatLng point) async {
    final user = ref.read(currentUserProvider);
    final geo = await GeoUtils.reverseGeocode(point.latitude, point.longitude);
    final label = [geo.municipality, geo.stateName].whereType<String>().join(', ');
    await ref.read(radarViewModelProvider.notifier).refreshRadar(
          lat: point.latitude,
          lng: point.longitude,
          locationLabel: label.isNotEmpty ? label : geo.formattedAddress,
          yoerId: user?.id,
        );
  }

  Future<void> _handleApplyTask(TaskRequestEntity task, String yoerId) async {
    if (task.clientId == yoerId) {
      showAppSnackBar(
        context,
        'No puedes postularte ni realizar una tarea publicada por ti mismo.',
        isError: true,
      );
      return;
    }
    final consent = await PrivacyConsentHelper.ensureAccepted(
      context,
      scope: PrivacyScope.serviceContract,
    );
    if (!consent || !mounted) return;

    await ref.read(radarViewModelProvider.notifier).applyToTaskRequest(task.id, yoerId);
  }

  Future<void> _handleApplyUrgent(UrgentTaskEntity task, String yoerId) async {
    if (task.clientId == yoerId) {
      showAppSnackBar(
        context,
        'No puedes postularte ni realizar una tarea urgente publicada por ti mismo.',
        isError: true,
      );
      return;
    }
    final consent = await PrivacyConsentHelper.ensureAccepted(
      context,
      scope: PrivacyScope.serviceContract,
    );
    if (!consent || !mounted) return;

    await ref.read(radarViewModelProvider.notifier).applyToUrgent(task.id, yoerId);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(radarViewModelProvider);
    final user = ref.watch(currentUserProvider);

    ref.listen(radarViewModelProvider, (prev, next) {
      if (next.successMessage != null && next.successMessage != prev?.successMessage) {
        showAppSnackBar(context, next.successMessage!);
        ref.read(radarViewModelProvider.notifier).clearMessages();
      }
      if (next.error != null && next.error != prev?.error) {
        showAppErrorDialog(context, message: next.error!);
        ref.read(radarViewModelProvider.notifier).clearMessages();
      }
    });

    final center = LatLng(state.userLat ?? 19.4326, state.userLng ?? -99.1332);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: const Text('Radar Municipal GPS'),
        actions: [
          IconButton(
            tooltip: _showMap ? 'Ocultar mapa' : 'Mostrar mapa radar',
            onPressed: () => setState(() => _showMap = !_showMap),
            icon: Icon(_showMap ? Icons.map_rounded : Icons.map_outlined),
          ),
          IconButton(
            tooltip: 'Centrar en mi ubicación GPS',
            onPressed: () => _initRadar(forceGpsPrompt: true),
            icon: const Icon(Icons.my_location_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: context.accentGreen,
          labelColor: context.accentGreen,
          unselectedLabelColor: context.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
          tabs: [
            Tab(text: 'Tareas Abiertas (${state.openTaskRequests.length})'),
            Tab(text: 'Urgentes (${state.urgentTasks.length})'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── PANEL DE CONTROL DE RANGO EN KM Y UBICACIÓN MUNICIPAL ──────
            Container(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
              decoration: BoxDecoration(
                color: context.surface,
                border: Border(bottom: BorderSide(color: context.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.radar_rounded, size: 18, color: context.accentGreen),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          state.locationLabel ?? 'Detectando municipio...',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Incluir en línea', style: TextStyle(fontSize: 11)),
                        selected: state.includeRemote,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        onSelected: (v) => ref.read(radarViewModelProvider.notifier).refreshRadar(
                              includeRemote: v,
                              yoerId: user?.id,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'RANGO:',
                        style: TextStyle(
                          color: context.accentGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 32,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _radiusOptions.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 6),
                            itemBuilder: (_, i) {
                              final km = _radiusOptions[i];
                              final selected = state.radiusKm == km;
                              return ChoiceChip(
                                label: Text('${km.toInt()} km'),
                                selected: selected,
                                showCheckmark: false,
                                visualDensity: VisualDensity.compact,
                                onSelected: (_) => _changeRadius(km),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── MAPA RADAR CON CÍRCULO DELIMITADO EN KILÓMETROS ───────────
            if (_showMap)
              SizedBox(
                height: 205,
                child: Stack(
                  children: [
                    FlutterMap(
                      mapController: _mapCtrl,
                      options: MapOptions(
                        initialCenter: center,
                        initialZoom: _zoomForRadius(state.radiusKm),
                        onTap: _onMapTap,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.yofreelancer.app',
                        ),
                        CircleLayer(
                          circles: [
                            CircleMarker(
                              point: center,
                              radius: state.radiusKm * 1000,
                              useRadiusInMeter: true,
                              color: AppTheme.brandGreen.withValues(alpha: 0.16),
                              borderColor: AppTheme.brandGreenDark,
                              borderStrokeWidth: 2.2,
                            ),
                          ],
                        ),
                        MarkerLayer(
                          markers: [
                            // Posición central del YOER
                            Marker(
                              point: center,
                              width: 42,
                              height: 42,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppTheme.brandGreenDark,
                                  border: Border.all(color: Colors.white, width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.person_pin_circle_rounded, color: Colors.white, size: 22),
                              ),
                            ),
                            // Pines de tareas abiertas dentro del rango
                            for (final t in state.openTaskRequests.where((e) => e.hasCoordinates))
                              Marker(
                                point: LatLng(t.latitude!, t.longitude!),
                                width: 40,
                                height: 40,
                                child: GestureDetector(
                                  onTap: () => showAppSnackBar(
                                    context,
                                    '${t.title} · \$${t.budget.toStringAsFixed(0)} (${t.distanceKm != null ? GeoUtils.formatDistance(t.distanceKm!) : ''})',
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: t.clientId == user?.id
                                          ? Colors.grey.shade700
                                          : AppTheme.brandOrangeAccent,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(t.category.emoji, style: const TextStyle(fontSize: 16)),
                                  ),
                                ),
                              ),
                            // Pines de tareas urgentes dentro del rango
                            for (final u in state.urgentTasks.where((e) => e.latitude != null && e.longitude != null))
                              Marker(
                                point: LatLng(u.latitude!, u.longitude!),
                                width: 40,
                                height: 40,
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppTheme.alertRed,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: const Icon(Icons.flash_on_rounded, color: Colors.white, size: 20),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    Positioned(
                      bottom: 8,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: AppRadius.pillR,
                        ),
                        child: Text(
                          'Radio activo: ${state.radiusKm.toInt()} km a la redonda · Toca el mapa para mover centro',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ── LISTADO DE TAREAS FILTRADAS POR RANGO ─────────────────────
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: _tab,
                      children: [
                        _openTaskList(state, user?.id),
                        _urgentList(state, user?.id),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _openTaskList(RadarState state, String? yoerId) {
    if (state.openTaskRequests.isEmpty) {
      return _EmptyRadar(
        text: 'No hay tareas abiertas en un radio de ${state.radiusKm.toInt()} km.',
        subtitle: 'Amplía el rango en kilómetros arriba si deseas explorar municipios vecinos.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.xl),
      itemCount: state.openTaskRequests.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, i) {
        final t = state.openTaskRequests[i];
        final applied = state.hasAppliedToTaskRequest(t.id);
        final isOwnTask = yoerId != null && t.clientId == yoerId;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${t.category.emoji} ${t.category.displayName}',
                      style: TextStyle(
                        color: context.accentGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: context.cardInner,
                        borderRadius: AppRadius.pillR,
                      ),
                      child: Text(
                        t.mode.displayName,
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '\$${t.budget.toStringAsFixed(0)} ${t.currency}',
                      style: TextStyle(
                        color: context.accentGreen,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(t.title, style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  t.description,
                  style: context.textTheme.bodySmall?.copyWith(color: context.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (t.clientName != null) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => context.push(AppRoutes.publicProfilePath(t.clientId)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_outline_rounded, size: 15, color: context.accentGreen),
                        const SizedBox(width: 4),
                        Text(
                          'Cliente: ${t.clientName} (Ver perfil / YoFan →)',
                          style: TextStyle(
                            color: context.accentGreen,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                TaskScheduleFrame(task: t, compact: true),
                const SizedBox(height: AppSpacing.md),

                if (isOwnTask)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: context.cardInner,
                      borderRadius: AppRadius.mdR,
                      border: Border.all(color: context.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.lock_outline_rounded, size: 16, color: context.textSecondary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Tu propia tarea — No puedes realizarla tú mismo',
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: applied || yoerId == null
                          ? null
                          : () => _handleApplyTask(t, yoerId),
                      child: Text(applied ? 'Ya te postulaste ✓' : 'Postularme a esta tarea'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _urgentList(RadarState state, String? yoerId) {
    if (state.urgentTasks.isEmpty) {
      return _EmptyRadar(
        text: 'Sin tareas urgentes en un radio de ${state.radiusKm.toInt()} km.',
        subtitle: 'Te avisaremos en cuanto surja una emergencia cerca de tu municipio.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.xl),
      itemCount: state.urgentTasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, i) {
        final t = state.urgentTasks[i];
        final applied = state.hasAppliedToUrgent(t.id);
        final isOwnTask = yoerId != null && t.clientId == yoerId;

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.xlR,
            side: BorderSide(color: context.accentOrange.withValues(alpha: 0.45), width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.flash_on_rounded, color: context.accentOrange, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${t.category.emoji} ${t.category.displayName} · URGENTE',
                      style: TextStyle(
                        color: context.accentOrange,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    if (t.distanceKm != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: context.accentGreenBg,
                          borderRadius: AppRadius.pillR,
                        ),
                        child: Text(
                          '📍 ${GeoUtils.formatDistance(t.distanceKm!)}',
                          style: TextStyle(
                            color: context.accentGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(t.title, style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  t.description,
                  style: context.textTheme.bodySmall?.copyWith(color: context.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (t.address != null && t.address!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.place_outlined, size: 15, color: context.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          t.address!,
                          style: context.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    if (t.maxPrice != null)
                      Text(
                        'Hasta \$${t.maxPrice!.toStringAsFixed(0)} MXN',
                        style: TextStyle(
                          color: context.accentGreen,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    const Spacer(),
                    Text(
                      '${t.applicantsCount} postulantes',
                      style: context.textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (isOwnTask)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: context.cardInner,
                      borderRadius: AppRadius.mdR,
                    ),
                    child: Text(
                      '🔒 Tu propia solicitud — No puedes postularte tú mismo',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: applied || yoerId == null
                          ? null
                          : () => _handleApplyUrgent(t, yoerId),
                      child: Text(applied ? 'Ya te postulaste ✓' : 'Postularme ahora'),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyRadar extends StatelessWidget {
  final String text;
  final String? subtitle;
  const _EmptyRadar({required this.text, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.radar_rounded, color: context.accentGreen, size: 56),
            const SizedBox(height: AppSpacing.md),
            Text(text, style: context.textTheme.titleSmall, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: context.textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
