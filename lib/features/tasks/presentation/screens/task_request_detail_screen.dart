import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../social/presentation/widgets/rate_work_sheet.dart';
import '../../data/datasources/task_remote_datasource.dart';
import '../viewmodels/client_tasks_viewmodel.dart';
import '../widgets/task_schedule_frame.dart';

class TaskRequestDetailScreen extends ConsumerStatefulWidget {
  final TaskRequestEntity task;
  const TaskRequestDetailScreen({super.key, required this.task});

  @override
  ConsumerState<TaskRequestDetailScreen> createState() => _TaskRequestDetailScreenState();
}

class _TaskRequestDetailScreenState extends ConsumerState<TaskRequestDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(clientTasksViewModelProvider.notifier).loadApplications(widget.task.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final state = ref.watch(clientTasksViewModelProvider);
    final applications = state.applicationsByTaskId[widget.task.id] ?? [];
    final task = state.myTaskRequests.firstWhere(
      (t) => t.id == widget.task.id,
      orElse: () => widget.task,
    );

    ref.listen(clientTasksViewModelProvider, (prev, next) {
      if (next.successMessage != null && next.successMessage != prev?.successMessage) {
        showAppSnackBar(context, next.successMessage!);
        ref.read(clientTasksViewModelProvider.notifier).clearMessages();
      }
      if (next.error != null && next.error != prev?.error) {
        showAppErrorDialog(context, message: next.error!);
        ref.read(clientTasksViewModelProvider.notifier).clearMessages();
      }
    });

    final acceptedApp = applications
        .where((a) => a.status == ApplicationStatus.aceptada || a.yoerId == task.assignedYoerId)
        .firstOrNull;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(title: const Text('Detalle de Tarea')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          children: [
            Row(children: [
              Text(
                '${task.category.emoji} ${task.category.displayName}',
                style: TextStyle(
                  color: context.accentGreen,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              _StatusChip(status: task.status),
            ]),
            const SizedBox(height: AppSpacing.md),
            Text(task.title, style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              task.description,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.textPrimary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Recuadro enmarcado de Fecha, Hora, Duración y Geolocalización
            TaskScheduleFrame(task: task),
            const SizedBox(height: AppSpacing.lg),

            Row(children: [
              Text(
                '\$${task.budget.toStringAsFixed(0)} ${task.currency}',
                style: TextStyle(
                  color: context.accentGreen,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: AppRadius.pillR,
                  border: Border.all(color: context.border),
                ),
                child: Text(
                  task.serviceMode.displayName,
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ]),

            if (task.status == TaskRequestStatus.abierta && user != null && user.id == task.clientId) ...[
              const SizedBox(height: AppSpacing.xl),
              OutlinedButton.icon(
                onPressed: () => ref.read(clientTasksViewModelProvider.notifier).cancel(task.id, user.id),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.error,
                  side: BorderSide(color: context.colors.error),
                ),
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Cancelar tarea'),
              ),
            ],

            if (task.status == TaskRequestStatus.asignada && user != null && user.id == task.clientId) ...[
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: () => ref.read(clientTasksViewModelProvider.notifier).complete(task.id, user.id),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Marcar tarea como completada'),
              ),
            ],

            if (task.status == TaskRequestStatus.completada &&
                task.assignedYoerId != null &&
                user != null &&
                user.id == task.clientId) ...[
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: () => RateWorkSheet.show(
                  context,
                  reviewedUserId: task.assignedYoerId!,
                  reviewedUserName: acceptedApp?.yoerName ?? 'YOER asignado',
                  workTitle: task.title,
                  taskRequestId: task.id,
                ),
                icon: const Icon(Icons.star_rounded),
                label: const Text('Calificar trabajo del YOER'),
              ),
            ],

            const SizedBox(height: AppSpacing.xxxl - AppSpacing.xs),
            Divider(color: context.border),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'POSTULACIONES (${applications.length})',
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: applications.isEmpty
                  ? Padding(
                      key: const ValueKey('empty'),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                      child: Center(
                        child: Text('Sin postulaciones todavía', style: context.textTheme.bodyMedium),
                      ),
                    )
                  : Column(
                      key: const ValueKey('list'),
                      children: applications
                          .map((app) => _ApplicationCard(
                                app: app,
                                canAct: task.status == TaskRequestStatus.abierta && user?.id == task.clientId,
                                isSelf: app.yoerId == task.clientId,
                                onAccept: user == null
                                    ? null
                                    : () => ref.read(clientTasksViewModelProvider.notifier).acceptApplication(app, user.id),
                                onReject: () => ref.read(clientTasksViewModelProvider.notifier).rejectApplication(app.id, task.id),
                              ))
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final TaskApplicationEntity app;
  final bool canAct;
  final bool isSelf;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const _ApplicationCard({
    required this.app,
    required this.canAct,
    this.isSelf = false,
    this.onAccept,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            InkWell(
              borderRadius: AppRadius.mdR,
              onTap: () => context.push(AppRoutes.publicProfilePath(app.yoerId)),
              child: Row(children: [
                UserAvatar(
                  imageUrl: app.yoerImageUrl,
                  initials: (app.yoerName?.isNotEmpty ?? false) ? app.yoerName![0].toUpperCase() : '?',
                  size: 40,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(app.yoerName ?? 'YOER', style: context.textTheme.titleSmall),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Ver perfil →',
                          style: TextStyle(
                            color: context.accentGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    if (app.yoerRating != null) RatingStars(rating: app.yoerRating!, size: 13),
                  ]),
                ),
                _AppStatusChip(status: app.status),
              ]),
            ),
            if (app.proposal != null && app.proposal!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(app.proposal!, style: context.textTheme.bodySmall?.copyWith(color: context.textPrimary)),
            ],
            if (canAct && app.status == ApplicationStatus.pendiente && !isSelf) ...[
              const SizedBox(height: AppSpacing.md),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      foregroundColor: context.colors.error,
                      side: BorderSide(color: context.colors.error),
                    ),
                    child: const Text('Rechazar', style: TextStyle(fontSize: 12.5)),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: onAccept,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(40)),
                    child: const Text('Aceptar YOER', style: TextStyle(fontSize: 12.5)),
                  ),
                ),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final TaskRequestStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      TaskRequestStatus.abierta => context.accentGreen,
      TaskRequestStatus.asignada => context.isDark ? AppTheme.infoBlueLight : AppTheme.infoBlue,
      TaskRequestStatus.completada => context.accentGreen,
      TaskRequestStatus.cancelada => context.isDark ? AppTheme.alertRedLight : AppTheme.alertRed,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadius.pillR,
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(status.displayName, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}

class _AppStatusChip extends StatelessWidget {
  final ApplicationStatus status;
  const _AppStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ApplicationStatus.pendiente => context.accentOrange,
      ApplicationStatus.aceptada => context.accentGreen,
      ApplicationStatus.rechazada => context.isDark ? AppTheme.alertRedLight : AppTheme.alertRed,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadius.pillR,
      ),
      child: Text(status.displayName, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w800)),
    );
  }
}
