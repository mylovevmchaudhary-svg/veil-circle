import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../../../domain/models/mystery_drop.dart';
import '../../../core/widgets/veil_widgets.dart';

/// Card representing a single blurred snap or secret confession in the feed.
class MysteryDropCard extends StatefulWidget {
  const MysteryDropCard({
    super.key,
    required this.drop,
    required this.onGuessOption,
    required this.onReactEmoji,
    required this.onInstantUnlock,
    required this.onOpenStory,
  });

  final MysteryDrop drop;
  final Future<void> Function(int optionIndex) onGuessOption;
  final Future<void> Function(String emoji) onReactEmoji;
  final Future<void> Function() onInstantUnlock;
  final VoidCallback onOpenStory;

  @override
  State<MysteryDropCard> createState() => _MysteryDropCardState();
}

class _MysteryDropCardState extends State<MysteryDropCard> {
  bool _showHint = false;

  static const List<String> _reactionSet = <String>['🔥', '🤯', '😂', '🫶'];

  @override
  Widget build(BuildContext context) {
    final drop = widget.drop;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: drop.isUnlocked
              ? AppColors.emeraldUnlock.withValues(alpha: 0.45)
              : AppColors.bgCardStroke,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildHeader(drop),
          const SizedBox(height: 12),
          Text(
            drop.teaserPrompt,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.38,
            ),
          ),
          const SizedBox(height: 12),
          if (drop.isBurned)
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.bgElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.neonCoral.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Text('💥', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 6),
                  Text(
                    'Snap Vanished (${drop.selfDestructSeconds ?? 5}s View-Once)',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Self-destructed after viewing',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            GestureDetector(
              onTap: widget.onOpenStory,
              child: DropVisualCanvas(
                preset: drop.themePreset,
                sceneTag: drop.sceneTag,
                isVeiled: !drop.isUnlocked,
                veilStyle: drop.veilStyle,
                localImagePath: drop.localImagePath,
                filterPreset: drop.filterPreset,
                stickerBadge: drop.stickerBadge,
                overlayCaption: drop.overlayCaption,
                height: 220,
                overlayChild: _buildCanvasOverlay(drop),
              ),
            ),
          const SizedBox(height: 14),
          if (!drop.isUnlocked)
            _buildUnlockControls(drop)
          else if (!drop.isBurned)
            _buildRevealedBox(drop),
          const SizedBox(height: 12),
          _buildReactionBar(drop),
        ],
      ),
    );
  }

  Widget _buildHeader(MysteryDrop drop) {
    return Row(
      children: <Widget>[
        CircleAvatarRing(
          emoji: drop.visibleAuthorEmoji,
          accentColor:
              drop.isAnonymous ? AppColors.neonCoral : AppColors.veilPurple,
          size: 44,
          hasActiveVeil: !drop.isUnlocked,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      drop.visibleAuthorName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (drop.isAnonymous && !drop.isUnlocked)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.neonCoral.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'CONFESSION',
                        style: TextStyle(
                          color: AppColors.neonCoral,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${drop.circleName} • ${TimeFormatter.timeAgo(drop.createdAt)}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            StreakPill(days: drop.authorStreak, compact: true),
            const SizedBox(height: 4),
            Text(
              TimeFormatter.expiresInLabel(drop.expiresAt),
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCanvasOverlay(MysteryDrop drop) {
    if (drop.isUnlocked) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Align(
          alignment: Alignment.topLeft,
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.emeraldUnlock.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.lock_open_rounded, size: 13, color: Colors.black),
                    SizedBox(width: 4),
                    Text(
                      'UNVEILED',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              if (drop.isTimedSnap)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.neonCoral.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '💣 ${drop.selfDestructSeconds}s Timer • Tap to View',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 6,
              spacing: 8,
              children: <Widget>[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.visibility_off_rounded,
                        size: 13,
                        color: AppColors.cyanGlow,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        drop.veilStyle.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.veilPurple.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    drop.unlockRule.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: <Widget>[
              const Icon(
                Icons.lock_outline_rounded,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(height: 6),
              Text(
                drop.unlockRule == UnlockRule.guessClue
                    ? 'Solve the clue below to unveil this snap'
                    : drop.unlockRule == UnlockRule.mutualReactions
                        ? '${drop.currentReactions}/${drop.requiredReactions} reactions to unveil'
                        : 'Tap below to reveal inside circle',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildUnlockControls(MysteryDrop drop) {
    if (drop.unlockRule == UnlockRule.guessClue &&
        drop.clueOptions.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'Pick your guess:',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (drop.clueHint.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() => _showHint = !_showHint),
                  child: Text(
                    _showHint ? 'Hide Hint' : 'Need a Hint?',
                    style: const TextStyle(
                      color: AppColors.cyanGlow,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (_showHint && drop.clueHint.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              drop.clueHint,
              style: const TextStyle(
                color: AppColors.streakAmber,
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List<Widget>.generate(drop.clueOptions.length, (idx) {
              return ActionChip(
                backgroundColor: AppColors.bgElevated,
                side: BorderSide(
                  color: AppColors.veilPurple.withValues(alpha: 0.45),
                ),
                label: Text(
                  drop.clueOptions[idx],
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
                onPressed: () => widget.onGuessOption(idx),
              );
            }),
          ),
          if (drop.wrongGuesses > 0) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'Wrong tries: ${drop.wrongGuesses} — check the hint!',
              style: const TextStyle(
                color: AppColors.neonCoral,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      );
    }

    if (drop.unlockRule == UnlockRule.mutualReactions) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'Mutual Unlock Progress',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${drop.currentReactions}/${drop.requiredReactions} reactions',
                style: const TextStyle(
                  color: AppColors.cyanGlow,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: drop.unlockProgress,
              minHeight: 8,
              backgroundColor: AppColors.bgElevated,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.cyanGlow),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap any reaction below to contribute and unveil!',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.veilPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: widget.onInstantUnlock,
        icon: const Icon(Icons.visibility_rounded, size: 18),
        label: const Text('Tap to Unveil Moment'),
      ),
    );
  }

  Widget _buildRevealedBox(MysteryDrop drop) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.emeraldUnlock.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.emeraldUnlock.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            drop.revealedCaption,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          if (drop.isAnonymous) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              'Sender Unveiled: ${drop.authorName} (${drop.authorHandle})',
              style: const TextStyle(
                color: AppColors.emeraldUnlock,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReactionBar(MysteryDrop drop) {
    return Row(
      children: <Widget>[
        ..._reactionSet.map((emoji) {
          final count = drop.reactionCounts[emoji] ?? 0;
          final isPicked = drop.userReaction == emoji;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => widget.onReactEmoji(emoji),
              borderRadius: BorderRadius.circular(999),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isPicked
                      ? AppColors.veilPurple.withValues(alpha: 0.28)
                      : AppColors.bgElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isPicked
                        ? AppColors.veilPurple
                        : AppColors.bgCardStroke,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(emoji, style: const TextStyle(fontSize: 14)),
                    if (count > 0) ...<Widget>[
                      const SizedBox(width: 4),
                      Text(
                        '$count',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
        const Spacer(),
        IconButton(
          onPressed: widget.onOpenStory,
          tooltip: 'Open Story View',
          icon: const Icon(
            Icons.open_in_full_rounded,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
