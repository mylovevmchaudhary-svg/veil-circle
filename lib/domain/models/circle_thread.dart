import 'package:flutter/material.dart';

/// A message inside a Circle whisper thread. Masked whispers stay blurred
/// until a member taps to reveal them.
class WhisperMessage {
  const WhisperMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderEmoji,
    required this.text,
    required this.createdAt,
    this.isMasked = false,
    this.isRevealed = true,
    this.isMine = false,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String senderEmoji;
  final String text;
  final DateTime createdAt;
  final bool isMasked;
  final bool isRevealed;
  final bool isMine;

  bool get shouldObscure => isMasked && !isRevealed;

  WhisperMessage copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderEmoji,
    String? text,
    DateTime? createdAt,
    bool? isMasked,
    bool? isRevealed,
    bool? isMine,
  }) {
    return WhisperMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderEmoji: senderEmoji ?? this.senderEmoji,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      isMasked: isMasked ?? this.isMasked,
      isRevealed: isRevealed ?? this.isRevealed,
      isMine: isMine ?? this.isMine,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'senderId': senderId,
      'senderName': senderName,
      'senderEmoji': senderEmoji,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'isMasked': isMasked,
      'isRevealed': isRevealed,
      'isMine': isMine,
    };
  }

  factory WhisperMessage.fromJson(Map<String, dynamic> json) {
    return WhisperMessage(
      id: (json['id'] as String?) ?? '',
      senderId: (json['senderId'] as String?) ?? '',
      senderName: (json['senderName'] as String?) ?? 'Member',
      senderEmoji: (json['senderEmoji'] as String?) ?? '🫧',
      text: (json['text'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      isMasked: (json['isMasked'] as bool?) ?? false,
      isRevealed: (json['isRevealed'] as bool?) ?? true,
      isMine: (json['isMine'] as bool?) ?? false,
    );
  }
}

/// A Close Circle group with shared streak counter and whisper room.
class CircleThread {
  const CircleThread({
    required this.id,
    required this.name,
    required this.emoji,
    required this.vibeTag,
    required this.memberCount,
    required this.streakDays,
    required this.pendingVeilsCount,
    required this.accentHex,
    required this.lastActivity,
    required this.messages,
  });

  final String id;
  final String name;
  final String emoji;
  final String vibeTag;
  final int memberCount;
  final int streakDays;
  final int pendingVeilsCount;
  final int accentHex;
  final DateTime lastActivity;
  final List<WhisperMessage> messages;

  Color get accentColor => Color(accentHex);

  CircleThread copyWith({
    String? id,
    String? name,
    String? emoji,
    String? vibeTag,
    int? memberCount,
    int? streakDays,
    int? pendingVeilsCount,
    int? accentHex,
    DateTime? lastActivity,
    List<WhisperMessage>? messages,
  }) {
    return CircleThread(
      id: id ?? this.id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      vibeTag: vibeTag ?? this.vibeTag,
      memberCount: memberCount ?? this.memberCount,
      streakDays: streakDays ?? this.streakDays,
      pendingVeilsCount: pendingVeilsCount ?? this.pendingVeilsCount,
      accentHex: accentHex ?? this.accentHex,
      lastActivity: lastActivity ?? this.lastActivity,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'emoji': emoji,
      'vibeTag': vibeTag,
      'memberCount': memberCount,
      'streakDays': streakDays,
      'pendingVeilsCount': pendingVeilsCount,
      'accentHex': accentHex,
      'lastActivity': lastActivity.toIso8601String(),
      'messages': messages.map((e) => e.toJson()).toList(),
    };
  }

  factory CircleThread.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'] as List<dynamic>? ?? <dynamic>[];
    return CircleThread(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Close Circle',
      emoji: (json['emoji'] as String?) ?? '🔮',
      vibeTag: (json['vibeTag'] as String?) ?? 'Late Night',
      memberCount: (json['memberCount'] as int?) ?? 4,
      streakDays: (json['streakDays'] as int?) ?? 1,
      pendingVeilsCount: (json['pendingVeilsCount'] as int?) ?? 0,
      accentHex: (json['accentHex'] as int?) ?? 0xFF8B5CF6,
      lastActivity: DateTime.tryParse((json['lastActivity'] as String?) ?? '') ??
          DateTime.now(),
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map(WhisperMessage.fromJson)
          .toList(),
    );
  }
}
