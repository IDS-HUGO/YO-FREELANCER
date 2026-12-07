// ============================================================================
// YO-FREELANCER — TARJETA DE PERFIL SOCIAL "SER YOFAN / YOFANS" (IMAGEN 1)
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../viewmodels/social_viewmodel.dart';

/// Cabecera de perfil social inspirada directamente en el boceto de referencia:
///   - Bio destacada arriba ("Soy cortador de jamones")
///   - Izquierda: "Perfil" / Nombre completo + @usuario + rol + calificación
///   - Centro: "—"
///   - Derecha: Botón "(+) ser yo fan" (o "+ Publicar" si es perfil propio)
///              y debajo contador grande "{N} yofans." + "{M} siguiendo"
class YoFanHeaderCard extends ConsumerStatefulWidget {
  final UserEntity profileUser;
  final VoidCallback? onCreatePostTap;

  const YoFanHeaderCard({
    super.key,
    required this.profileUser,
    this.onCreatePostTap,
  });

  @override
  ConsumerState<YoFanHeaderCard> createState() => _YoFanHeaderCardState();
}

class _YoFanHeaderCardState extends ConsumerState<YoFanHeaderCard> {
  bool _toggling = false;

  Future<void> _handleToggleYoFan(String viewerId) async {
    if (_toggling) return;
    setState(() => _toggling = true);
    try {
      await ref.read(socialFeedViewModelProvider.notifier).toggleYoFan(
            followerId: viewerId,
            followingId: widget.profileUser.id,
          );
      ref.invalidate(profileSocialStatsProvider((
        targetId: widget.profileUser.id,
        viewerId: viewerId,
      )));
      ref.invalidate(profileSocialStatsProvider((
        targetId: viewerId,
        viewerId: viewerId,
      )));
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  void _openYoFansSheet(BuildContext context, {required bool initialFollowers}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _YoFansListSheet(
        targetUserId: widget.profileUser.id,
        targetUserName: widget.profileUser.fullName,
        initialTab: initialFollowers ? 0 : 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isOwnProfile = currentUser?.id == widget.profileUser.id;
    final statsAsync = ref.watch(profileSocialStatsProvider((
      targetId: widget.profileUser.id,
      viewerId: currentUser?.id,
    )));

    final stats = statsAsync.valueOrNull ?? const ProfileSocialStats();
    final formattedFans = NumberFormat.decimalPattern('es_MX').format(stats.yoFansCount);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: AppRadius.xlR,
        border: Border.all(color: context.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.25 : 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fila superior: Foto + Bio ("Soy cortador de jamones")
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              UserAvatar(
                imageUrl: widget.profileUser.profileImageUrl,
                initials: widget.profileUser.initials,
                size: 68,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: context.accentGreenBg,
                            borderRadius: AppRadius.pillR,
                            border: Border.all(color: context.accentGreen.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            widget.profileUser.isYoer ? '🔧 YOER' : '🛒 CLIENTE',
                            style: TextStyle(
                              color: context.accentGreen,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RatingStars(rating: widget.profileUser.rating, size: 15),
                        const SizedBox(width: 4),
                        Text(
                          '(${widget.profileUser.totalReviews})',
                          style: context.textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      (widget.profileUser.bio != null && widget.profileUser.bio!.trim().isNotEmpty)
                          ? widget.profileUser.bio!
                          : (widget.profileUser.isYoer
                              ? 'Especialista listo para ayudarte en YO FREELANCER'
                              : 'Miembro de la comunidad YO FREELANCER'),
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.textPrimary,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Bloque central fiel al boceto:
          // Izquierda: Perfil / Nombre   —   Derecha: (+) ser yo fan / 1284 yofans.
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Izquierda: Perfil + Nombre
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PERFIL',
                      style: TextStyle(
                        color: context.accentGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.profileUser.fullName,
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${widget.profileUser.username}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // Guion separador central del boceto
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Container(
                  width: 16,
                  height: 2.2,
                  decoration: BoxDecoration(
                    color: context.border,
                    borderRadius: AppRadius.pillR,
                  ),
                ),
              ),

              // Derecha: Botón (+) ser yo fan + contador yofans.
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!isOwnProfile && currentUser != null)
                      _YoFanActionButton(
                        isYoFan: stats.isYoFan,
                        loading: _toggling,
                        onTap: () => _handleToggleYoFan(currentUser.id),
                      )
                    else if (!isOwnProfile && currentUser == null)
                      _YoFanActionButton(
                        isYoFan: false,
                        loading: false,
                        onTap: () => context.push(AppRoutes.login),
                      )
                    else if (widget.onCreatePostTap != null)
                      FilledButton.tonalIcon(
                        onPressed: widget.onCreatePostTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: context.accentGreenBg,
                          foregroundColor: context.accentGreen,
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        ),
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                        label: const Text(
                          'Publicar',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                        ),
                      ),

                    const SizedBox(height: 8),

                    // Contadores interactivos: YoFans + Siguiendo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkWell(
                          borderRadius: AppRadius.smR,
                          onTap: () => _openYoFansSheet(context, initialFollowers: true),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formattedFans,
                                  style: context.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: context.textPrimary,
                                    height: 1.05,
                                  ),
                                ),
                                Text(
                                  'yofans.',
                                  style: TextStyle(
                                    color: context.accentGreen,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(width: 1, height: 26, color: context.border),
                        const SizedBox(width: 10),
                        InkWell(
                          borderRadius: AppRadius.smR,
                          onTap: () => _openYoFansSheet(context, initialFollowers: false),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${stats.followingCount}',
                                  style: context.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: context.textPrimary,
                                    height: 1.05,
                                  ),
                                ),
                                Text(
                                  'siguiendo',
                                  style: TextStyle(
                                    color: context.textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),
          Divider(color: context.accentGreen.withValues(alpha: 0.4), thickness: 1.4),
          const SizedBox(height: AppSpacing.sm),

          // Barra resumen inferior bajo la línea divisoria
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniMetric(context, Icons.grid_view_rounded, '${stats.postsCount} posts'),
              _miniMetric(context, Icons.work_outline_rounded, '${widget.profileUser.completedJobs} trabajos'),
              if (widget.profileUser.city != null && widget.profileUser.city!.isNotEmpty)
                _miniMetric(context, Icons.location_on_outlined, widget.profileUser.city!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniMetric(BuildContext context, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: context.accentGreen),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: context.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _YoFanActionButton extends StatelessWidget {
  final bool isYoFan;
  final bool loading;
  final VoidCallback onTap;

  const _YoFanActionButton({
    required this.isYoFan,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isYoFan) {
      return OutlinedButton.icon(
        onPressed: loading ? null : onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 38),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          backgroundColor: context.accentGreenBg,
          side: BorderSide(color: context.accentGreen, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.pillR),
        ),
        icon: Icon(Icons.check_circle_rounded, size: 17, color: context.accentGreen),
        label: Text(
          'Eres YoFan',
          style: TextStyle(
            color: context.accentGreen,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return FilledButton.icon(
      onPressed: loading ? null : onTap,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.pillR),
      ),
      icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
      label: const Text(
        'ser yo fan',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _YoFansListSheet extends ConsumerStatefulWidget {
  final String targetUserId;
  final String targetUserName;
  final int initialTab;

  const _YoFansListSheet({
    required this.targetUserId,
    required this.targetUserName,
    this.initialTab = 0,
  });

  @override
  ConsumerState<_YoFansListSheet> createState() => _YoFansListSheetState();
}

class _YoFansListSheetState extends ConsumerState<_YoFansListSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  List<SocialUserSummary> _yoFans = [];
  List<SocialUserSummary> _following = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final ds = ref.read(socialDataSourceProvider);
    final results = await Future.wait([
      ds.getYoFans(widget.targetUserId),
      ds.getFollowing(widget.targetUserId),
    ]);
    if (mounted) {
      setState(() {
        _yoFans = results[0];
        _following = results[1];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (_, scrollCtrl) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(color: context.border, borderRadius: AppRadius.pillR),
          ),
          const SizedBox(height: 12),
          Text(
            widget.targetUserName,
            style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          TabBar(
            controller: _tab,
            indicatorColor: context.accentGreen,
            labelColor: context.accentGreen,
            unselectedLabelColor: context.textSecondary,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            tabs: [
              Tab(text: 'YoFans (${_yoFans.length})'),
              Tab(text: 'Siguiendo (${_following.length})'),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tab,
                    children: [
                      _buildUserList(_yoFans, scrollCtrl, 'Aún no tiene YoFans'),
                      _buildUserList(_following, scrollCtrl, 'Aún no sigue ningún perfil'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList(
    List<SocialUserSummary> users,
    ScrollController ctrl,
    String emptyMsg,
  ) {
    if (users.isEmpty) {
      return Center(
        child: Text(emptyMsg, style: context.textTheme.bodyMedium),
      );
    }
    return ListView.separated(
      controller: ctrl,
      padding: const EdgeInsets.all(AppSpacing.xl),
      itemCount: users.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final u = users[i];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          onTap: () {
            Navigator.pop(context);
            context.push(AppRoutes.publicProfilePath(u.id));
          },
          leading: UserAvatar(
            imageUrl: u.profileImageUrl,
            initials: u.initials,
            size: 44,
          ),
          title: Text(u.fullName, style: context.textTheme.titleSmall),
          subtitle: Text(
            '@${u.username} · ${u.userType == 'YOER' ? 'YOER' : 'Cliente'}',
            style: context.textTheme.bodySmall,
          ),
          trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textHint),
        );
      },
    );
  }
}
