// ============================================================================
// YO-FREELANCER — MURO COMUNIDAD Y RED SOCIAL "YOFANS"
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../viewmodels/social_viewmodel.dart';
import '../widgets/social_post_card.dart';

class SocialFeedScreen extends ConsumerStatefulWidget {
  const SocialFeedScreen({super.key});

  @override
  ConsumerState<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends ConsumerState<SocialFeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final user = ref.read(currentUserProvider);
    await ref.read(socialFeedViewModelProvider.notifier).loadFeed(viewerId: user?.id);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final state = ref.watch(socialFeedViewModelProvider);

    ref.listen<SocialFeedState>(socialFeedViewModelProvider, (prev, next) {
      if (next.successMessage != null && next.successMessage != prev?.successMessage) {
        showAppSnackBar(context, next.successMessage!);
        ref.read(socialFeedViewModelProvider.notifier).clearMessages();
      }
      if (next.error != null && next.error != prev?.error) {
        showAppSnackBar(context, next.error!, isError: true);
        ref.read(socialFeedViewModelProvider.notifier).clearMessages();
      }
    });

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: const Text('Comunidad YoFans'),
        actions: [
          IconButton(
            tooltip: 'Actualizar publicaciones',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: context.accentGreen,
          labelColor: context.accentGreen,
          unselectedLabelColor: context.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          tabs: const [
            Tab(text: 'Comunidad'),
            Tab(text: 'Siguiendo (YoFans)'),
          ],
        ),
      ),
      floatingActionButton: user != null
          ? FloatingActionButton.extended(
              backgroundColor: context.accentGreen,
              foregroundColor: context.isDark ? const Color(0xFF041707) : Colors.white,
              onPressed: () async {
                final created = await CreateSocialPostSheet.show(context);
                if (created == true) _refresh();
              },
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Publicar', style: TextStyle(fontWeight: FontWeight.w800)),
            )
          : null,
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tab,
                children: [
                  _buildFeedList(
                    context,
                    posts: state.communityPosts,
                    suggested: state.suggestedUsers,
                    emptyTitle: 'Sé el primero en publicar',
                    emptySubtitle:
                        'Comparte fotos de tus trabajos realizados, recomendaciones o proyectos con toda la comunidad.',
                  ),
                  _buildFeedList(
                    context,
                    posts: state.followingPosts,
                    suggested: state.suggestedUsers,
                    emptyTitle: 'Sigue perfiles con "+ ser yo fan"',
                    emptySubtitle:
                        'Aquí aparecerán las publicaciones tanto de YOERs como de Clientes de los que eres YoFan.',
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFeedList(
    BuildContext context, {
    required List<SocialPostEntity> posts,
    required List<SocialUserSummary> suggested,
    required String emptyTitle,
    required String emptySubtitle,
  }) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.huge + 40,
        ),
        children: [
          // Carrusel horizontal para descubrir Clientes y YOERs y hacerse su YoFan
          if (suggested.isNotEmpty) ...[
            Text(
              'DESCUBRE PERFILES · HAZTE YOFAN',
              style: TextStyle(
                color: context.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: suggested.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                itemBuilder: (_, i) {
                  final u = suggested[i];
                  return SizedBox(
                    width: 144,
                    child: Card(
                      child: InkWell(
                        borderRadius: AppRadius.xlR,
                        onTap: () => context.push(AppRoutes.publicProfilePath(u.id)),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              UserAvatar(
                                imageUrl: u.profileImageUrl,
                                initials: u.initials,
                                size: 42,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                u.fullName,
                                style: context.textTheme.labelLarge?.copyWith(fontSize: 12.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                u.userType == 'YOER' ? '🔧 YOER' : '🛒 Cliente',
                                style: TextStyle(
                                  color: context.accentGreen,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          if (posts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.huge),
              child: Column(
                children: [
                  Icon(Icons.dynamic_feed_rounded, size: 58, color: context.accentGreen),
                  const SizedBox(height: AppSpacing.md),
                  Text(emptyTitle, style: context.textTheme.titleMedium, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    emptySubtitle,
                    style: context.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...posts.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: SocialPostCard(
                  post: p,
                  onChanged: _refresh,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
