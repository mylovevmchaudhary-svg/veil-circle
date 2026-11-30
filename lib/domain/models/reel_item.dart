import 'mystery_drop.dart';

/// Comment attached to a short vertical Reel.
class ReelComment {
  const ReelComment({
    required this.id,
    required this.authorName,
    required this.authorHandle,
    required this.authorEmoji,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String authorName;
  final String authorHandle;
  final String authorEmoji;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'authorName': authorName,
      'authorHandle': authorHandle,
      'authorEmoji': authorEmoji,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReelComment.fromJson(Map<String, dynamic> json) {
    return ReelComment(
      id: (json['id'] as String?) ?? '',
      authorName: (json['authorName'] as String?) ?? 'Member',
      authorHandle: (json['authorHandle'] as String?) ?? '@member',
      authorEmoji: (json['authorEmoji'] as String?) ?? '💬',
      text: (json['text'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

/// Vertical short video/reel item with optional Mystery Spoiler mode.
class ReelItem {
  const ReelItem({
    required this.id,
    required this.creatorId,
    required this.creatorName,
    required this.creatorHandle,
    required this.creatorEmoji,
    required this.circleTag,
    required this.title,
    required this.caption,
    required this.audioTrack,
    required this.durationSeconds,
    required this.themePreset,
    required this.likesCount,
    required this.commentsCount,
    required this.sharesCount,
    required this.createdAt,
    this.localImagePath,
    this.mediaUrl,
    this.isLiked = false,
    this.isSaved = false,
    this.isFollowingCreator = false,
    this.hasMysterySpoiler = false,
    this.spoilerPrompt = 'Tap & hold or react to unveil the punchline!',
    this.isSpoilerRevealed = false,
    this.comments = const <ReelComment>[],
  });

  final String id;
  final String creatorId;
  final String creatorName;
  final String creatorHandle;
  final String creatorEmoji;
  final String circleTag;
  final String title;
  final String caption;
  final String audioTrack;
  final int durationSeconds;
  final DropThemePreset themePreset;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final DateTime createdAt;
  final String? localImagePath;
  final String? mediaUrl;
  final bool isLiked;
  final bool isSaved;
  final bool isFollowingCreator;
  final bool hasMysterySpoiler;
  final String spoilerPrompt;
  final bool isSpoilerRevealed;
  final List<ReelComment> comments;

  bool get isCurrentlyVeiled => hasMysterySpoiler && !isSpoilerRevealed;

  ReelItem copyWith({
    String? id,
    String? creatorId,
    String? creatorName,
    String? creatorHandle,
    String? creatorEmoji,
    String? circleTag,
    String? title,
    String? caption,
    String? audioTrack,
    int? durationSeconds,
    DropThemePreset? themePreset,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    DateTime? createdAt,
    String? localImagePath,
    String? mediaUrl,
    bool? isLiked,
    bool? isSaved,
    bool? isFollowingCreator,
    bool? hasMysterySpoiler,
    String? spoilerPrompt,
    bool? isSpoilerRevealed,
    List<ReelComment>? comments,
  }) {
    return ReelItem(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      creatorName: creatorName ?? this.creatorName,
      creatorHandle: creatorHandle ?? this.creatorHandle,
      creatorEmoji: creatorEmoji ?? this.creatorEmoji,
      circleTag: circleTag ?? this.circleTag,
      title: title ?? this.title,
      caption: caption ?? this.caption,
      audioTrack: audioTrack ?? this.audioTrack,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      themePreset: themePreset ?? this.themePreset,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      createdAt: createdAt ?? this.createdAt,
      localImagePath: localImagePath ?? this.localImagePath,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      isFollowingCreator: isFollowingCreator ?? this.isFollowingCreator,
      hasMysterySpoiler: hasMysterySpoiler ?? this.hasMysterySpoiler,
      spoilerPrompt: spoilerPrompt ?? this.spoilerPrompt,
      isSpoilerRevealed: isSpoilerRevealed ?? this.isSpoilerRevealed,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'creatorId': creatorId,
      'creatorName': creatorName,
      'creatorHandle': creatorHandle,
      'creatorEmoji': creatorEmoji,
      'circleTag': circleTag,
      'title': title,
      'caption': caption,
      'audioTrack': audioTrack,
      'durationSeconds': durationSeconds,
      'themePreset': themePreset.name,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'sharesCount': sharesCount,
      'createdAt': createdAt.toIso8601String(),
      'localImagePath': localImagePath,
      'mediaUrl': mediaUrl,
      'isLiked': isLiked,
      'isSaved': isSaved,
      'isFollowingCreator': isFollowingCreator,
      'hasMysterySpoiler': hasMysterySpoiler,
      'spoilerPrompt': spoilerPrompt,
      'isSpoilerRevealed': isSpoilerRevealed,
      'comments': comments.map((e) => e.toJson()).toList(),
    };
  }

  factory ReelItem.fromJson(Map<String, dynamic> json) {
    final rawComments = json['comments'] as List<dynamic>? ?? <dynamic>[];
    return ReelItem(
      id: (json['id'] as String?) ?? '',
      creatorId: (json['creatorId'] as String?) ?? '',
      creatorName: (json['creatorName'] as String?) ?? 'Creator',
      creatorHandle: (json['creatorHandle'] as String?) ?? '@creator',
      creatorEmoji: (json['creatorEmoji'] as String?) ?? '🎬',
      circleTag: (json['circleTag'] as String?) ?? 'Trending Vibe',
      title: (json['title'] as String?) ?? '',
      caption: (json['caption'] as String?) ?? '',
      audioTrack: (json['audioTrack'] as String?) ?? 'Original Sound',
      durationSeconds: (json['durationSeconds'] as int?) ?? 15,
      themePreset: DropThemePreset.values.firstWhere(
        (e) => e.name == json['themePreset'],
        orElse: () => DropThemePreset.cyberViolet,
      ),
      likesCount: (json['likesCount'] as int?) ?? 0,
      commentsCount: (json['commentsCount'] as int?) ?? 0,
      sharesCount: (json['sharesCount'] as int?) ?? 0,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      localImagePath: json['localImagePath'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      isLiked: (json['isLiked'] as bool?) ?? false,
      isSaved: (json['isSaved'] as bool?) ?? false,
      isFollowingCreator: (json['isFollowingCreator'] as bool?) ?? false,
      hasMysterySpoiler: (json['hasMysterySpoiler'] as bool?) ?? false,
      spoilerPrompt: (json['spoilerPrompt'] as String?) ??
          'Tap to reveal the hidden twist!',
      isSpoilerRevealed: (json['isSpoilerRevealed'] as bool?) ?? false,
      comments: rawComments
          .whereType<Map<String, dynamic>>()
          .map(ReelComment.fromJson)
          .toList(),
    );
  }
}
