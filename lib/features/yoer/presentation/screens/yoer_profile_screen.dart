import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../../shared/widgets/app_alert_dialog.dart';
import '../../../../core/utils/crypto_utils.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../social/presentation/viewmodels/social_viewmodel.dart';
import '../../../social/presentation/widgets/social_post_card.dart';
import '../../../social/presentation/widgets/yo_fan_header_card.dart';

class YoerProfileScreen extends ConsumerWidget {
  const YoerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final myPostsAsync = user != null
        ? ref.watch(userPostsProvider((authorId: user.id, viewerId: user.id)))
        : const AsyncValue<List<SocialPostEntity>>.data([]);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: const Text('Mi Perfil YOER'),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Ver mi perfil público',
              onPressed: () => context.push(AppRoutes.publicProfilePath(user.id)),
              icon: const Icon(Icons.visibility_outlined),
            ),
          IconButton(
            tooltip: 'Editar perfil',
            onPressed: () => context.push(AppRoutes.editProfile),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: AppSpacing.sm),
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

              // Selector rápido Modo Dual: YOER <-> Cliente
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
                                'Modo Dual: Cambiar a Cliente',
                                style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Publica tareas o contrata a otros YOERs (recuerda: no puedes postularte a tus propias tareas).',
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

              // Mis Publicaciones Recientes (Red Social)
              Row(
                children: [
                  Text(
                    'MIS PUBLICACIONES RECIENTES',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.yoerSocial),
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
                              Icon(Icons.add_a_photo_outlined, color: context.accentGreen),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Comparte fotos de tus trabajos para ganar más YoFans y clientes.',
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

              // Contacto cifrado
              if (user?.phoneNumber != null && user!.phoneNumber!.isNotEmpty) ...[
                _infoRow(context, Icons.phone_outlined, CryptoUtils.maskPhoneNumber(user.phoneNumber!)),
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.accentGreenBg,
                    borderRadius: AppRadius.mdR,
                    border: Border.all(color: context.accentGreen.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.security_rounded, color: context.accentGreen, size: 18),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Teléfono cifrado y protegido conforme a nuestro Aviso de Privacidad LFPDPPP.',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (user != null) _infoRow(context, Icons.mail_outline_rounded, user.email),

              const SizedBox(height: AppSpacing.lg),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _actionTile(context, Icons.person_outline_rounded, 'Editar perfil',
                        () => context.push(AppRoutes.editProfile)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.store_outlined, 'Mi portafolio (Vitrina de servicios)',
                        () => context.push(AppRoutes.yoerVitrina)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.emoji_events_outlined, 'Insignias',
                        () => context.push(AppRoutes.badges)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.leaderboard_outlined, 'Ranking Top YOERs',
                        () => context.push(AppRoutes.ranking)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.account_balance_wallet_outlined, 'YOER Cash (Billetera)',
                        () => context.push(AppRoutes.yoerWallet)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.volunteer_activism_outlined, 'Voluntariado',
                        () => context.push(AppRoutes.volunteering)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.star_border_rounded, 'Modo Artista / Talento',
                        () => context.push(AppRoutes.artistMode)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.notifications_outlined, 'Notificaciones',
                        () => context.push(AppRoutes.notifications)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.report_gmailerrorred_outlined, 'Amonestaciones',
                        () => context.push(AppRoutes.sanctions)),
                    const Divider(height: 1),
                    _actionTile(context, Icons.privacy_tip_outlined, 'Aviso de Privacidad, Ajustes y Ayuda',
                        () => context.push(AppRoutes.settings)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                clipBehavior: Clip.antiAlias,
                child: _actionTile(context, Icons.logout_rounded, 'Cerrar sesión', () async {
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
      title: '¿Cambiar a modo Cliente?',
      message:
          'Pasarás al modo Cliente para publicar tareas o contratar servicios. '
          'Podrás regresar a modo YOER en cualquier momento (nota: por transparencia no podrás postularte a las tareas que tú mismo publiques).',
      actionLabel: 'Ir a Modo Cliente',
      onAction: () async {
        final ok = await ref.read(authViewModelProvider.notifier).switchUserType();
        if (ok && context.mounted) {
          context.go(AppRoutes.clientHome);
          showAppSnackBar(context, '¡Cambiaste a modo Cliente!');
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

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Row(children: [
        Icon(icon, color: context.accentGreen, size: 18),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: Text(text, style: context.textTheme.bodyMedium?.copyWith(fontSize: 13.5)),
        ),
      ]),
    );
  }

  Widget _actionTile(BuildContext context, IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md + 2),
        child: Row(children: [
          Icon(icon, color: color ?? context.accentGreen, size: 20),
          const SizedBox(width: AppSpacing.md + 2),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyMedium?.copyWith(
                color: color ?? context.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (color == null) Icon(Icons.arrow_forward_ios_rounded, size: 13, color: context.textHint),
        ]),
      ),
    );
  }
}
