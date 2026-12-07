// lib/features/yoer/presentation/screens/yoer_home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../bookings/data/datasources/booking_remote_datasource.dart';
import '../../../tasks/presentation/viewmodels/radar_viewmodel.dart';
import '../../../../shared/widgets/daily_phrase.dart';

class YoerHomeScreen extends ConsumerStatefulWidget {
  const YoerHomeScreen({super.key});
  @override
  ConsumerState<YoerHomeScreen> createState() => _YoerHomeScreenState();
}

class _YoerHomeScreenState extends ConsumerState<YoerHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(bookingViewModelProvider.notifier).loadBookingsForYoer(user.id);
      }
      ref.read(radarViewModelProvider.notifier).loadUrgentTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user         = ref.watch(currentUserProvider);
    final bookingState = ref.watch(bookingViewModelProvider);
    final radarState   = ref.watch(radarViewModelProvider);
    final urgentCount  = radarState.urgentTasks.length;

    return Scaffold(
      backgroundColor: context.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            centerTitle: false,
            backgroundColor: context.bg,
            expandedHeight: 132,
            title: Text(user?.firstName ?? 'YOER', style: context.textTheme.titleMedium),
            actions: [
              _iconBtn(
                Icons.account_balance_wallet_outlined,
                () => context.push(AppRoutes.yoerWallet),
                color: context.accentGreen,
              ),
              const SizedBox(width: AppSpacing.xs),
              if (user != null) NotificationBell(userId: user.id),
              const SizedBox(width: AppSpacing.xs),
              _iconBtn(
                Icons.report_gmailerrorred_outlined,
                () => context.push(AppRoutes.sanctions),
                color: context.colors.error,
              ),
              const SizedBox(width: AppSpacing.lg),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: EdgeInsets.zero,
              background: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl, AppSpacing.huge, AppSpacing.huge, AppSpacing.lg,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => context.go(AppRoutes.yoerProfile),
                      child: UserAvatar(
                        imageUrl: user?.profileImageUrl,
                        initials: user?.initials ?? '?',
                        size: 54,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.firstName ?? 'YOER', style: context.textTheme.titleLarge),
                          Row(children: [
                            Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                color: _statusColor(context, user?.status),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              user?.status.displayName ?? 'Disponible',
                              style: TextStyle(
                                color: _statusColor(context, user?.status),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    dailyYoerPhrase(),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.textSecondary,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // ── Card disponibilidad de alto contraste solar ────────
                  Card(
                    child: InkWell(
                      borderRadius: AppRadius.xlR,
                      onTap: () => _showAvailabilityPicker(context, user),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl, vertical: AppSpacing.lg,
                        ),
                        child: Row(children: [
                          Container(
                            width: 11, height: 11,
                            decoration: BoxDecoration(
                              color: _statusColor(context, user?.status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            user?.status.displayName ?? 'Disponible',
                            style: TextStyle(
                              color: _statusColor(context, user?.status),
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: context.accentGreenBg,
                              borderRadius: AppRadius.pillR,
                            ),
                            child: Text(
                              'CAMBIAR',
                              style: TextStyle(
                                color: context.accentGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // ── Bono semanal ──────────────────────────────────────
                  Builder(builder: (context) {
                    const weeklyTarget = 10;
                    final now = DateTime.now();
                    final weekStart = now.subtract(Duration(days: now.weekday - 1));
                    final completedThisWeek = bookingState.completedBookings
                        .where((b) => b.completedAt != null && b.completedAt!.isAfter(weekStart))
                        .length;
                    final progress = (completedThisWeek / weeklyTarget).clamp(0.0, 1.0);
                    final remaining = (weeklyTarget - completedThisWeek).clamp(0, weeklyTarget);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(
                              child: Text(
                                'Bono Sorpresa Semanal',
                                style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm + 4, vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: context.accentGreenBg,
                                borderRadius: AppRadius.pillR,
                              ),
                              child: Text(
                                '$completedThisWeek / $weeklyTarget TAREAS',
                                style: TextStyle(
                                  color: context.accentGreen,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ]),
                          const SizedBox(height: AppSpacing.lg),
                          ClipRRect(
                            borderRadius: AppRadius.smR,
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 9,
                              backgroundColor: context.cardInner,
                              valueColor: const AlwaysStoppedAnimation(AppTheme.brandGreen),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            remaining == 0
                                ? '¡Bono desbloqueado esta semana!'
                                : '¡Te faltan $remaining tareas para desbloquear el bono!',
                            style: context.textTheme.bodySmall?.copyWith(color: context.textPrimary),
                          ),
                        ]),
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.xxxl),

                  // ── Oportunidades Radar Municipal ─────────────────────
                  SectionCard(
                    title: 'Radar Municipal (${radarState.radiusKm.toInt()} km)',
                    action: 'Abrir Radar GPS →',
                    onAction: () => context.go(AppRoutes.yoerRadar),
                    child: _urgentCard(urgentCount, radarState.radiusKm.toInt()),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),

                  // ── Próxima jornada ───────────────────────────────────
                  SectionCard(
                    title: 'Próxima jornada',
                    action: 'Mi agenda →',
                    onAction: () => context.go(AppRoutes.yoerAgenda),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: bookingState.isLoading
                          ? const Padding(
                              key: ValueKey('loading'),
                              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : bookingState.upcomingBookings.isEmpty
                              ? _emptyBookings(key: const ValueKey('empty'))
                              : Column(
                                  key: const ValueKey('list'),
                                  children: bookingState.upcomingBookings
                                      .take(2)
                                      .map((b) => _bookingCard(b))
                                      .toList(),
                                ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),

                  // ── Métricas rápidas ──────────────────────────────────
                  SectionCard(
                    title: 'Tu rendimiento',
                    action: 'Mi Vitrina →',
                    onAction: () => context.push(AppRoutes.yoerVitrina),
                    child: Row(children: [
                      _metricCard('Completados', '${user?.completedJobs ?? 0}', Icons.check_circle_outline_rounded),
                      const SizedBox(width: AppSpacing.md),
                      _metricCard('Rating', '${user?.rating.toStringAsFixed(1) ?? '0.0'} ⭐', Icons.star_outline_rounded),
                      const SizedBox(width: AppSpacing.md),
                      _metricCard('Billetera', 'YOER Cash', Icons.account_balance_wallet_outlined,
                          onTap: () => context.push(AppRoutes.yoerWallet)),
                    ]),
                  ),
                  const SizedBox(height: AppSpacing.xxxl + AppSpacing.sm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(BuildContext context, UserStatus? status) {
    switch (status) {
      case UserStatus.ocupado:      return context.accentOrange;
      case UserStatus.noDisponible: return context.textSecondary;
      case UserStatus.warned:       return context.colors.error;
      case UserStatus.disponible:
      case null:
        return context.accentGreen;
    }
  }

  void _showAvailabilityPicker(BuildContext context, UserEntity? user) {
    if (user == null) return;
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('¿Cuál es tu disponibilidad?', style: context.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.lg),
            ...[UserStatus.disponible, UserStatus.ocupado, UserStatus.noDisponible].map((s) {
              return ListTile(
                leading: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: _statusColor(context, s), shape: BoxShape.circle),
                ),
                title: Text(s.displayName, style: const TextStyle(fontWeight: FontWeight.w700)),
                trailing: user.status == s ? Icon(Icons.check_rounded, color: context.accentGreen) : null,
                onTap: () async {
                  Navigator.pop(context);
                  final ok = await ref.read(authViewModelProvider.notifier).updateProfile(user.copyWith(status: s));
                  if (!ok && context.mounted) {
                    final err = ref.read(authViewModelProvider).error;
                    showAppErrorDialog(context, title: 'No se pudo actualizar tu disponibilidad', message: err ?? 'Intenta de nuevo más tarde.');
                  }
                },
              );
            }),
          ]),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap, {Color? color}) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: color ?? context.textPrimary,
        side: BorderSide(color: color != null ? color.withValues(alpha: 0.45) : context.border),
      ),
    );
  }

  Widget _urgentCard(int urgentCount, int radiusKm) {
    return Card(
      child: InkWell(
        borderRadius: AppRadius.xlR,
        onTap: () => context.go(AppRoutes.yoerRadar),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: context.accentGreenBg,
                borderRadius: AppRadius.mdR,
              ),
              child: Icon(Icons.radar_rounded, color: context.accentGreen, size: 24),
            ),
            const SizedBox(width: AppSpacing.md + 2),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  'RADAR DE TAREAS EN TU MUNICIPIO',
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  urgentCount == 0
                      ? 'Explora tareas abiertas a $radiusKm km a la redonda'
                      : '$urgentCount tareas urgentes en tu radio de $radiusKm km',
                  style: context.textTheme.bodySmall,
                ),
              ]),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.accentGreen),
          ]),
        ),
      ),
    );
  }

  Widget _emptyBookings({Key? key}) {
    return Card(
      key: key,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Center(
          child: Column(children: [
            Icon(Icons.calendar_today_outlined, color: context.textHint, size: 40),
            const SizedBox(height: AppSpacing.md),
            Text('Sin trabajos programados', style: context.textTheme.bodyMedium),
          ]),
        ),
      ),
    );
  }

  Widget _bookingCard(BookingEntity b) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Card(
        child: InkWell(
          borderRadius: AppRadius.xlR,
          onTap: () => context.push('/booking/${b.id}'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Row(children: [
              Container(
                width: 62, height: 56,
                decoration: BoxDecoration(
                  color: context.accentGreenBg,
                  borderRadius: AppRadius.mdR,
                  border: Border.all(color: context.accentGreen.withValues(alpha: 0.4)),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(
                    DateFormat('d MMM', 'es').format(b.scheduledDateTime),
                    style: TextStyle(
                      color: context.accentGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    b.scheduledTime,
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ]),
              ),
              const SizedBox(width: AppSpacing.md + 2),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  b.serviceName,
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text('Con ${b.clientName}', style: context.textTheme.bodySmall),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  '\$${b.totalPrice.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: context.accentGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                BookingStatusChip(status: b.status.name),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _metricCard(String label, String value, IconData icon, {VoidCallback? onTap}) {
    return Expanded(
      child: Card(
        child: InkWell(
          borderRadius: AppRadius.xlR,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Column(children: [
              Icon(icon, color: context.accentGreen, size: 22),
              const SizedBox(height: AppSpacing.sm),
              Text(value, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label, style: context.textTheme.labelSmall, textAlign: TextAlign.center),
            ]),
          ),
        ),
      ),
    );
  }
}
