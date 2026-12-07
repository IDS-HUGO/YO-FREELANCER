import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../../shared/widgets/app_alert_dialog.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../social/presentation/viewmodels/social_viewmodel.dart';
import '../../../social/presentation/widgets/social_post_card.dart';
import '../../../social/presentation/widgets/yo_fan_header_card.dart';

class ClientProfileScreen extends ConsumerWidget {
  const ClientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final myPostsAsync = user != null
        ? ref.watch(userPostsProvider((authorId: user.id, viewerId: user.id)))
        : const AsyncValue<List<SocialPostEntity>>.data([]);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: const Text('Mi Perfil Cliente'),
        actions: [
          if (user != null) ...[
            IconButton(
              tooltip: 'Ver mi perfil público',
              onPressed: () => context.push(AppRoutes.publicProfilePath(user.id)),
              icon: const Icon(Icons.visibility_outlined),
            ),
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              child: NotificationBell(userId: user.id),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera Social YoFans (Referencia Imagen 1)
              if (user != null)
                YoFanHeaderCard(
                  profileUser: user,
                  onCreatePostTap: () async {
                    final created = await CreateSocialPostSheet.show(context);
                    if (created == true) {
                      ref.invalidate(userPostsProvider((authorId: user.id, viewerId: user.id)));
                    }
                  },
                ),

              const SizedBox(height: AppSpacing.lg),

              // Tarjeta Modo Dual: Cliente <-> YOER
              Card(
                color: context.accentGreenBg,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.xlR,
                  side: BorderSide(color: context.accentGreen.withValues(alpha: 0.45), width: 1.2),
                ),
                child: InkWell(
                  borderRadius: AppRadius.xlR,
                  onTap: () => _showSwitchDialog(context, ref),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: context.surface,
                            borderRadius: AppRadius.mdR,
                          ),
                          child: Icon(Icons.swap_horiz_rounded, color: context.accentGreen, size: 24),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Modo Dual: Cambiar a YOER',
                                style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Ofrece tus propios servicios y usa el Radar GPS para encontrar trabajo en tu municipio.',
                                style: context.textTheme.bodySmall?.copyWith(color: context.textPrimary),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.accentGreen),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Mis publicaciones recientes
              Row(
                children: [
                  Text(
                    'MIS PUBLICACIONES Y COMUNIDAD',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.clientSocial),
                    child: const Text('Ir a Comunidad →'),
                  ),
                ],
              ),
              myPostsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => const SizedBox.shrink(),
                data: (posts) => posts.isEmpty
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Row(
                            children: [
                              Icon(Icons.dynamic_feed_outlined, color: context.accentGreen),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Sigue a tus YOERs favoritos como YoFan y comparte tus experiencias.',
                                  style: context.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        children: posts
                            .take(2)
                            .map((p) => Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                  child: SocialPostCard(post: p, showFollowButton: false),
                                ))
                            .toList(),
                      ),
              ),

              const SizedBox(height: AppSpacing.xl),

              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _tile(context, Icons.person_outline_rounded, 'Editar perfil',
                        () => context.push(AppRoutes.editProfile)),
                    const Divider(height: 1),
                    _tile(context, Icons.credit_card_outlined, 'Métodos de pago',
                        () => context.push(AppRoutes.paymentMethods)),
                    const Divider(height: 1),
                    _tile(context, Icons.notifications_outlined, 'Notificaciones',
                        () => context.push(AppRoutes.notifications)),
                    const Divider(height: 1),
                    _tile(context, Icons.report_gmailerrorred_outlined, 'Amonestaciones',
                        () => context.push(AppRoutes.sanctions)),
                    const Divider(height: 1),
                    _tile(context, Icons.privacy_tip_outlined, 'Aviso de Privacidad, Ajustes y Ayuda',
                        () => context.push(AppRoutes.settings)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                clipBehavior: Clip.antiAlias,
                child: _tile(context, Icons.logout_rounded, 'Cerrar sesión', () async {
                  await ref.read(authViewModelProvider.notifier).logout();
                  if (context.mounted) context.go(AppRoutes.welcome);
                }, color: context.colors.error),
              ),
              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        ),
      ),
    );
  }

  void _showSwitchDialog(BuildContext context, WidgetRef ref) {
    AppAlertDialog.show(
      context,
      type: AlertType.info,
      title: '¿Cambiar a modo YOER?',
      message:
          'Activarás tu panel de prestador (YOER) para publicar tus servicios y buscar tareas cercanas en el Radar Municipal. '
          'Podrás volver al modo Cliente cuando quieras.',
      actionLabel: 'Ir a Modo YOER',
      onAction: () async {
        final ok = await ref.read(authViewModelProvider.notifier).switchUserType();
        if (ok && context.mounted) {
          context.go(AppRoutes.yoerHome);
          showAppSnackBar(context, '¡Cambiaste a modo YOER!');
        } else if (context.mounted) {
          final err = ref.read(authViewModelProvider).error;
          showAppErrorDialog(
            context,
            title: 'Error al cambiar modo',
            message: err ?? 'No se pudo cambiar el modo de cuenta.',
          );
        }
      },
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md + 2),
        child: Row(children: [
          Icon(icon, color: color ?? context.accentGreen, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyMedium?.copyWith(
                color: color ?? context.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (color == null)
            Icon(Icons.arrow_forward_ios_rounded, size: 13, color: context.textHint),
        ]),
      ),
    );
  }
}
