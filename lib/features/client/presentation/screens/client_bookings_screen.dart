import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../bookings/data/datasources/booking_remote_datasource.dart';
import '../../../social/presentation/widgets/rate_work_sheet.dart';

class ClientBookingsScreen extends ConsumerStatefulWidget {
  const ClientBookingsScreen({super.key});
  @override
  ConsumerState<ClientBookingsScreen> createState() => _ClientBookingsScreenState();
}

class _ClientBookingsScreenState extends ConsumerState<ClientBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) ref.read(bookingViewModelProvider.notifier).loadBookingsForClient(user.id);
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bookingViewModelProvider);
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: const Text('Mis Reservas'),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: context.accentGreen,
          labelColor: context.accentGreen,
          unselectedLabelColor: context.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
          tabs: const [
            Tab(text: 'Próximas'),
            Tab(text: 'Completadas'),
            Tab(text: 'Canceladas'),
          ],
        ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: state.isLoading
              ? const Center(key: ValueKey('loading'), child: CircularProgressIndicator())
              : TabBarView(
                  key: const ValueKey('tabs'),
                  controller: _tab,
                  children: [
                    _BookingList(bookings: state.upcomingBookings),
                    _BookingList(bookings: state.completedBookings, allowRating: true),
                    _BookingList(bookings: state.cancelledBookings),
                  ],
                ),
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<BookingEntity> bookings;
  final bool allowRating;
  const _BookingList({required this.bookings, this.allowRating = false});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, color: context.textHint, size: 48),
            const SizedBox(height: AppSpacing.md),
            Text('Sin reservas', style: context.textTheme.bodyMedium),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (ctx, i) {
        final b = bookings[i];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/booking/${b.id}'),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                        b.serviceName,
                        style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    BookingStatusChip(status: b.status.name),
                  ]),
                  const SizedBox(height: AppSpacing.sm + 2),

                  // Fecha y hora bien enmarcadas
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: context.accentGreenBg,
                      borderRadius: AppRadius.smR,
                      border: Border.all(color: context.accentGreen.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_month_rounded, size: 15, color: context.accentGreen),
                        const SizedBox(width: 6),
                        Text(
                          '${DateFormat('EEE d MMM yyyy', 'es').format(b.scheduledDateTime)} · ${b.scheduledTime}',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(children: [
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.publicProfilePath(b.yoerId)),
                      child: UserAvatar(
                        imageUrl: b.yoerImageUrl,
                        initials: b.yoerName.isNotEmpty ? b.yoerName[0].toUpperCase() : '?',
                        size: 30,
                        heroTag: 'booking-avatar-${b.id}',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        b.yoerName,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '\$${b.totalPrice.toStringAsFixed(0)} ${b.currency}',
                      style: TextStyle(
                        color: context.accentGreen,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ]),

                  if (allowRating) ...[
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => RateWorkSheet.show(
                          context,
                          reviewedUserId: b.yoerId,
                          reviewedUserName: b.yoerName,
                          workTitle: b.serviceName,
                          serviceId: b.serviceId,
                          bookingId: b.id,
                        ),
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(38)),
                        icon: const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
                        label: const Text('Calificar trabajo', style: TextStyle(fontSize: 12.5)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
