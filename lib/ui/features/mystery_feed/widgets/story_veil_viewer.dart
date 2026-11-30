import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/time_formatter.dart';
import '../../../../domain/models/mystery_drop.dart';
import '../../../core/widgets/veil_widgets.dart';
import '../mystery_feed_view_model.dart';

/// Full-screen Snapchat/Instagram-style Mystery Story viewer with tap-to-unveil
/// clue challenges, quick circle reactions, and View-Once self-destruct countdown.
class StoryVeilViewer extends StatefulWidget {
  const StoryVeilViewer({
    super.key,
    required this.viewModel,
    required this.dropIds,
    this.initialIndex = 0,
  });

  final MysteryFeedViewModel viewModel;
  final List<String> dropIds;
  final int initialIndex;

  @override
  State<StoryVeilViewer> createState() => _StoryVeilViewerState();
}

class _StoryVeilViewerState extends State<StoryVeilViewer> {
  late int _currentIndex;
  Timer? _burnTimer;
  String? _activeTimerDropId;
  int? _secondsRemaining;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(
      0,
      widget.dropIds.isEmpty ? 0 : widget.dropIds.length - 1,
    );
  }

  @override
  void dispose() {
    _burnTimer?.cancel();
    super.dispose();
  }

  void _syncBurnTimer(MysteryDrop drop) {
    if (!drop.isUnlocked || !drop.isTimedSnap || drop.isBurned) {
      if (_activeTimerDropId == drop.id) {
        _burnTimer?.cancel();
        _activeTimerDropId = null;
        _secondsRemaining = null;
      }
      return;
    }
    if (_activeTimerDropId == drop.id) return;

    _burnTimer?.cancel();
    _activeTimerDropId = drop.id;
    _secondsRemaining = drop.selfDestructSeconds;
    _burnTimer = Timer.periodic(const Duration(seconds: 1), (Timer t) async {
      if (!mounted) {
        t.cancel();
        return;
      }
      final current = _secondsRemaining ?? 0;
      if (current <= 1) {
        t.cancel();
        setState(() => _secondsRemaining = 0);
        await widget.viewModel.burnTimedDrop(drop.id);
      } else {
        setState(() => _secondsRemaining = current - 1);
      }
    });
  }

  void _nextStory() {
    _burnTimer?.cancel();
    _activeTimerDropId = null;
    if (_currentIndex < widget.dropIds.length - 1) {
      setState(() => _currentIndex++);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _prevStory() {
    if (_currentIndex > 0) {
      _burnTimer?.cancel();
      _activeTimerDropId = null;
      setState(() => _currentIndex--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (BuildContext context, _) {
          if (widget.dropIds.isEmpty) {
            return const Center(child: Text('No stories right now'));
          }

          final currentId = widget.dropIds[_currentIndex];
          final drop = widget.viewModel.filteredDrops.firstWhere(
            (d) => d.id == currentId,
            orElse: () => _fallbackDrop(currentId),
          );

          _syncBurnTimer(drop);

          return SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: List<Widget>.generate(widget.dropIds.length, (i) {
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          height: 3.5,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: i <= _currentIndex
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: <Widget>[
                      CircleAvatarRing(
                        emoji: drop.visibleAuthorEmoji,
                        accentColor: AppColors.veilPurple,
                        size: 38,
                        hasActiveVeil: !drop.isUnlocked,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              drop.visibleAuthorName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              '${drop.circleName} • ${TimeFormatter.timeAgo(drop.createdAt)}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_secondsRemaining != null &&
                          drop.isUnlocked &&
                          !drop.isBurned)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.neonCoral,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '💣 ${_secondsRemaining}s',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        )
                      else
                        StreakPill(days: drop.authorStreak, compact: true),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: drop.isBurned
                        ? Container(
                            decoration: BoxDecoration(
                              color: AppColors.bgSurface,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: AppColors.neonCoral.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Text(
                                    '💥',
                                    style: TextStyle(fontSize: 54),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Snap Self-Destructed!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton(
                                    onPressed: _nextStory,
                                    child: const Text('Next Story'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Stack(
                            children: <Widget>[
                              DropVisualCanvas(
                                preset: drop.themePreset,
                                sceneTag: drop.sceneTag,
                                isVeiled: !drop.isUnlocked,
                                veilStyle: drop.veilStyle,
                                localImagePath: drop.localImagePath,
                                filterPreset: drop.filterPreset,
                                stickerBadge: drop.stickerBadge,
                                overlayCaption: drop.overlayCaption,
                                height: double.infinity,
                                borderRadius: 28,
                                overlayChild: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        drop.isUnlocked
                                            ? drop.revealedCaption
                                            : drop.teaserPrompt,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          height: 1.35,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      if (!drop.isUnlocked &&
                                          drop.unlockRule ==
                                              UnlockRule.guessClue &&
                                          drop.clueOptions.isNotEmpty)
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: List<Widget>.generate(
                                            drop.clueOptions.length,
                                            (idx) => ActionChip(
                                              backgroundColor:
                                                  AppColors.bgSurface,
                                              label: Text(
                                                drop.clueOptions[idx],
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              onPressed: () async {
                                                final res = await widget
                                                    .viewModel
                                                    .guessClue(drop.id, idx);
                                                if (!context.mounted) return;
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(res.message),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        )
                                      else if (!drop.isUnlocked)
                                        FilledButton.icon(
                                          onPressed: () async {
                                            if (drop.unlockRule ==
                                                UnlockRule.mutualReactions) {
                                              await widget.viewModel
                                                  .reactToDrop(drop.id, '🔥');
                                            } else {
                                              await widget.viewModel
                                                  .unlockInstant(drop.id);
                                            }
                                          },
                                          icon:
                                              const Icon(Icons.lock_open_rounded),
                                          label: Text(
                                            drop.unlockRule ==
                                                    UnlockRule.mutualReactions
                                                ? 'Send 🔥 to Unlock (${drop.currentReactions}/${drop.requiredReactions})'
                                                : (drop.isTimedSnap
                                                    ? 'Unveil ${drop.selfDestructSeconds}s Bomb Snap'
                                                    : 'Unveil Story'),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                top: 0,
                                bottom: 150,
                                width: 72,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onTap: _prevStory,
                                ),
                              ),
                              Positioned(
                                right: 0,
                                top: 0,
                                bottom: 150,
                                width: 72,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onTap: _nextStory,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  MysteryDrop _fallbackDrop(String id) {
    final all = widget.viewModel.filteredDrops;
    if (all.isNotEmpty) return all.first;
    final now = DateTime.now();
    return MysteryDrop(
      id: id,
      authorId: 'u',
      authorName: 'Circle',
      authorHandle: '@circle',
      authorEmoji: '🔮',
      circleId: 'c',
      circleName: 'Close Circle',
      isAnonymous: false,
      teaserPrompt: 'Moment expired',
      revealedCaption: '',
      clueHint: '',
      clueOptions: const <String>[],
      correctOptionIndex: 0,
      veilStyle: VeilStyle.frostedBlur,
      unlockRule: UnlockRule.instantCircle,
      themePreset: DropThemePreset.midnightNeon,
      requiredReactions: 1,
      currentReactions: 1,
      isUnlocked: true,
      authorStreak: 1,
      reactionCounts: const <String, int>{},
      createdAt: now,
      expiresAt: now,
    );
  }
}
