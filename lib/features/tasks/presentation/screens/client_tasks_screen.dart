import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../data/datasources/task_remote_datasource.dart';
import '../viewmodels/client_tasks_viewmodel.dart';
import '../widgets/task_schedule_frame.dart';
import 'create_task_request_screen.dart';
import 'task_request_detail_screen.dart';

class ClientTasksScreen extends ConsumerStatefulWidget {
  const ClientTasksScreen({super.key});
  @override
  ConsumerState<ClientTasksScreen> createState() => _ClientTasksScreenState();
}

class _ClientTasksScreenState extends ConsumerState<ClientTasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) ref.read(clientTasksViewModelProvider.notifier).load(user.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(clientTasksViewModelProvider);

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.xl, AppSpacing.xxl, 0),
            child: Row(children: [
              Text('Mis Tareas', style: context.textTheme.headlineSmall),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CreateTaskRequestScreen())),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Nueva Tarea'),
              ),
            ]),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: state.isLoading
                  ? const Center(key: ValueKey('loading'), child: CircularProgressIndicator())
                  : state.myTaskRequests.isEmpty
                      ? _empty(context)
                      : ListView.separated(
                          key: const ValueKey('list'),
                          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xxxl),
                          itemCount: state.myTaskRequests.length,
                          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                          itemBuilder: (_, i) {
                            final t = state.myTaskRequests[i];
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => TaskRequestDetailScreen(task: t))),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Row(children: [
                                      Expanded(
                                        child: Text(
                                          t.title,
                                          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _StatusDot(status: t.status),
                                    ]),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Text(
                                          '${t.category.emoji} ${t.category.displayName} · ${t.mode.displayName}',
                                          style: TextStyle(
                                            color: context.accentGreen,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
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
                                    const SizedBox(height: AppSpacing.md),
                                    // Recuadro enmarcado de Fecha, Hora y Geolocalización
                                    TaskScheduleFrame(task: t, compact: true),
                                  ]),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return Center(
      key: const ValueKey('empty'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.assignment_outlined, color: context.accentGreen, size: 64),
          const SizedBox(height: AppSpacing.lg),
          Text('Sin tareas publicadas', style: context.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Publica lo que necesitas con fecha, hora y ubicación GPS para que los YOERs de tu municipio se postulen.',
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreateTaskRequestScreen())),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Crear mi primera tarea'),
          ),
        ]),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  final TaskRequestStatus status;
  const _StatusDot({required this.status});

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
      child: Text(
        status.displayName,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}
