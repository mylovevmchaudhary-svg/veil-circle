import 'circle_thread.dart';
import 'mystery_drop.dart';
import 'reel_item.dart';
import 'user_profile.dart';

/// Complete serializable snapshot of the VeilCircle app state.
class AppSnapshot {
  const AppSnapshot({
    required this.isAuthenticated,
    required this.isDemoMode,
    required this.currentUser,
    required this.friends,
    required this.drops,
    required this.reels,
    required this.circles,
  });

  final bool isAuthenticated;
  final bool isDemoMode;
  final UserProfile currentUser;
  final List<UserProfile> friends;
  final List<MysteryDrop> drops;
  final List<ReelItem> reels;
  final List<CircleThread> circles;

  AppSnapshot copyWith({
    bool? isAuthenticated,
    bool? isDemoMode,
    UserProfile? currentUser,
    List<UserProfile>? friends,
    List<MysteryDrop>? drops,
    List<ReelItem>? reels,
    List<CircleThread>? circles,
  }) {
    return AppSnapshot(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isDemoMode: isDemoMode ?? this.isDemoMode,
      currentUser: currentUser ?? this.currentUser,
      friends: friends ?? this.friends,
      drops: drops ?? this.drops,
      reels: reels ?? this.reels,
      circles: circles ?? this.circles,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'isAuthenticated': isAuthenticated,
      'isDemoMode': isDemoMode,
      'currentUser': currentUser.toJson(),
      'friends': friends.map((e) => e.toJson()).toList(),
      'drops': drops.map((e) => e.toJson()).toList(),
      'reels': reels.map((e) => e.toJson()).toList(),
      'circles': circles.map((e) => e.toJson()).toList(),
    };
  }

  factory AppSnapshot.fromJson(Map<String, dynamic> json) {
    final rawFriends = json['friends'] as List<dynamic>? ?? <dynamic>[];
    final rawDrops = json['drops'] as List<dynamic>? ?? <dynamic>[];
    final rawReels = json['reels'] as List<dynamic>? ?? <dynamic>[];
    final rawCircles = json['circles'] as List<dynamic>? ?? <dynamic>[];

    return AppSnapshot(
      isAuthenticated: (json['isAuthenticated'] as bool?) ?? false,
      isDemoMode: (json['isDemoMode'] as bool?) ?? true,
      currentUser: UserProfile.fromJson(
        (json['currentUser'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
      friends: rawFriends
          .whereType<Map<String, dynamic>>()
          .map(UserProfile.fromJson)
          .toList(),
      drops: rawDrops
          .whereType<Map<String, dynamic>>()
          .map(MysteryDrop.fromJson)
          .toList(),
      reels: rawReels
          .whereType<Map<String, dynamic>>()
          .map(ReelItem.fromJson)
          .toList(),
      circles: rawCircles
          .whereType<Map<String, dynamic>>()
          .map(CircleThread.fromJson)
          .toList(),
    );
  }
}
