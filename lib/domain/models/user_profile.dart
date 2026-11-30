import 'package:flutter/material.dart';

/// Represents the current signed-in user or a close friend in a Mystery Circle.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.avatarEmoji,
    required this.accentHex,
    required this.bio,
    required this.streakCount,
    required this.auraPoints,
    required this.dropsUnveiled,
    required this.secretsShared,
    this.isCloseFriend = true,
    this.hasUnrevealedDrop = false,
    this.moodBadge = 'Mystery Mode',
    this.isGhostMode = false,
    this.radarSpot = 'City Rooftop',
  });

  final String id;
  final String username;
  final String displayName;
  final String avatarEmoji;
  final int accentHex;
  final String bio;
  final int streakCount;
  final int auraPoints;
  final int dropsUnveiled;
  final int secretsShared;
  final bool isCloseFriend;
  final bool hasUnrevealedDrop;
  final String moodBadge;
  final bool isGhostMode;
  final String radarSpot;

  Color get accentColor => Color(accentHex);

  UserProfile copyWith({
    String? id,
    String? username,
    String? displayName,
    String? avatarEmoji,
    int? accentHex,
    String? bio,
    int? streakCount,
    int? auraPoints,
    int? dropsUnveiled,
    int? secretsShared,
    bool? isCloseFriend,
    bool? hasUnrevealedDrop,
    String? moodBadge,
    bool? isGhostMode,
    String? radarSpot,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      accentHex: accentHex ?? this.accentHex,
      bio: bio ?? this.bio,
      streakCount: streakCount ?? this.streakCount,
      auraPoints: auraPoints ?? this.auraPoints,
      dropsUnveiled: dropsUnveiled ?? this.dropsUnveiled,
      secretsShared: secretsShared ?? this.secretsShared,
      isCloseFriend: isCloseFriend ?? this.isCloseFriend,
      hasUnrevealedDrop: hasUnrevealedDrop ?? this.hasUnrevealedDrop,
      moodBadge: moodBadge ?? this.moodBadge,
      isGhostMode: isGhostMode ?? this.isGhostMode,
      radarSpot: radarSpot ?? this.radarSpot,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'username': username,
      'displayName': displayName,
      'avatarEmoji': avatarEmoji,
      'accentHex': accentHex,
      'bio': bio,
      'streakCount': streakCount,
      'auraPoints': auraPoints,
      'dropsUnveiled': dropsUnveiled,
      'secretsShared': secretsShared,
      'isCloseFriend': isCloseFriend,
      'hasUnrevealedDrop': hasUnrevealedDrop,
      'moodBadge': moodBadge,
      'isGhostMode': isGhostMode,
      'radarSpot': radarSpot,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] as String?) ?? '',
      username: (json['username'] as String?) ?? 'user',
      displayName: (json['displayName'] as String?) ?? 'Circle Member',
      avatarEmoji: (json['avatarEmoji'] as String?) ?? '🕶️',
      accentHex: (json['accentHex'] as int?) ?? 0xFF8B5CF6,
      bio: (json['bio'] as String?) ?? '',
      streakCount: (json['streakCount'] as int?) ?? 0,
      auraPoints: (json['auraPoints'] as int?) ?? 0,
      dropsUnveiled: (json['dropsUnveiled'] as int?) ?? 0,
      secretsShared: (json['secretsShared'] as int?) ?? 0,
      isCloseFriend: (json['isCloseFriend'] as bool?) ?? true,
      hasUnrevealedDrop: (json['hasUnrevealedDrop'] as bool?) ?? false,
      moodBadge: (json['moodBadge'] as String?) ?? 'Mystery Mode',
      isGhostMode: (json['isGhostMode'] as bool?) ?? false,
      radarSpot: (json['radarSpot'] as String?) ?? 'City Rooftop',
    );
  }
}
