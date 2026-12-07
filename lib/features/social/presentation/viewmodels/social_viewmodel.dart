// ============================================================================
// YO-FREELANCER — VIEWMODEL DE RED SOCIAL YOFANS Y PUBLICACIONES
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/datasources/social_remote_datasource.dart';

export '../../data/datasources/social_remote_datasource.dart';

class SocialFeedState {
  final bool isLoading;
  final List<SocialPostEntity> communityPosts;
  final List<SocialPostEntity> followingPosts;
  final List<SocialUserSummary> suggestedUsers;
  final String? error;
  final String? successMessage;

  const SocialFeedState({
    this.isLoading = false,
    this.communityPosts = const [],
    this.followingPosts = const [],
    this.suggestedUsers = const [],
    this.error,
    this.successMessage,
  });

  SocialFeedState copyWith({
    bool? isLoading,
    List<SocialPostEntity>? communityPosts,
    List<SocialPostEntity>? followingPosts,
    List<SocialUserSummary>? suggestedUsers,
    String? error,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return SocialFeedState(
      isLoading: isLoading ?? this.isLoading,
      communityPosts: communityPosts ?? this.communityPosts,
      followingPosts: followingPosts ?? this.followingPosts,
      suggestedUsers: suggestedUsers ?? this.suggestedUsers,
      error: clearError ? null : (error ?? this.error),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

class SocialFeedViewModel extends StateNotifier<SocialFeedState> {
  final SocialRemoteDataSource _ds;

  SocialFeedViewModel(this._ds) : super(const SocialFeedState());

  Future<void> loadFeed({String? viewerId}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        _ds.getFeedPosts(viewerId: viewerId, onlyFollowing: false),
        if (viewerId != null)
          _ds.getFeedPosts(viewerId: viewerId, onlyFollowing: true)
        else
          Future.value(<SocialPostEntity>[]),
        _ds.getSuggestedUsers(excludeUserId: viewerId),
      ]);

      state = state.copyWith(
        isLoading: false,
        communityPosts: results[0] as List<SocialPostEntity>,
        followingPosts: results[1] as List<SocialPostEntity>,
        suggestedUsers: results[2] as List<SocialUserSummary>,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> publishPost({
    required String authorId,
    required String authorName,
    required String authorUsername,
    String? authorImageUrl,
    required String authorRole,
    required String content,
    String? imageFilePath,
    String? category,
  }) async {
    try {
      final post = await _ds.createPost(
        authorId: authorId,
        authorName: authorName,
        authorUsername: authorUsername,
        authorImageUrl: authorImageUrl,
        authorRole: authorRole,
        content: content,
        imageFilePath: imageFilePath,
        category: category,
      );
      state = state.copyWith(
        communityPosts: [post, ...state.communityPosts],
        successMessage: '¡Publicación compartida con la comunidad!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> toggleLike(String postId, String userId) async {
    final liked = await _ds.toggleLikePost(postId, userId);
    SocialPostEntity updateItem(SocialPostEntity p) {
      if (p.id != postId) return p;
      final delta = liked ? 1 : -1;
      return p.copyWith(
        isLikedByMe: liked,
        likesCount: (p.likesCount + delta).clamp(0, 999999),
      );
    }

    state = state.copyWith(
      communityPosts: state.communityPosts.map(updateItem).toList(),
      followingPosts: state.followingPosts.map(updateItem).toList(),
    );
  }

  Future<bool> toggleYoFan({
    required String followerId,
    required String followingId,
  }) async {
    try {
      final nowFollowing = await _ds.toggleYoFan(
        followerId: followerId,
        followingId: followingId,
      );
      SocialPostEntity updateAuthor(SocialPostEntity p) {
        if (p.authorId != followingId) return p;
        return p.copyWith(isFollowingAuthor: nowFollowing);
      }

      final updatedCommunity = state.communityPosts.map(updateAuthor).toList();
      final updatedFollowing = nowFollowing
          ? updatedCommunity.where((p) => p.isFollowingAuthor).toList()
          : state.followingPosts.where((p) => p.authorId != followingId).toList();

      state = state.copyWith(
        communityPosts: updatedCommunity,
        followingPosts: updatedFollowing,
        successMessage: nowFollowing ? '¡Ahora eres YoFan!' : 'Dejaste de seguir este perfil',
      );
      return nowFollowing;
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<void> removePost(String postId, String authorId) async {
    await _ds.deletePost(postId, authorId);
    state = state.copyWith(
      communityPosts: state.communityPosts.where((p) => p.id != postId).toList(),
      followingPosts: state.followingPosts.where((p) => p.id != postId).toList(),
    );
  }

  void clearMessages() => state = state.copyWith(clearError: true, clearSuccess: true);
}

final socialDataSourceProvider = Provider<SocialRemoteDataSource>((ref) {
  return SocialRemoteDataSource(Supabase.instance.client);
});

final socialFeedViewModelProvider =
    StateNotifierProvider<SocialFeedViewModel, SocialFeedState>((ref) {
  return SocialFeedViewModel(ref.read(socialDataSourceProvider));
});

/// Provider reactivo de estadísticas YoFans por usuario
final profileSocialStatsProvider = FutureProvider.family<ProfileSocialStats, ({String targetId, String? viewerId})>(
  (ref, args) {
    return ref.read(socialDataSourceProvider).getSocialStats(
          args.targetId,
          viewerId: args.viewerId,
        );
  },
);

/// Provider de reseñas recibidas por un usuario
final userReviewsProvider = FutureProvider.family<List<WorkReviewEntity>, String>((ref, userId) {
  return ref.read(socialDataSourceProvider).getReviewsForUser(userId);
});

/// Provider de publicaciones de un usuario específico
final userPostsProvider = FutureProvider.family<List<SocialPostEntity>, ({String authorId, String? viewerId})>(
  (ref, args) {
    return ref.read(socialDataSourceProvider).getFeedPosts(
          authorId: args.authorId,
          viewerId: args.viewerId,
        );
  },
);
