import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../legal/domain/privacy_notices.dart';
import '../../../legal/presentation/widgets/privacy_consent_sheet.dart';
import '../../../services/domain/entities/service_entity.dart' show ServiceCategory;
import '../../data/datasources/task_remote_datasource.dart';
import '../viewmodels/client_tasks_viewmodel.dart';

class CreateTaskRequestScreen extends ConsumerStatefulWidget {
  const CreateTaskRequestScreen({super.key});
  @override
  ConsumerState<CreateTaskRequestScreen> createState() => _CreateTaskRequestScreenState();
}

class _CreateTaskRequestScreenState extends ConsumerState<CreateTaskRequestScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final MapController _mapController = MapController();

  ServiceCategory _category = ServiceCategory.otros;
  TaskMode _mode = TaskMode.expres;
  TaskServiceMode _serviceMode = TaskServiceMode.presencial;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  double? _latitude;
  double? _longitude;
  bool _detectingGps = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user?.latitude != null && user?.longitude != null) {
        setState(() {
          _latitude = user!.latitude;
          _longitude = user.longitude;
          if (user.address != null && _addressCtrl.text.isEmpty) {
            _addressCtrl.text = user.address!;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _hoursCtrl.dispose();
    _budgetCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  DateTime? get _combinedScheduledDateTime {
    if (_selectedDate == null || _selectedTime == null) return null;
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate != null && !_selectedDate!.isBefore(today)
          ? _selectedDate!
          : today,
      firstDate: today, // Bloquea estrictamente ayer y fechas pasadas
      lastDate: today.add(const Duration(days: 120)),
      helpText: 'SELECCIONA LA FECHA DE LA TAREA',
    );
    if (picked == null || !mounted) return;

    setState(() => _selectedDate = picked);

    // Si ya había hora elegida, revalidar que no haya quedado en el pasado hoy
    if (_selectedTime != null) {
      final candidate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );
      final err = GeoUtils.validateFutureSchedule(candidate);
      if (err != null) {
        setState(() => _selectedTime = null);
        showAppSnackBar(context, err, isError: true);
      }
    } else {
      await _pickTime();
    }
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final baseDate = _selectedDate ?? DateTime(now.year, now.month, now.day);
    final defaultFuture = now.add(const Duration(minutes: 30));
    final initialTime = _selectedTime ??
        TimeOfDay(hour: defaultFuture.hour, minute: defaultFuture.minute);

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: 'SELECCIONA LA HORA DE LA TAREA',
    );
    if (picked == null || !mounted) return;

    final candidate = DateTime(
      baseDate.year,
      baseDate.month,
      baseDate.day,
      picked.hour,
      picked.minute,
    );

    final err = GeoUtils.validateFutureSchedule(candidate);
    if (err != null) {
      showAppSnackBar(context, err, isError: true);
      return;
    }

    setState(() {
      _selectedDate = baseDate;
      _selectedTime = picked;
    });
  }

  Future<void> _detectMyGpsLocation() async {
    final accepted = await PrivacyConsentHelper.ensureAccepted(
      context,
      scope: PrivacyScope.geolocation,
    );
    if (!accepted || !mounted) return;

    setState(() => _detectingGps = true);
    final res = await GeoUtils.detectCurrentLocation();
    if (!mounted) return;
    setState(() => _detectingGps = false);

    if (res == null) {
      showAppSnackBar(
        context,
        'No se pudo obtener el GPS. Verifica los permisos de ubicación o toca en el mapa.',
        isError: true,
      );
      return;
    }

    setState(() {
      _latitude = res.latitude;
      _longitude = res.longitude;
      _addressCtrl.text = res.formattedAddress;
    });

    try {
      _mapController.move(LatLng(res.latitude, res.longitude), 15.0);
    } catch (_) {}
  }

  Future<void> _onMapTap(TapPosition _, LatLng point) async {
    final accepted = await PrivacyConsentHelper.ensureAccepted(
      context,
      scope: PrivacyScope.geolocation,
    );
    if (!accepted || !mounted) return;

    setState(() {
      _latitude = point.latitude;
      _longitude = point.longitude;
    });

    final geocoded = await GeoUtils.reverseGeocode(point.latitude, point.longitude);
    if (mounted) {
      setState(() => _addressCtrl.text = geocoded.formattedAddress);
    }
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    if (_titleCtrl.text.trim().isEmpty ||
        _descCtrl.text.trim().isEmpty ||
        _budgetCtrl.text.trim().isEmpty) {
      showAppSnackBar(context, 'Completa qué necesitas, descripción y presupuesto', isError: true);
      return;
    }

    final budget = double.tryParse(_budgetCtrl.text.trim());
    if (budget == null || budget <= 0) {
      showAppSnackBar(context, 'Ingresa un presupuesto válido mayor a \$0', isError: true);
      return;
    }

    // Validación estricta de fecha y hora
    final scheduledList = <String>[];
    final combinedDt = _combinedScheduledDateTime;

    if (_mode == TaskMode.agendado) {
      if (combinedDt == null) {
        showAppSnackBar(context, 'Selecciona la fecha y hora para agendar tu tarea', isError: true);
        return;
      }
      final scheduleErr = GeoUtils.validateFutureSchedule(combinedDt);
      if (scheduleErr != null) {
        showAppSnackBar(context, scheduleErr, isError: true);
        return;
      }
      scheduledList.add(combinedDt.toUtc().toIso8601String());
    } else if (combinedDt != null) {
      final scheduleErr = GeoUtils.validateFutureSchedule(combinedDt);
      if (scheduleErr != null) {
        showAppSnackBar(context, scheduleErr, isError: true);
        return;
      }
      scheduledList.add(combinedDt.toUtc().toIso8601String());
    }

    // Validación de ubicación para tareas presenciales / híbridas
    if (_serviceMode != TaskServiceMode.enLinea &&
        _latitude == null &&
        _addressCtrl.text.trim().isEmpty) {
      showAppSnackBar(
        context,
        'Activa tu ubicación GPS o ingresa el domicilio para que aparezca en el Radar de tu municipio.',
        isError: true,
      );
      return;
    }

    // Consentimiento de Aviso de Privacidad del servicio
    final consentOk = await PrivacyConsentHelper.ensureAccepted(
      context,
      scope: PrivacyScope.serviceContract,
    );
    if (!consentOk || !mounted) return;

    setState(() => _saving = true);
    final ok = await ref.read(clientTasksViewModelProvider.notifier).create(
          clientId: user.id,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          category: _category,
          mode: _mode,
          serviceMode: _serviceMode,
          budget: budget,
          estimatedHours: double.tryParse(_hoursCtrl.text.trim()),
          address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
          latitude: _serviceMode == TaskServiceMode.enLinea ? null : _latitude,
          longitude: _serviceMode == TaskServiceMode.enLinea ? null : _longitude,
          scheduledDates: scheduledList,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showAppSnackBar(context, '¡Tarea publicada! Visible en el Radar de tu zona.');
      Navigator.of(context).pop();
    } else {
      final err = ref.read(clientTasksViewModelProvider).error;
      showAppErrorDialog(
        context,
        title: 'No se pudo publicar la tarea',
        message: err ?? 'Intenta de nuevo más tarde.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final combinedDt = _combinedScheduledDateTime;
    final mapCenter = (_latitude != null && _longitude != null)
        ? LatLng(_latitude!, _longitude!)
        : const LatLng(19.4326, -99.1332); // CDMX centro por defecto

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(title: const Text('Publicar Nueva Tarea')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MODALIDAD DE TIEMPO',
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<TaskMode>(
                  segments: const [
                    ButtonSegment(
                      value: TaskMode.expres,
                      label: Text('Exprés (Hoy)'),
                      icon: Icon(Icons.bolt_rounded),
                    ),
                    ButtonSegment(
                      value: TaskMode.agendado,
                      label: Text('Agendar Fecha'),
                      icon: Icon(Icons.event_available_rounded),
                    ),
                  ],
                  selected: {_mode},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── BLOQUE ENMARCADO DE FECHA Y HORA (Sin fechas pasadas) ─────
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: context.accentGreenBg,
                  borderRadius: AppRadius.xlR,
                  border: Border.all(color: context.accentGreen.withValues(alpha: 0.5), width: 1.4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, color: context.accentGreen, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _mode == TaskMode.agendado
                                ? 'FECHA Y HORA PROGRAMADA (OBLIGATORIO)'
                                : 'HORARIO PREFERIDO (OPCIONAL · HOY)',
                            style: TextStyle(
                              color: context.accentGreen,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Solo se permiten fechas y horas posteriores al momento actual.',
                      style: context.textTheme.bodySmall?.copyWith(color: context.textPrimary),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDate,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: context.surface,
                              minimumSize: const Size.fromHeight(46),
                            ),
                            icon: const Icon(Icons.calendar_today_rounded, size: 17),
                            label: Text(
                              _selectedDate == null
                                  ? 'Elegir fecha'
                                  : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickTime,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: context.surface,
                              minimumSize: const Size.fromHeight(46),
                            ),
                            icon: const Icon(Icons.access_time_rounded, size: 18),
                            label: Text(
                              _selectedTime == null
                                  ? 'Elegir hora'
                                  : _selectedTime!.format(context),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (combinedDt != null) ...[
                      const SizedBox(height: AppSpacing.sm + 2),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: context.surface,
                          borderRadius: AppRadius.mdR,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_rounded, size: 16, color: context.accentGreen),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Agendada: ${DateFormat("EEEE d 'de' MMMM yyyy · hh:mm a", 'es').format(combinedDt)}',
                                style: TextStyle(
                                  color: context.textPrimary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              TextField(
                controller: _titleCtrl,
                style: TextStyle(color: context.textPrimary),
                decoration: const InputDecoration(
                  labelText: '¿Qué necesitas?',
                  hintText: 'Ej: Plomero urgente para fuga de agua',
                  prefixIcon: Icon(Icons.assignment_outlined, size: 19),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _descCtrl,
                maxLines: 3,
                style: TextStyle(color: context.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Descripción detallada',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              DropdownButtonFormField<ServiceCategory>(
                initialValue: _category,
                dropdownColor: context.surface,
                style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: ServiceCategory.values
                    .map((c) => DropdownMenuItem(value: c, child: Text('${c.emoji} ${c.displayName}')))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: AppSpacing.lg),

              SizedBox(
                width: double.infinity,
                child: SegmentedButton<TaskServiceMode>(
                  segments: TaskServiceMode.values
                      .map((m) => ButtonSegment(value: m, label: Text(m.displayName)))
                      .toList(),
                  selected: {_serviceMode},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _serviceMode = s.first),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _hoursCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(color: context.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Horas aprox.',
                        prefixIcon: Icon(Icons.timelapse_rounded, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextField(
                      controller: _budgetCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(color: context.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Presupuesto (MXN)',
                        prefixIcon: Icon(Icons.attach_money_rounded, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── BLOQUE DE GEOLOCALIZACIÓN GPS Y MAPA MUNICIPAL ────────────
              if (_serviceMode != TaskServiceMode.enLinea) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: context.surface,
                    borderRadius: AppRadius.xlR,
                    border: Border.all(color: context.border, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.my_location_rounded, color: context.accentGreen, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'GEOLOCALIZACIÓN PARA EL RADAR MUNICIPAL',
                              style: TextStyle(
                                color: context.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Así solo verán tu tarea los YOERs que estén dentro del rango en kilómetros de tu municipio.',
                        style: context.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: _detectingGps ? null : _detectMyGpsLocation,
                          style: FilledButton.styleFrom(
                            backgroundColor: context.accentGreenBg,
                            foregroundColor: context.accentGreen,
                            minimumSize: const Size.fromHeight(44),
                          ),
                          icon: _detectingGps
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: context.accentGreen,
                                  ),
                                )
                              : const Icon(Icons.gps_fixed_rounded, size: 18),
                          label: Text(
                            _detectingGps
                                ? 'Obteniendo coordenadas GPS...'
                                : (_latitude != null
                                    ? 'Ubicación GPS fijada ✓ (Actualizar)'
                                    : 'Usar mi ubicación actual (GPS)'),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: AppRadius.lgR,
                        child: SizedBox(
                          height: 175,
                          child: FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: mapCenter,
                              initialZoom: _latitude != null ? 14.8 : 11.5,
                              onTap: _onMapTap,
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.yofreelancer.app',
                              ),
                              if (_latitude != null && _longitude != null)
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: LatLng(_latitude!, _longitude!),
                                      width: 44,
                                      height: 44,
                                      child: const Icon(
                                        Icons.location_on_rounded,
                                        color: AppTheme.brandOrangeAccent,
                                        size: 40,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Puedes tocar cualquier punto en el mapa para ajustar el pin exacto.',
                        style: context.textTheme.labelSmall?.copyWith(fontSize: 11),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _addressCtrl,
                        style: TextStyle(color: context.textPrimary),
                        decoration: const InputDecoration(
                          labelText: 'Domicilio / Colonia / Municipio',
                          prefixIcon: Icon(Icons.place_outlined, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: _saving
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.colors.onPrimary,
                          ),
                        )
                      : const Icon(Icons.publish_rounded),
                  label: Text(_saving ? 'Publicando...' : 'Publicar Tarea'),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
