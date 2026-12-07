import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../bookings/data/datasources/booking_remote_datasource.dart';
import '../../../legal/domain/privacy_notices.dart';
import '../../../legal/presentation/widgets/privacy_consent_sheet.dart';
import '../../../social/presentation/viewmodels/social_viewmodel.dart';
import '../viewmodels/service_viewmodel.dart';

class ServiceDetailScreen extends ConsumerStatefulWidget {
  final String serviceId;
  const ServiceDetailScreen({super.key, required this.serviceId});
  @override
  ConsumerState<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(serviceViewModelProvider.notifier).getServiceById(widget.serviceId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state   = ref.watch(serviceViewModelProvider);
    final service = state.selectedService;
    final user    = ref.watch(currentUserProvider);

    if (state.isLoading || service == null) {
      return Scaffold(
        backgroundColor: context.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isOwnService = user != null && user.id == service.yoerId;
    final reviewsAsync = ref.watch(userReviewsProvider(service.yoerId));

    return Scaffold(
      backgroundColor: context.bg,
      body: CustomScrollView(slivers: [
        SliverAppBar(
          backgroundColor: context.bg,
          expandedHeight: service.hasImages ? 260 : 120,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: service.hasImages
                ? Image.network(service.thumbnailUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: context.card))
                : Container(
                    color: context.accentGreenBg,
                    child: Center(child: Text(service.category.emoji, style: const TextStyle(fontSize: 64))),
                  ),
          ),
          leading: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: context.accentGreenBg,
                  borderRadius: AppRadius.pillR,
                  border: Border.all(color: context.accentGreen.withValues(alpha: 0.4)),
                ),
                child: Text(
                  '${service.category.emoji} ${service.category.displayName}',
                  style: TextStyle(
                    color: context.accentGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              if (service.isPromoted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: context.accentOrange.withValues(alpha: 0.14),
                    borderRadius: AppRadius.pillR,
                  ),
                  child: Text(
                    '⭐ PATROCINADO',
                    style: TextStyle(
                      color: context.accentOrange,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: AppSpacing.md),

            Text(
              service.title,
              style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.2),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Precio + tipo con alto contraste solar
            Row(children: [
              Text(
                service.priceLabel,
                style: TextStyle(color: context.accentGreen, fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius: AppRadius.mdR,
                  border: Border.all(color: context.border),
                ),
                child: Text(
                  service.serviceType.displayName,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ]),
            const SizedBox(height: AppSpacing.xl),

            // Tarjeta del YOER (tocar abre Perfil Público + botón YoFan)
            Card(
              child: InkWell(
                borderRadius: AppRadius.xlR,
                onTap: () => context.push(AppRoutes.publicProfilePath(service.yoerId)),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(children: [
                    UserAvatar(
                      imageUrl: service.yoerImageUrl,
                      initials: service.yoerName.isNotEmpty ? service.yoerName[0].toUpperCase() : '?',
                      size: 48,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          service.yoerName,
                          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Row(children: [
                          RatingStars(rating: service.rating),
                          const SizedBox(width: 6),
                          Text(
                            '${service.totalReviews} reseñas · Ver perfil / YoFan',
                            style: TextStyle(
                              color: context.accentGreen,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ]),
                      ]),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.accentGreen),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            Text('Descripción', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              service.description,
              style: context.textTheme.bodyMedium?.copyWith(color: context.textPrimary, height: 1.6),
            ),

            if (service.specialties.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              Text('Especialidades', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: AppSpacing.sm + 2),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: service.specialties
                    .map((s) => Chip(label: Text(s), visualDensity: VisualDensity.compact))
                    .toList(),
              ),
            ],

            if (service.includedItems.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              Text('¿Qué incluye?', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: AppSpacing.sm + 2),
              ...service.includedItems.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(children: [
                      Icon(Icons.check_circle_rounded, color: context.accentGreen, size: 17),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(item, style: context.textTheme.bodySmall?.copyWith(color: context.textPrimary))),
                    ]),
                  )),
            ],

            // Calificaciones recientes del YOER
            const SizedBox(height: AppSpacing.xxl),
            Text('Calificaciones de trabajos', style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.sm),
            reviewsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SizedBox.shrink(),
              data: (reviews) => reviews.isEmpty
                  ? Text('Aún sin reseñas publicadas.', style: context.textTheme.bodySmall)
                  : Column(
                      children: reviews.take(3).map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(r.reviewerName, style: context.textTheme.labelLarge),
                                    ),
                                    RatingStars(rating: r.rating.toDouble(), size: 14),
                                  ],
                                ),
                                if (r.comment.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(r.comment, style: context.textTheme.bodySmall?.copyWith(color: context.textPrimary)),
                                ],
                              ],
                            ),
                          ),
                        ),
                      )).toList(),
                    ),
            ),

            const SizedBox(height: AppSpacing.huge + AppSpacing.xxxl),
          ]),
        )),
      ]),

      bottomNavigationBar: isOwnService
          ? Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: context.surface,
                border: Border(top: BorderSide(color: context.border)),
              ),
              child: SafeArea(
                child: Text(
                  '🔒 Este es tu propio servicio — No puedes autocontratarte.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.textSecondary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          : (user?.isClient == true
              ? Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: context.surface,
                    border: Border(top: BorderSide(color: context.border)),
                  ),
                  child: SafeArea(
                    child: FilledButton.icon(
                      onPressed: () => _showBookingSheet(
                        context,
                        service.id,
                        service.title,
                        service.yoerId,
                        service.price,
                        user!.id,
                      ),
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: const Text('Reservar Ahora'),
                    ),
                  ),
                )
              : null),
    );
  }

  Future<void> _showBookingSheet(
    BuildContext context,
    String serviceId,
    String serviceName,
    String yoerId,
    double price,
    String clientId,
  ) async {
    final consentOk = await PrivacyConsentHelper.ensureAccepted(
      context,
      scope: PrivacyScope.serviceContract,
    );
    if (!consentOk || !context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      isScrollControlled: true,
      builder: (_) => _BookingSheet(
        serviceId: serviceId,
        serviceName: serviceName,
        yoerId: yoerId,
        totalPrice: price,
        clientId: clientId,
      ),
    );
  }
}

class _BookingSheet extends ConsumerStatefulWidget {
  final String serviceId, serviceName, yoerId, clientId;
  final double totalPrice;
  const _BookingSheet({
    required this.serviceId,
    required this.serviceName,
    required this.yoerId,
    required this.clientId,
    required this.totalPrice,
  });

  @override
  ConsumerState<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends ConsumerState<_BookingSheet> {
  DateTime? _date;
  TimeOfDay? _time;
  double? _lat;
  double? _lng;
  bool _detectingGps = false;
  final _addressCtrl = TextEditingController();

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: today, // Impide fechas de ayer o pasadas
      lastDate: today.add(const Duration(days: 90)),
    );
    if (d == null || !mounted) return;
    setState(() => _date = d);
    if (_time == null) {
      await _pickTime();
    }
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final baseDate = _date ?? DateTime(now.year, now.month, now.day);
    final defaultFuture = now.add(const Duration(minutes: 30));
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay(hour: defaultFuture.hour, minute: defaultFuture.minute),
    );
    if (t == null || !mounted) return;

    final candidate = DateTime(baseDate.year, baseDate.month, baseDate.day, t.hour, t.minute);
    final err = GeoUtils.validateFutureSchedule(candidate);
    if (err != null) {
      showAppSnackBar(context, err, isError: true);
      return;
    }

    setState(() {
      _date = baseDate;
      _time = t;
    });
  }

  Future<void> _useGps() async {
    final ok = await PrivacyConsentHelper.ensureAccepted(context, scope: PrivacyScope.geolocation);
    if (!ok || !mounted) return;

    setState(() => _detectingGps = true);
    final res = await GeoUtils.detectCurrentLocation();
    if (!mounted) return;
    setState(() => _detectingGps = false);
    if (res != null) {
      setState(() {
        _lat = res.latitude;
        _lng = res.longitude;
        _addressCtrl.text = res.formattedAddress;
      });
    } else {
      showAppSnackBar(context, 'No se pudo obtener el GPS actual', isError: true);
    }
  }

  Future<void> _confirm() async {
    if (widget.yoerId == widget.clientId) {
      showAppSnackBar(context, 'No puedes contratar tu propio servicio', isError: true);
      return;
    }
    if (_date == null || _time == null || _addressCtrl.text.trim().isEmpty) {
      showAppSnackBar(context, 'Selecciona fecha, hora futura y dirección', isError: true);
      return;
    }

    final scheduledDt = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    final err = GeoUtils.validateFutureSchedule(scheduledDt);
    if (err != null) {
      showAppSnackBar(context, err, isError: true);
      return;
    }

    final timeStr = '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}';

    final ok = await ref.read(bookingViewModelProvider.notifier).createBooking(
          serviceId: widget.serviceId,
          yoerId: widget.yoerId,
          clientId: widget.clientId,
          serviceName: widget.serviceName,
          scheduledDate: scheduledDt.millisecondsSinceEpoch,
          scheduledTime: timeStr,
          duration: 60,
          address: _addressCtrl.text.trim(),
          totalPrice: widget.totalPrice,
          latitude: _lat,
          longitude: _lng,
        );
    if (ok && mounted) {
      Navigator.pop(context);
      showAppSnackBar(context, '¡Reserva creada con éxito!');
    } else if (mounted) {
      final vmErr = ref.read(bookingViewModelProvider).error;
      showAppErrorDialog(
        context,
        title: 'No se pudo crear la reserva',
        message: (vmErr ?? 'Intenta de nuevo más tarde.').replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('Agendar Servicio', style: context.textTheme.titleLarge),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: context.textHint),
              ),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Text(widget.serviceName, style: context.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              '\$${widget.totalPrice.toStringAsFixed(0)} MXN',
              style: TextStyle(color: context.accentGreen, fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: AppSpacing.lg),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded, size: 17),
                    label: Text(
                      _date == null ? 'Fecha' : DateFormat('dd/MM/yyyy').format(_date!),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time_rounded, size: 18),
                    label: Text(
                      _time == null ? 'Hora' : _time!.format(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _addressCtrl,
                    style: TextStyle(color: context.textPrimary),
                    decoration: const InputDecoration(
                      hintText: 'Dirección del servicio',
                      prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Usar mi GPS actual',
                  onPressed: _detectingGps ? null : _useGps,
                  icon: _detectingGps
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _confirm,
                child: const Text('Confirmar Reserva Protegida'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
