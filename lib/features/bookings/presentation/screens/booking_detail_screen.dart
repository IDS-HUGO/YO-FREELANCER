import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../social/presentation/viewmodels/social_viewmodel.dart';
import '../../../social/presentation/widgets/rate_work_sheet.dart';
import '../../data/datasources/booking_remote_datasource.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  final String bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});
  @override
  ConsumerState<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  BookingEntity? _booking;
  bool _loading = true;
  bool _alreadyReviewed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final ds = ref.read(bookingDataSourceProvider);
      final b = await ds.getBookingById(widget.bookingId);
      final user = ref.read(currentUserProvider);
      bool reviewed = false;
      if (user != null) {
        reviewed = await ref.read(socialDataSourceProvider).hasReviewedWork(
              reviewerId: user.id,
              bookingId: b.id,
            );
      }
      if (mounted) {
        setState(() {
          _booking = b;
          _alreadyReviewed = reviewed;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    Widget body;
    if (_loading) {
      body = const Center(key: ValueKey('loading'), child: CircularProgressIndicator());
    } else if (_booking == null) {
      body = Center(
        key: const ValueKey('empty'),
        child: Text('Reserva no encontrada', style: context.textTheme.bodyMedium),
      );
    } else {
      final b           = _booking!;
      final isYoer      = user?.id == b.yoerId;
      final isClient    = user?.id == b.clientId;
      final dateStr     = DateFormat("EEEE d 'de' MMMM yyyy", 'es').format(b.scheduledDateTime);
      final isPending   = b.status == BookingStatus.pendiente;
      final isConfirmed = b.status == BookingStatus.confirmada;

      final counterpartyId   = isYoer ? b.clientId : b.yoerId;
      final counterpartyName = isYoer ? b.clientName : b.yoerName;

      body = SingleChildScrollView(
        key: const ValueKey('content'),
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(
                b.serviceName,
                style: context.textTheme.headlineSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            BookingStatusChip(status: b.status.name),
          ]),
          const SizedBox(height: AppSpacing.xl),

          // Recuadro enmarcado de Fecha y Hora de la Reserva
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: context.accentGreenBg,
              borderRadius: AppRadius.xlR,
              border: Border.all(color: context.accentGreen.withValues(alpha: 0.55), width: 1.4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.event_available_rounded, color: context.accentGreen, size: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dateStr.toUpperCase(),
                        style: TextStyle(
                          color: context.accentGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time_filled_rounded, color: context.textPrimary, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Hora: ${b.scheduledTime} · Duración: ${b.duration} min',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.location_on_rounded, color: context.accentGreen, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        b.address,
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Tarjeta de precio
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              gradient: AppTheme.greenGradient,
              borderRadius: AppRadius.xlR,
            ),
            child: Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text(
                  'Total del servicio',
                  style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                Text(
                  '\$${b.totalPrice.toStringAsFixed(2)} ${b.currency}',
                  style: context.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ]),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: AppRadius.pillR,
                ),
                child: Text(
                  b.paymentStatus == PaymentStatus.pagado ? 'PAGADO EN ESCROW ✓' : 'PAGO PENDIENTE',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
            ]),
          ),
          const SizedBox(height: AppSpacing.xl),

          if (b.notes != null && b.notes!.isNotEmpty) ...[
            _section('Notas adicionales', [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(b.notes!, style: context.textTheme.bodyMedium),
              ),
            ]),
            const SizedBox(height: AppSpacing.xl),
          ],

          // Contraparte (tocar abre Perfil Social YoFan)
          _section('Perfil involucrado', [
            InkWell(
              onTap: () => context.push(AppRoutes.publicProfilePath(counterpartyId)),
              child: _personRow(
                isYoer ? 'Cliente' : 'YOER',
                counterpartyName,
                isYoer ? b.clientImageUrl : b.yoerImageUrl,
                isYoer ? null : 'booking-avatar-${b.id}',
              ),
            ),
          ]),
          const SizedBox(height: AppSpacing.xxxl),

          if (isYoer && isPending) ...[
            Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _action(() => ref.read(bookingViewModelProvider.notifier).confirmBooking(b.id)),
                  child: const Text('Aceptar trabajo'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _cancelDialog(context, b.id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.colors.error,
                    side: BorderSide(color: context.colors.error),
                  ),
                  child: const Text('Rechazar'),
                ),
              ),
            ]),
          ],

          if (isYoer && isConfirmed) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => _action(() => ref.read(bookingViewModelProvider.notifier).startBooking(b.id)),
                child: const Text('Iniciar servicio'),
              ),
            ),
          ],

          if (isYoer && b.status == BookingStatus.enProgreso) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _action(() => ref.read(bookingViewModelProvider.notifier).completeBooking(b.id)),
                icon: const Icon(Icons.check_circle_outlined),
                label: const Text('Marcar como completado'),
              ),
            ),
          ],

          if (isClient &&
              b.status == BookingStatus.completada &&
              b.paymentStatus == PaymentStatus.pendiente) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  await context.push('/payment/${b.id}');
                  _load();
                },
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Realizar pago seguro'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // Calificación bilateral de trabajo completado (Cliente -> YOER y YOER -> Cliente)
          if ((isClient || isYoer) && b.status == BookingStatus.completada) ...[
            SizedBox(
              width: double.infinity,
              child: _alreadyReviewed
                  ? Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.accentGreenBg,
                        borderRadius: AppRadius.lgR,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.verified_rounded, color: context.accentGreen, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Ya calificaste este trabajo ✓',
                            style: TextStyle(
                              color: context.accentGreen,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    )
                  : OutlinedButton.icon(
                      onPressed: () async {
                        final rated = await RateWorkSheet.show(
                          context,
                          reviewedUserId: counterpartyId,
                          reviewedUserName: counterpartyName,
                          workTitle: b.serviceName,
                          serviceId: b.serviceId,
                          bookingId: b.id,
                        );
                        if (rated == true) _load();
                      },
                      icon: const Icon(Icons.star_rounded, color: Color(0xFFFFB300)),
                      label: Text(
                        isClient
                            ? 'Calificar trabajo de $counterpartyName'
                            : 'Calificar experiencia con $counterpartyName',
                      ),
                    ),
            ),
          ],

          if ((isClient || isYoer) && (isPending || isConfirmed) && !(isYoer && isPending)) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _cancelDialog(context, b.id),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                  side: BorderSide(color: context.colors.error),
                ),
                child: const Text('Cancelar reserva'),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.huge),
        ]),
      );
    }

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: const Text('Detalle de Reserva'),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: body,
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: context.textTheme.labelMedium?.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.md),
          Card(
            clipBehavior: Clip.antiAlias,
            margin: EdgeInsets.zero,
            child: Column(children: rows),
          ),
        ],
      );

  Widget _personRow(String role, String name, String? imageUrl, String? heroTag) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(children: [
          UserAvatar(
            imageUrl: imageUrl,
            initials: name.isNotEmpty ? name[0].toUpperCase() : '?',
            size: 46,
            heroTag: heroTag,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(role, style: context.textTheme.labelSmall),
              Text(name, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              Text(
                'Ver perfil social / Ser YoFan →',
                style: TextStyle(color: context.accentGreen, fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ]),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.accentGreen),
        ]),
      );

  Future<void> _action(Future<bool> Function() action) async {
    final ok = await action();
    if (ok) {
      _load();
    } else if (mounted) {
      final err = ref.read(bookingViewModelProvider).error;
      showAppErrorDialog(context, title: 'No se pudo completar la acción', message: err ?? 'Intenta de nuevo más tarde.');
    }
  }

  void _cancelDialog(BuildContext context, String bookingId) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar reserva'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('¿Por qué deseas cancelar?', style: context.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: reasonCtrl,
            decoration: const InputDecoration(hintText: 'Motivo...'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Atrás')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              final ok = await ref.read(bookingViewModelProvider.notifier)
                  .cancelBooking(bookingId, reasonCtrl.text.isEmpty ? 'Sin motivo' : reasonCtrl.text);
              if (ok) {
                _load();
              } else if (context.mounted) {
                final err = ref.read(bookingViewModelProvider).error;
                showAppErrorDialog(context, title: 'No se pudo cancelar la reserva', message: err ?? 'Intenta de nuevo más tarde.');
              }
            },
            child: const Text('Cancelar reserva'),
          ),
        ],
      ),
    );
  }
}
