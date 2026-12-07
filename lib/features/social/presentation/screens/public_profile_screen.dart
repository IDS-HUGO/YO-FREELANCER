// ============================================================================
// YO-FREELANCER — PERFIL PÚBLICO SOCIAL (CLIENTE <-> YOER, YOFANS, RESEÑAS)
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../services/domain/entities/service_entity.dart';
import '../../../services/domain/repositories/service_repository.dart';
import '../../../../app/di/injection.dart';
import '../viewmodels/social_viewmodel.dart';
import '../widgets/rate_work_sheet.dart';
import '../widgets/social_post_card.dart';
import '../widgets/yo_fan_header_card.dart';

class PublicProfileScreen extends ConsumerStatefulWidget {
  final String userId;

  const PublicProfileScreen({
    super.key,
    required this.userId,
  });

  @override
  ConsumerState<PublicProfileScreen> createState() => _PublicProfileScreenState();
}

class _PublicProfileScreenState extends ConsumerState<PublicProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  UserEntity? _profileUser;
  List<ServiceEntity> _userServices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final ds = ref.read(socialDataSourceProvider);
    final profile = await ds.getUserProfile(widget.userId);
    List<ServiceEntity> services = [];
    try {
      final repo = getIt<ServiceRepository>();
      final res = await repo.getServicesByYoer(widget.userId);
      services = res.where((s) => s.isActive).toList();
    } catch (_) {}

    if (mounted) {
      setState(() {
        _profileUser = profile;
        _userServices = services;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    if (_loading) {
      return Scaffold(
        backgroundColor: context.bg,
        appBar: AppBar(title: const Text('Perfil')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_profileUser == null) {
      return Scaffold(
        backgroundColor: context.bg,
        appBar: AppBar(title: const Text('Perfil')),
        body: Center(
          child: Text('No se encontró este perfil', style: context.textTheme.bodyMedium),
        ),
      );
    }

    final target = _profileUser!;
    final isOwn = currentUser?.id == target.id;
    final postsAsync = ref.watch(userPostsProvider((
      authorId: target.id,
      viewerId: currentUser?.id,
    )));
    final reviewsAsync = ref.watch(userReviewsProvider(target.id));

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: Text('@${target.username}'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
      ),
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.md),
              child: YoFanHeaderCard(
                profileUser: target,
                onCreatePostTap: isOwn
                    ? () async {
                        final ok = await CreateSocialPostSheet.show(context);
                        if (ok == true) {
                          ref.invalidate(userPostsProvider((
                            authorId: target.id,
                            viewerId: currentUser?.id,
                          )));
                        }
                      }
                    : null,
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverTabHeader(
              color: context.bg,
              tabBar: TabBar(
                controller: _tab,
                indicatorColor: context.accentGreen,
                labelColor: context.accentGreen,
                unselectedLabelColor: context.textSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                tabs: const [
                  Tab(icon: Icon(Icons.grid_on_rounded, size: 18), text: 'Publicaciones'),
                  Tab(icon: Icon(Icons.star_outline_rounded, size: 18), text: 'Calificaciones'),
                  Tab(icon: Icon(Icons.storefront_outlined, size: 18), text: 'Servicios'),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tab,
          children: [
            // 1. Publicaciones del perfil
            postsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(child: Text('Error al cargar publicaciones')),
              data: (posts) => posts.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        child: Text(
                          'Aún no hay publicaciones en este perfil.',
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      itemCount: posts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, i) => SocialPostCard(
                        post: posts[i],
                        showFollowButton: false,
                        onChanged: () => ref.invalidate(userPostsProvider((
                          authorId: target.id,
                          viewerId: currentUser?.id,
                        ))),
                      ),
                    ),
            ),

            // 2. Calificaciones y Reseñas de Trabajos
            reviewsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(child: Text('Error al cargar calificaciones')),
              data: (reviews) => ListView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                children: [
                  if (!isOwn && currentUser != null) ...[
                    OutlinedButton.icon(
                      onPressed: () async {
                        final rated = await RateWorkSheet.show(
                          context,
                          reviewedUserId: target.id,
                          reviewedUserName: target.fullName,
                          workTitle: 'Colaboración en YO FREELANCER',
                        );
                        if (rated == true) _load();
                      },
                      icon: const Icon(Icons.star_rounded, size: 18),
                      label: const Text('Calificar trabajo con este usuario'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (reviews.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
                      child: Center(
                        child: Text(
                          'Aún no tiene calificaciones registradas.',
                          style: context.textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    ...reviews.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => context.push('/profile/${r.reviewerId}'),
                                      child: UserAvatar(
                                        imageUrl: r.reviewerImageUrl,
                                        initials: r.reviewerName.isNotEmpty
                                            ? r.reviewerName[0].toUpperCase()
                                            : '?',
                                        size: 36,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(r.reviewerName, style: context.textTheme.titleSmall),
                                          Text(
                                            '${r.reviewerRole == 'YOER' ? 'YOER' : 'Cliente'} · ${timeago.format(r.createdAt, locale: 'es')}',
                                            style: context.textTheme.labelSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      children: List.generate(
                                        5,
                                        (idx) => Icon(
                                          idx < r.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                                          size: 16,
                                          color: const Color(0xFFFFB300),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (r.comment.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    r.comment,
                                    style: context.textTheme.bodyMedium?.copyWith(
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // 3. Servicios activos del usuario
            _userServices.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Text(
                        'Sin servicios activos en su vitrina.',
                        style: context.textTheme.bodyMedium,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    itemCount: _userServices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                    itemBuilder: (_, i) {
                      final s = _userServices[i];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(AppSpacing.md),
                          onTap: () => context.push('/service/${s.id}'),
                          leading: CircleAvatar(
                            backgroundColor: context.accentGreenBg,
                            child: Text(s.category.emoji),
                          ),
                          title: Text(s.title, style: context.textTheme.titleSmall),
                          subtitle: Text(
                            s.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall,
                          ),
                          trailing: Text(
                            s.priceLabel,
                            style: TextStyle(
                              color: context.accentGreen,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

class _SliverTabHeader extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color color;

  _SliverTabHeader({required this.tabBar, required this.color});

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: color,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabHeader oldDelegate) =>
      oldDelegate.color != color || oldDelegate.tabBar != tabBar;
}
