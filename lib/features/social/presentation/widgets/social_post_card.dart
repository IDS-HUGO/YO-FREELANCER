// ============================================================================
// YO-FREELANCER — TARJETA DE PUBLICACIÓN SOCIAL, COMENTARIOS Y COMPOSITOR
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../app/router/app_routes.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../../shared/widgets/main_scaffold.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../legal/domain/privacy_notices.dart';
import '../../../legal/presentation/widgets/privacy_consent_sheet.dart';
import '../../../services/domain/entities/service_entity.dart' show ServiceCategory;
import '../viewmodels/social_viewmodel.dart';

class SocialPostCard extends ConsumerWidget {
  final SocialPostEntity post;
  final bool showFollowButton;
  final VoidCallback? onChanged;

  const SocialPostCard({
    super.key,
    required this.post,
    this.showFollowButton = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isMine = currentUser?.id == post.authorId;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera del autor
            Row(
              children: [
                GestureDetector(
                  onTap: () => context.push(AppRoutes.publicProfilePath(post.authorId)),
                  child: UserAvatar(
                    imageUrl: post.authorImageUrl,
                    initials: post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?',
                    size: 42,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push(AppRoutes.publicProfilePath(post.authorId)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                post.authorName,
                                style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: context.accentGreenBg,
                                borderRadius: AppRadius.pillR,
                              ),
                              child: Text(
                                post.authorRole == 'YOER' ? 'YOER' : 'Cliente',
                                style: TextStyle(
                                  color: context.accentGreen,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '@${post.authorUsername} · ${timeago.format(post.createdAt, locale: 'es')}',
                          style: context.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ),
                if (showFollowButton && !isMine && currentUser != null)
                  TextButton.icon(
                    onPressed: () async {
                      await ref.read(socialFeedViewModelProvider.notifier).toggleYoFan(
                            followerId: currentUser.id,
                            followingId: post.authorId,
                          );
                      ref.invalidate(profileSocialStatsProvider((
                        targetId: post.authorId,
                        viewerId: currentUser.id,
                      )));
                      onChanged?.call();
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                      backgroundColor: post.isFollowingAuthor ? Colors.transparent : context.accentGreenBg,
                      shape: RoundedRectangleBorder(borderRadius: AppRadius.pillR),
                    ),
                    icon: Icon(
                      post.isFollowingAuthor
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                      size: 15,
                      color: context.accentGreen,
                    ),
                    label: Text(
                      post.isFollowingAuthor ? 'YoFan' : 'ser yo fan',
                      style: TextStyle(
                        color: context.accentGreen,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  )
                else if (isMine)
                  IconButton(
                    tooltip: 'Eliminar publicación',
                    onPressed: () async {
                      await ref.read(socialFeedViewModelProvider.notifier).removePost(
                            post.id,
                            currentUser!.id,
                          );
                      ref.invalidate(userPostsProvider((
                        authorId: currentUser.id,
                        viewerId: currentUser.id,
                      )));
                      onChanged?.call();
                    },
                    icon: Icon(Icons.delete_outline_rounded, size: 18, color: context.textHint),
                  ),
              ],
            ),

            if (post.category != null && post.category!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: context.cardInner,
                  borderRadius: AppRadius.pillR,
                ),
                child: Text(
                  '#${post.category}',
                  style: TextStyle(
                    color: context.accentGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.md),
            Text(
              post.content,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.textPrimary,
                height: 1.45,
                fontSize: 14.5,
              ),
            ),

            if (post.imageUrl != null && post.imageUrl!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: AppRadius.lgR,
                child: Image.network(
                  post.imageUrl!,
                  width: double.infinity,
                  height: 210,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),

            // Barra de interacción: Me gusta + Comentarios + Ver perfil
            Row(
              children: [
                InkWell(
                  borderRadius: AppRadius.pillR,
                  onTap: currentUser == null
                      ? () => context.push(AppRoutes.login)
                      : () async {
                          await ref.read(socialFeedViewModelProvider.notifier).toggleLike(
                                post.id,
                                currentUser.id,
                              );
                          onChanged?.call();
                        },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          post.isLikedByMe ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 20,
                          color: post.isLikedByMe ? AppTheme.alertRedLight : context.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.likesCount}',
                          style: TextStyle(
                            color: post.isLikedByMe ? AppTheme.alertRedLight : context.textSecondary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                InkWell(
                  borderRadius: AppRadius.pillR,
                  onTap: () => SocialCommentsSheet.show(context, post: post),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        Icon(Icons.mode_comment_outlined, size: 19, color: context.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          '${post.commentsCount} comentarios',
                          style: TextStyle(
                            color: context.textSecondary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                InkWell(
                  borderRadius: AppRadius.pillR,
                  onTap: () => context.push(AppRoutes.publicProfilePath(post.authorId)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text(
                      'Ver perfil →',
                      style: TextStyle(
                        color: context.accentGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CreateSocialPostSheet extends ConsumerStatefulWidget {
  const CreateSocialPostSheet({super.key});

  static Future<bool?> show(BuildContext context) async {
    final okPrivacy = await PrivacyConsentHelper.ensureAccepted(
      context,
      scope: PrivacyScope.socialPost,
    );
    if (!okPrivacy || !context.mounted) return false;

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const CreateSocialPostSheet(),
    );
  }

  @override
  ConsumerState<CreateSocialPostSheet> createState() => _CreateSocialPostSheetState();
}

class _CreateSocialPostSheetState extends ConsumerState<CreateSocialPostSheet> {
  final _contentCtrl = TextEditingController();
  ServiceCategory? _category;
  String? _pickedImagePath;
  bool _publishing = false;

  @override
  void dispose() {
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 82);
      if (xfile != null && mounted) {
        setState(() => _pickedImagePath = xfile.path);
      }
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, 'No se pudo seleccionar la imagen', isError: true);
      }
    }
  }

  Future<void> _publish() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    if (_contentCtrl.text.trim().isEmpty) {
      showAppSnackBar(context, 'Escribe algo para publicar', isError: true);
      return;
    }

    setState(() => _publishing = true);
    final ok = await ref.read(socialFeedViewModelProvider.notifier).publishPost(
          authorId: user.id,
          authorName: user.fullName,
          authorUsername: user.username,
          authorImageUrl: user.profileImageUrl,
          authorRole: user.isYoer ? 'YOER' : 'CLIENT',
          content: _contentCtrl.text.trim(),
          imageFilePath: _pickedImagePath,
          category: _category?.displayName,
        );

    ref.invalidate(userPostsProvider((authorId: user.id, viewerId: user.id)));
    ref.invalidate(profileSocialStatsProvider((targetId: user.id, viewerId: user.id)));

    if (!mounted) return;
    setState(() => _publishing = false);
    if (ok) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xxl,
          MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Nueva publicación', style: context.textTheme.titleLarge),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _contentCtrl,
                maxLines: 4,
                style: TextStyle(color: context.textPrimary),
                decoration: InputDecoration(
                  hintText: user?.isYoer == true
                      ? 'Muestra un trabajo recién terminado, tip profesional o disponibilidad...'
                      : 'Comparte una recomendación, proyecto o lo que buscas en tu zona...',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ServiceCategory?>(
                initialValue: _category,
                dropdownColor: context.surface,
                decoration: const InputDecoration(labelText: 'Etiqueta / Categoría (opcional)'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('General Comunidad')),
                  ...ServiceCategory.values.map(
                    (c) => DropdownMenuItem(value: c, child: Text('${c.emoji} ${c.displayName}')),
                  ),
                ],
                onChanged: (v) => setState(() => _category = v),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickPhoto,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(_pickedImagePath == null ? 'Agregar foto' : 'Foto lista ✓'),
                  ),
                  if (_pickedImagePath != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => setState(() => _pickedImagePath = null),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _publishing ? null : _publish,
                  icon: _publishing
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.colors.onPrimary,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(_publishing ? 'Publicando...' : 'Publicar en Comunidad'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SocialCommentsSheet extends ConsumerStatefulWidget {
  final SocialPostEntity post;
  const SocialCommentsSheet({super.key, required this.post});

  static Future<void> show(BuildContext context, {required SocialPostEntity post}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SocialCommentsSheet(post: post),
    );
  }

  @override
  ConsumerState<SocialCommentsSheet> createState() => _SocialCommentsSheetState();
}

class _SocialCommentsSheetState extends ConsumerState<SocialCommentsSheet> {
  final _ctrl = TextEditingController();
  List<SocialCommentEntity> _comments = [];
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final items = await ref.read(socialDataSourceProvider).getComments(widget.post.id);
    if (mounted) {
      setState(() {
        _comments = items;
        _loading = false;
      });
    }
  }

  Future<void> _send() async {
    final user = ref.read(currentUserProvider);
    if (user == null || _ctrl.text.trim().isEmpty || _sending) return;

    setState(() => _sending = true);
    final added = await ref.read(socialDataSourceProvider).addComment(
          postId: widget.post.id,
          authorId: user.id,
          authorName: user.fullName,
          authorImageUrl: user.profileImageUrl,
          content: _ctrl.text.trim(),
        );
    _ctrl.clear();
    if (mounted) {
      setState(() {
        _comments = [..._comments, added];
        _sending = false;
      });
      ref.read(socialFeedViewModelProvider.notifier).loadFeed(viewerId: user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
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
            Text('Comentarios (${_comments.length})', style: context.textTheme.titleMedium),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _comments.isEmpty
                      ? Center(
                          child: Text(
                            'Sé el primero en comentar esta publicación',
                            style: context.textTheme.bodyMedium,
                          ),
                        )
                      : ListView.separated(
                          controller: scrollCtrl,
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          itemCount: _comments.length,
                          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                          itemBuilder: (_, i) {
                            final c = _comments[i];
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                    context.push(AppRoutes.publicProfilePath(c.authorId));
                                  },
                                  child: UserAvatar(
                                    imageUrl: c.authorImageUrl,
                                    initials: c.authorName.isNotEmpty ? c.authorName[0].toUpperCase() : '?',
                                    size: 34,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    decoration: BoxDecoration(
                                      color: context.card,
                                      borderRadius: AppRadius.mdR,
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                c.authorName,
                                                style: context.textTheme.labelLarge?.copyWith(fontSize: 12.5),
                                              ),
                                            ),
                                            Text(
                                              timeago.format(c.createdAt, locale: 'es'),
                                              style: context.textTheme.labelSmall?.copyWith(fontSize: 10),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          c.content,
                                          style: context.textTheme.bodySmall?.copyWith(
                                            color: context.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
            ),
            if (user != null)
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.surface,
                  border: Border(top: BorderSide(color: context.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          decoration: const InputDecoration(
                            hintText: 'Escribe un comentario...',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _sending ? null : _send,
                        style: IconButton.styleFrom(
                          backgroundColor: context.accentGreen,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.send_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
