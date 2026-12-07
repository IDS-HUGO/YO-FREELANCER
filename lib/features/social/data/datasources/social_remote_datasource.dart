// ============================================================================
// YO-FREELANCER — RED SOCIAL YOFANS, PUBLICACIONES Y CALIFICACIONES
// Copyright (C) 2026 Hugo Francisco Luis (IDS-HUGO) <hugofranciscoluis@gmail.com>.
// ============================================================================

import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../../app/config/supabase_config.dart';
import '../../../../shared/dto/user_dto.dart';
import '../../../../shared/utils/file_upload_validator.dart';
import '../../../auth/domain/entities/user_entity.dart';

class ProfileSocialStats {
  final int yoFansCount;
  final int followingCount;
  final int postsCount;
  final bool isYoFan;

  const ProfileSocialStats({
    this.yoFansCount = 0,
    this.followingCount = 0,
    this.postsCount = 0,
    this.isYoFan = false,
  });

  ProfileSocialStats copyWith({
    int? yoFansCount,
    int? followingCount,
    int? postsCount,
    bool? isYoFan,
  }) {
    return ProfileSocialStats(
      yoFansCount: yoFansCount ?? this.yoFansCount,
      followingCount: followingCount ?? this.followingCount,
      postsCount: postsCount ?? this.postsCount,
      isYoFan: isYoFan ?? this.isYoFan,
    );
  }
}

class SocialUserSummary {
  final String id;
  final String fullName;
  final String username;
  final String userType; // 'YOER' | 'CLIENT'
  final String? bio;
  final String? profileImageUrl;
  final double rating;
  final int totalReviews;

  const SocialUserSummary({
    required this.id,
    required this.fullName,
    required this.username,
    required this.userType,
    this.bio,
    this.profileImageUrl,
    this.rating = 0.0,
    this.totalReviews = 0,
  });

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }

  factory SocialUserSummary.fromProfileJson(Map<String, dynamic> json) {
    return SocialUserSummary(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? 'Usuario',
      username: json['username'] as String? ?? 'usuario',
      userType: json['user_type'] as String? ?? 'CLIENT',
      bio: json['bio'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['total_reviews'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'username': username,
        'user_type': userType,
        'bio': bio,
        'profile_image_url': profileImageUrl,
        'rating': rating,
        'total_reviews': totalReviews,
      };
}

class SocialPostEntity {
  final String id;
  final String authorId;
  final String authorName;
  final String authorUsername;
  final String? authorImageUrl;
  final String authorRole; // 'YOER' | 'CLIENT'
  final String content;
  final String? imageUrl;
  final String? category;
  final int likesCount;
  final int commentsCount;
  final bool isLikedByMe;
  final bool isFollowingAuthor;
  final DateTime createdAt;

  const SocialPostEntity({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorUsername,
    this.authorImageUrl,
    required this.authorRole,
    required this.content,
    this.imageUrl,
    this.category,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLikedByMe = false,
    this.isFollowingAuthor = false,
    required this.createdAt,
  });

  SocialPostEntity copyWith({
    int? likesCount,
    int? commentsCount,
    bool? isLikedByMe,
    bool? isFollowingAuthor,
  }) {
    return SocialPostEntity(
      id: id,
      authorId: authorId,
      authorName: authorName,
      authorUsername: authorUsername,
      authorImageUrl: authorImageUrl,
      authorRole: authorRole,
      content: content,
      imageUrl: imageUrl,
      category: category,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      isFollowingAuthor: isFollowingAuthor ?? this.isFollowingAuthor,
      createdAt: createdAt,
    );
  }

  factory SocialPostEntity.fromJson(
    Map<String, dynamic> json, {
    bool isLikedByMe = false,
    bool isFollowingAuthor = false,
  }) {
    final profile = json['author_profile'] as Map<String, dynamic>?;
    return SocialPostEntity(
      id: json['id'] as String,
      authorId: json['author_id'] as String,
      authorName: profile?['full_name'] as String? ?? json['author_name'] as String? ?? 'Usuario',
      authorUsername: profile?['username'] as String? ?? json['author_username'] as String? ?? 'usuario',
      authorImageUrl: profile?['profile_image_url'] as String? ?? json['author_image_url'] as String?,
      authorRole: json['author_role'] as String? ?? profile?['user_type'] as String? ?? 'YOER',
      content: json['content'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      category: json['category'] as String?,
      likesCount: json['likes_count'] as int? ?? 0,
      commentsCount: json['comments_count'] as int? ?? 0,
      isLikedByMe: isLikedByMe,
      isFollowingAuthor: isFollowingAuthor,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'author_id': authorId,
        'author_name': authorName,
        'author_username': authorUsername,
        'author_image_url': authorImageUrl,
        'author_role': authorRole,
        'content': content,
        'image_url': imageUrl,
        'category': category,
        'likes_count': likesCount,
        'comments_count': commentsCount,
        'created_at': createdAt.toIso8601String(),
      };
}

class SocialCommentEntity {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorImageUrl;
  final String content;
  final DateTime createdAt;

  const SocialCommentEntity({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorImageUrl,
    required this.content,
    required this.createdAt,
  });

  factory SocialCommentEntity.fromJson(Map<String, dynamic> json) {
    final profile = json['author_profile'] as Map<String, dynamic>?;
    return SocialCommentEntity(
      id: json['id'] as String,
      postId: json['post_id'] as String,
      authorId: json['author_id'] as String,
      authorName: profile?['full_name'] as String? ?? json['author_name'] as String? ?? 'Usuario',
      authorImageUrl: profile?['profile_image_url'] as String? ?? json['author_image_url'] as String?,
      content: json['content'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'post_id': postId,
        'author_id': authorId,
        'author_name': authorName,
        'author_image_url': authorImageUrl,
        'content': content,
        'created_at': createdAt.toIso8601String(),
      };
}

class WorkReviewEntity {
  final String id;
  final String? serviceId;
  final String? bookingId;
  final String? taskRequestId;
  final String reviewerId;
  final String reviewerName;
  final String? reviewerImageUrl;
  final String reviewerRole; // 'CLIENT' | 'YOER'
  final String reviewedId;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const WorkReviewEntity({
    required this.id,
    this.serviceId,
    this.bookingId,
    this.taskRequestId,
    required this.reviewerId,
    required this.reviewerName,
    this.reviewerImageUrl,
    this.reviewerRole = 'CLIENT',
    required this.reviewedId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory WorkReviewEntity.fromJson(Map<String, dynamic> json) {
    final profile = json['reviewer_profile'] as Map<String, dynamic>?;
    return WorkReviewEntity(
      id: json['id'] as String,
      serviceId: json['service_id'] as String?,
      bookingId: json['booking_id'] as String?,
      taskRequestId: json['task_request_id'] as String?,
      reviewerId: json['reviewer_id'] as String,
      reviewerName: profile?['full_name'] as String? ?? json['reviewer_name'] as String? ?? 'Usuario',
      reviewerImageUrl: profile?['profile_image_url'] as String? ?? json['reviewer_image_url'] as String?,
      reviewerRole: profile?['user_type'] as String? ?? json['reviewer_role'] as String? ?? 'CLIENT',
      reviewedId: json['reviewed_id'] as String,
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'service_id': serviceId,
        'booking_id': bookingId,
        'task_request_id': taskRequestId,
        'reviewer_id': reviewerId,
        'reviewer_name': reviewerName,
        'reviewer_image_url': reviewerImageUrl,
        'reviewer_role': reviewerRole,
        'reviewed_id': reviewedId,
        'rating': rating,
        'comment': comment,
        'created_at': createdAt.toIso8601String(),
      };
}

class SocialRemoteDataSource {
  final SupabaseClient _client;
  static const _uuid = Uuid();

  static const _localFollowsKey  = 'yfl_local_follows_v1';
  static const _localPostsKey    = 'yfl_local_posts_v1';
  static const _localLikesKey    = 'yfl_local_likes_v1';
  static const _localCommentsKey = 'yfl_local_comments_v1';
  static const _localReviewsKey  = 'yfl_local_reviews_v1';

  SocialRemoteDataSource(this._client);

  // ── Perfiles públicos ─────────────────────────────────────────────────────
  Future<UserEntity?> getUserProfile(String userId) async {
    try {
      final data = await _client
          .from(SupabaseConfig.profilesTable)
          .select()
          .eq('id', userId)
          .single();
      return UserDto.fromJson(data).toEntity();
    } catch (_) {
      return null;
    }
  }

  Future<List<SocialUserSummary>> getSuggestedUsers({String? excludeUserId, int limit = 12}) async {
    try {
      var query = _client.from(SupabaseConfig.profilesTable).select();
      if (excludeUserId != null) {
        query = query.neq('id', excludeUserId);
      }
      final data = await query.order('rating', ascending: false).limit(limit);
      return (data as List)
          .map((e) => SocialUserSummary.fromProfileJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ── Estadísticas sociales y YoFans ────────────────────────────────────────
  Future<ProfileSocialStats> getSocialStats(String targetUserId, {String? viewerId}) async {
    try {
      final fansRows = await _client
          .from(SupabaseConfig.userFollowsTable)
          .select('follower_id')
          .eq('following_id', targetUserId) as List;

      final followingRows = await _client
          .from(SupabaseConfig.userFollowsTable)
          .select('following_id')
          .eq('follower_id', targetUserId) as List;

      final postsRows = await _client
          .from(SupabaseConfig.socialPostsTable)
          .select('id')
          .eq('author_id', targetUserId) as List;

      final isYoFan = viewerId != null &&
          fansRows.any((r) => (r as Map<String, dynamic>)['follower_id'] == viewerId);

      return ProfileSocialStats(
        yoFansCount: fansRows.length,
        followingCount: followingRows.length,
        postsCount: postsRows.length,
        isYoFan: isYoFan,
      );
    } catch (_) {
      // Respaldo local si la tabla aún no ha sido migrada en Supabase
      final follows = await _readLocalList(_localFollowsKey);
      final posts = await _readLocalList(_localPostsKey);
      final yoFansCount = follows.where((f) => f['following_id'] == targetUserId).length;
      final followingCount = follows.where((f) => f['follower_id'] == targetUserId).length;
      final postsCount = posts.where((p) => p['author_id'] == targetUserId).length;
      final isYoFan = viewerId != null &&
          follows.any((f) => f['follower_id'] == viewerId && f['following_id'] == targetUserId);
      return ProfileSocialStats(
        yoFansCount: yoFansCount,
        followingCount: followingCount,
        postsCount: postsCount,
        isYoFan: isYoFan,
      );
    }
  }

  /// Seguir o dejar de seguir ("+ Ser YoFan" / "Eres YoFan").
  /// Bidireccional: Cliente -> YOER, YOER -> Cliente, YOER -> YOER, Cliente -> Cliente.
  Future<bool> toggleYoFan({
    required String followerId,
    required String followingId,
  }) async {
    if (followerId == followingId) {
      throw Exception('No puedes seguirte a ti mismo como YoFan.');
    }

    try {
      final existing = await _client
          .from(SupabaseConfig.userFollowsTable)
          .select('id')
          .eq('follower_id', followerId)
          .eq('following_id', followingId) as List;

      if (existing.isNotEmpty) {
        await _client
            .from(SupabaseConfig.userFollowsTable)
            .delete()
            .eq('follower_id', followerId)
            .eq('following_id', followingId);
        await _syncLocalFollow(followerId, followingId, add: false);
        return false; // Ya no es YoFan
      } else {
        await _client.from(SupabaseConfig.userFollowsTable).insert({
          'follower_id': followerId,
          'following_id': followingId,
        });
        await _syncLocalFollow(followerId, followingId, add: true);
        return true; // Ahora es YoFan
      }
    } catch (_) {
      final follows = await _readLocalList(_localFollowsKey);
      final idx = follows.indexWhere(
        (f) => f['follower_id'] == followerId && f['following_id'] == followingId,
      );
      if (idx >= 0) {
        follows.removeAt(idx);
        await _writeLocalList(_localFollowsKey, follows);
        return false;
      } else {
        follows.add({
          'id': _uuid.v4(),
          'follower_id': followerId,
          'following_id': followingId,
          'created_at': DateTime.now().toIso8601String(),
        });
        await _writeLocalList(_localFollowsKey, follows);
        return true;
      }
    }
  }

  Future<void> _syncLocalFollow(String followerId, String followingId, {required bool add}) async {
    final follows = await _readLocalList(_localFollowsKey);
    follows.removeWhere((f) => f['follower_id'] == followerId && f['following_id'] == followingId);
    if (add) {
      follows.add({
        'id': _uuid.v4(),
        'follower_id': followerId,
        'following_id': followingId,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    await _writeLocalList(_localFollowsKey, follows);
  }

  Future<List<SocialUserSummary>> getYoFans(String targetUserId) async {
    try {
      final rows = await _client
          .from(SupabaseConfig.userFollowsTable)
          .select('follower_id, follower:profiles!user_follows_follower_id_fkey(*)')
          .eq('following_id', targetUserId)
          .order('created_at', ascending: false) as List;

      return rows
          .map((r) => (r as Map<String, dynamic>)['follower'] as Map<String, dynamic>?)
          .whereType<Map<String, dynamic>>()
          .map(SocialUserSummary.fromProfileJson)
          .toList();
    } catch (_) {
      final follows = await _readLocalList(_localFollowsKey);
      final ids = follows
          .where((f) => f['following_id'] == targetUserId)
          .map((f) => f['follower_id'] as String)
          .toList();
      return _fetchUserSummariesByIds(ids);
    }
  }

  Future<List<SocialUserSummary>> getFollowing(String userId) async {
    try {
      final rows = await _client
          .from(SupabaseConfig.userFollowsTable)
          .select('following_id, following:profiles!user_follows_following_id_fkey(*)')
          .eq('follower_id', userId)
          .order('created_at', ascending: false) as List;

      return rows
          .map((r) => (r as Map<String, dynamic>)['following'] as Map<String, dynamic>?)
          .whereType<Map<String, dynamic>>()
          .map(SocialUserSummary.fromProfileJson)
          .toList();
    } catch (_) {
      final follows = await _readLocalList(_localFollowsKey);
      final ids = follows
          .where((f) => f['follower_id'] == userId)
          .map((f) => f['following_id'] as String)
          .toList();
      return _fetchUserSummariesByIds(ids);
    }
  }

  Future<List<SocialUserSummary>> _fetchUserSummariesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    try {
      final rows = await _client
          .from(SupabaseConfig.profilesTable)
          .select()
          .inFilter('id', ids) as List;
      return rows
          .map((e) => SocialUserSummary.fromProfileJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ── Publicaciones (Feed Social) ───────────────────────────────────────────
  Future<List<SocialPostEntity>> getFeedPosts({
    String? viewerId,
    bool onlyFollowing = false,
    String? authorId,
    int limit = 40,
  }) async {
    Set<String> followingIds = {};
    Set<String> likedPostIds = {};

    if (viewerId != null) {
      try {
        final followRows = await _client
            .from(SupabaseConfig.userFollowsTable)
            .select('following_id')
            .eq('follower_id', viewerId) as List;
        followingIds = followRows
            .map((r) => (r as Map<String, dynamic>)['following_id'] as String)
            .toSet();
      } catch (_) {
        final localFollows = await _readLocalList(_localFollowsKey);
        followingIds = localFollows
            .where((f) => f['follower_id'] == viewerId)
            .map((f) => f['following_id'] as String)
            .toSet();
      }

      try {
        final likeRows = await _client
            .from(SupabaseConfig.socialPostLikesTable)
            .select('post_id')
            .eq('user_id', viewerId) as List;
        likedPostIds = likeRows
            .map((r) => (r as Map<String, dynamic>)['post_id'] as String)
            .toSet();
      } catch (_) {
        final localLikes = await _readLocalList(_localLikesKey);
        likedPostIds = localLikes
            .where((l) => l['user_id'] == viewerId)
            .map((l) => l['post_id'] as String)
            .toSet();
      }
    }

    if (onlyFollowing && viewerId != null && followingIds.isEmpty) {
      return [];
    }

    try {
      var query = _client.from(SupabaseConfig.socialPostsTable).select('''
        *,
        author_profile:profiles!social_posts_author_id_fkey(full_name, username, profile_image_url, user_type)
      ''');

      if (authorId != null) {
        query = query.eq('author_id', authorId);
      } else if (onlyFollowing && viewerId != null) {
        query = query.inFilter('author_id', followingIds.toList());
      }

      final rows = await query.order('created_at', ascending: false).limit(limit) as List;
      return rows.map((raw) {
        final map = raw as Map<String, dynamic>;
        final id = map['id'] as String;
        final aId = map['author_id'] as String;
        return SocialPostEntity.fromJson(
          map,
          isLikedByMe: likedPostIds.contains(id),
          isFollowingAuthor: followingIds.contains(aId),
        );
      }).toList();
    } catch (_) {
      // Respaldo local
      final localPosts = await _readLocalList(_localPostsKey);
      final filtered = localPosts.where((p) {
        if (authorId != null && p['author_id'] != authorId) return false;
        if (onlyFollowing && viewerId != null && !followingIds.contains(p['author_id'])) {
          return false;
        }
        return true;
      }).toList();

      return filtered.map((p) {
        final id = p['id'] as String;
        final aId = p['author_id'] as String;
        return SocialPostEntity.fromJson(
          p,
          isLikedByMe: likedPostIds.contains(id),
          isFollowingAuthor: followingIds.contains(aId),
        );
      }).toList();
    }
  }

  Future<SocialPostEntity> createPost({
    required String authorId,
    required String authorName,
    required String authorUsername,
    String? authorImageUrl,
    required String authorRole,
    required String content,
    String? imageFilePath,
    String? category,
  }) async {
    String? uploadedUrl;
    if (imageFilePath != null && imageFilePath.isNotEmpty) {
      try {
        final file = File(imageFilePath);
        await FileUploadValidator.validateImageFile(file);
        final ext = imageFilePath.split('.').last;
        final storagePath = '$authorId/post_${DateTime.now().millisecondsSinceEpoch}.$ext';
        await _client.storage
            .from(SupabaseConfig.socialImagesBucket)
            .upload(storagePath, file, fileOptions: const FileOptions(upsert: true));
        uploadedUrl = _client.storage
            .from(SupabaseConfig.socialImagesBucket)
            .getPublicUrl(storagePath);
      } catch (_) {
        // Si falla la subida de imagen, conserva ruta local o continúa con texto
      }
    }

    try {
      final inserted = await _client
          .from(SupabaseConfig.socialPostsTable)
          .insert({
            'author_id': authorId,
            'author_role': authorRole,
            'content': content.trim(),
            if (uploadedUrl != null) 'image_url': uploadedUrl,
            if (category != null) 'category': category,
          })
          .select('''
            *,
            author_profile:profiles!social_posts_author_id_fkey(full_name, username, profile_image_url, user_type)
          ''')
          .single();

      return SocialPostEntity.fromJson(inserted);
    } catch (_) {
      final localPosts = await _readLocalList(_localPostsKey);
      final post = SocialPostEntity(
        id: _uuid.v4(),
        authorId: authorId,
        authorName: authorName,
        authorUsername: authorUsername,
        authorImageUrl: authorImageUrl,
        authorRole: authorRole,
        content: content.trim(),
        imageUrl: uploadedUrl,
        category: category,
        createdAt: DateTime.now(),
      );
      localPosts.insert(0, post.toJson());
      await _writeLocalList(_localPostsKey, localPosts);
      return post;
    }
  }

  Future<void> deletePost(String postId, String authorId) async {
    try {
      await _client
          .from(SupabaseConfig.socialPostsTable)
          .delete()
          .eq('id', postId)
          .eq('author_id', authorId);
    } catch (_) {}
    final localPosts = await _readLocalList(_localPostsKey);
    localPosts.removeWhere((p) => p['id'] == postId && p['author_id'] == authorId);
    await _writeLocalList(_localPostsKey, localPosts);
  }

  Future<bool> toggleLikePost(String postId, String userId) async {
    try {
      final existing = await _client
          .from(SupabaseConfig.socialPostLikesTable)
          .select('post_id')
          .eq('post_id', postId)
          .eq('user_id', userId) as List;

      if (existing.isNotEmpty) {
        await _client
            .from(SupabaseConfig.socialPostLikesTable)
            .delete()
            .eq('post_id', postId)
            .eq('user_id', userId);
        return false;
      } else {
        await _client.from(SupabaseConfig.socialPostLikesTable).insert({
          'post_id': postId,
          'user_id': userId,
        });
        return true;
      }
    } catch (_) {
      final likes = await _readLocalList(_localLikesKey);
      final posts = await _readLocalList(_localPostsKey);
      final idx = likes.indexWhere((l) => l['post_id'] == postId && l['user_id'] == userId);
      final postIdx = posts.indexWhere((p) => p['id'] == postId);

      if (idx >= 0) {
        likes.removeAt(idx);
        if (postIdx >= 0) {
          posts[postIdx]['likes_count'] = ((posts[postIdx]['likes_count'] as int? ?? 1) - 1).clamp(0, 999999);
        }
        await _writeLocalList(_localLikesKey, likes);
        await _writeLocalList(_localPostsKey, posts);
        return false;
      } else {
        likes.add({'post_id': postId, 'user_id': userId});
        if (postIdx >= 0) {
          posts[postIdx]['likes_count'] = (posts[postIdx]['likes_count'] as int? ?? 0) + 1;
        }
        await _writeLocalList(_localLikesKey, likes);
        await _writeLocalList(_localPostsKey, posts);
        return true;
      }
    }
  }

  Future<List<SocialCommentEntity>> getComments(String postId) async {
    try {
      final rows = await _client
          .from(SupabaseConfig.socialPostCommentsTable)
          .select('''
            *,
            author_profile:profiles!social_post_comments_author_id_fkey(full_name, profile_image_url)
          ''')
          .eq('post_id', postId)
          .order('created_at', ascending: true) as List;
      return rows
          .map((e) => SocialCommentEntity.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      final comments = await _readLocalList(_localCommentsKey);
      return comments
          .where((c) => c['post_id'] == postId)
          .map(SocialCommentEntity.fromJson)
          .toList();
    }
  }

  Future<SocialCommentEntity> addComment({
    required String postId,
    required String authorId,
    required String authorName,
    String? authorImageUrl,
    required String content,
  }) async {
    try {
      final row = await _client
          .from(SupabaseConfig.socialPostCommentsTable)
          .insert({
            'post_id': postId,
            'author_id': authorId,
            'content': content.trim(),
          })
          .select('''
            *,
            author_profile:profiles!social_post_comments_author_id_fkey(full_name, profile_image_url)
          ''')
          .single();
      return SocialCommentEntity.fromJson(row);
    } catch (_) {
      final comments = await _readLocalList(_localCommentsKey);
      final posts = await _readLocalList(_localPostsKey);
      final entity = SocialCommentEntity(
        id: _uuid.v4(),
        postId: postId,
        authorId: authorId,
        authorName: authorName,
        authorImageUrl: authorImageUrl,
        content: content.trim(),
        createdAt: DateTime.now(),
      );
      comments.add(entity.toJson());
      final pIdx = posts.indexWhere((p) => p['id'] == postId);
      if (pIdx >= 0) {
        posts[pIdx]['comments_count'] = (posts[pIdx]['comments_count'] as int? ?? 0) + 1;
      }
      await _writeLocalList(_localCommentsKey, comments);
      await _writeLocalList(_localPostsKey, posts);
      return entity;
    }
  }

  // ── Calificaciones y Reseñas de Trabajos (Bilateral: Cliente <-> YOER) ───
  Future<List<WorkReviewEntity>> getReviewsForUser(String userId) async {
    try {
      final rows = await _client
          .from(SupabaseConfig.reviewsTable)
          .select('''
            *,
            reviewer_profile:profiles!reviews_reviewer_id_fkey(full_name, profile_image_url, user_type)
          ''')
          .eq('reviewed_id', userId)
          .order('created_at', ascending: false) as List;

      final remote = rows
          .map((e) => WorkReviewEntity.fromJson(e as Map<String, dynamic>))
          .toList();

      final local = (await _readLocalList(_localReviewsKey))
          .where((r) => r['reviewed_id'] == userId)
          .map(WorkReviewEntity.fromJson)
          .where((lr) => !remote.any((rr) => rr.id == lr.id))
          .toList();

      return [...remote, ...local];
    } catch (_) {
      final local = await _readLocalList(_localReviewsKey);
      return local
          .where((r) => r['reviewed_id'] == userId)
          .map(WorkReviewEntity.fromJson)
          .toList();
    }
  }

  Future<bool> hasReviewedWork({
    required String reviewerId,
    String? bookingId,
    String? taskRequestId,
  }) async {
    try {
      if (bookingId != null) {
        final rows = await _client
            .from(SupabaseConfig.reviewsTable)
            .select('id')
            .eq('booking_id', bookingId)
            .eq('reviewer_id', reviewerId) as List;
        if (rows.isNotEmpty) return true;
      }
      if (taskRequestId != null) {
        final rows = await _client
            .from(SupabaseConfig.reviewsTable)
            .select('id')
            .eq('task_request_id', taskRequestId)
            .eq('reviewer_id', reviewerId) as List;
        if (rows.isNotEmpty) return true;
      }
    } catch (_) {}

    final local = await _readLocalList(_localReviewsKey);
    return local.any((r) =>
        r['reviewer_id'] == reviewerId &&
        ((bookingId != null && r['booking_id'] == bookingId) ||
            (taskRequestId != null && r['task_request_id'] == taskRequestId)));
  }

  Future<WorkReviewEntity> submitWorkReview({
    required String reviewerId,
    required String reviewerName,
    String? reviewerImageUrl,
    required String reviewerRole,
    required String reviewedId,
    String? serviceId,
    String? bookingId,
    String? taskRequestId,
    required int rating,
    required String comment,
  }) async {
    if (reviewerId == reviewedId) {
      throw Exception('No puedes calificar tu propio trabajo.');
    }
    if (rating < 1 || rating > 5) {
      throw Exception('La calificación debe ser de 1 a 5 estrellas.');
    }

    final already = await hasReviewedWork(
      reviewerId: reviewerId,
      bookingId: bookingId,
      taskRequestId: taskRequestId,
    );
    if (already) {
      throw Exception('Ya enviaste tu calificación para este trabajo.');
    }

    try {
      final payload = <String, dynamic>{
        'reviewer_id': reviewerId,
        'reviewed_id': reviewedId,
        'rating': rating,
        'comment': comment.trim(),
        if (serviceId != null && serviceId.isNotEmpty) 'service_id': serviceId,
        if (bookingId != null && bookingId.isNotEmpty) 'booking_id': bookingId,
        if (taskRequestId != null && taskRequestId.isNotEmpty) 'task_request_id': taskRequestId,
      };

      final inserted = await _client
          .from(SupabaseConfig.reviewsTable)
          .insert(payload)
          .select('''
            *,
            reviewer_profile:profiles!reviews_reviewer_id_fkey(full_name, profile_image_url, user_type)
          ''')
          .single();

      return WorkReviewEntity.fromJson(inserted);
    } catch (_) {
      final local = await _readLocalList(_localReviewsKey);
      final entity = WorkReviewEntity(
        id: _uuid.v4(),
        serviceId: serviceId,
        bookingId: bookingId,
        taskRequestId: taskRequestId,
        reviewerId: reviewerId,
        reviewerName: reviewerName,
        reviewerImageUrl: reviewerImageUrl,
        reviewerRole: reviewerRole,
        reviewedId: reviewedId,
        rating: rating,
        comment: comment.trim(),
        createdAt: DateTime.now(),
      );
      local.insert(0, entity.toJson());
      await _writeLocalList(_localReviewsKey, local);
      return entity;
    }
  }

  // ── Persistencia local auxiliar ──────────────────────────────────────────
  Future<List<Map<String, dynamic>>> _readLocalList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeLocalList(String key, List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items));
  }
}
