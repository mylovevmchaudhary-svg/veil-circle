import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/mystery_drop.dart';
import '../../core/widgets/veil_widgets.dart';
import 'mystery_feed_view_model.dart';
import 'widgets/mystery_drop_card.dart';
import 'widgets/story_veil_viewer.dart';

/// Home screen showcasing Close Circle Streak Rings and the Mystery Reveal Feed.
class MysteryFeedScreen extends StatelessWidget {
  const MysteryFeedScreen({
    super.key,
    required this.viewModel,
    required this.onCreateTap,
    this.onOpenCamera,
  });

  final MysteryFeedViewModel viewModel;
  final VoidCallback onCreateTap;
  final VoidCallback? onOpenCamera;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (BuildContext context, _) {
        final drops = viewModel.filteredDrops;
        final user = viewModel.currentUser;
        final friends = viewModel.friends;

        return SafeArea(
          child: CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                  child: Row(
                    children: <Widget>[
                      const VeilBrandEmblem(size: 36),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'VeilCircle',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              'Mystery Snaps & Close Streaks',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onOpenCamera != null) ...<Widget>[
                        IconButton.filledTonal(
                          key: const Key('open_snap_camera_btn'),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.bgElevated,
                            foregroundColor: AppColors.cyanGlow,
                            padding: const EdgeInsets.all(6),
                            minimumSize: const Size(34, 34),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: onOpenCamera,
                          tooltip: 'Open Snap Camera',
                          icon: const Icon(Icons.camera_alt_rounded, size: 17),
                        ),
                        const SizedBox(width: 6),
                      ],
                      StreakPill(days: user.streakCount, compact: true),
                      const SizedBox(width: 6),
                      AuraBadge(points: user.auraPoints),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 102,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    itemCount: friends.length + 1,
                    itemBuilder: (BuildContext context, int index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Column(
                            children: <Widget>[
                              GestureDetector(
                                onTap: onCreateTap,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: <Widget>[
                                    CircleAvatarRing(
                                      emoji: user.avatarEmoji,
                                      accentColor: user.accentColor,
                                      size: 58,
                                    ),
                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: Container(
                                        width: 22,
                                        height: 22,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: AppColors.brandGradient,
                                        ),
                                        child: const Icon(
                                          Icons.add_rounded,
                                          color: Colors.white,
                                          size: 15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Drop Veil',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final friend = friends[index - 1];
                      final isSelected =
                          viewModel.selectedAuthorFilterId == friend.id;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          children: <Widget>[
                            CircleAvatarRing(
                              emoji: friend.avatarEmoji,
                              accentColor: friend.accentColor,
                              size: 58,
                              hasActiveVeil: friend.hasUnrevealedDrop,
                              streakDays: friend.streakCount,
                              onTap: () {
                                final friendDrops =
                                    viewModel.dropsForAuthor(friend.id);
                                if (friendDrops.isNotEmpty) {
                                  _openStoryViewer(
                                    context,
                                    friendDrops.map((d) => d.id).toList(),
                                    0,
                                  );
                                } else {
                                  viewModel.toggleAuthorFilter(friend.id);
                                }
                              },
                            ),
                            const SizedBox(height: 6),
                            Text(
                              friend.displayName,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppColors.cyanGlow
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 46,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: FeedFilterMode.values.map((mode) {
                      final selected = viewModel.filterMode == mode;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.veilPurple,
                          backgroundColor: AppColors.bgSurface,
                          side: BorderSide(
                            color: selected
                                ? AppColors.veilPurple
                                : AppColors.bgCardStroke,
                          ),
                          label: Text(
                            mode.label,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          onSelected: (_) => viewModel.setFilterMode(mode),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 10)),
              if (drops.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 46,
                            color: AppColors.veilPurple,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'No mystery drops in this filter yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Be the first to drop a blurred snap or confession for your circle.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: onCreateTap,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Create Mystery Drop'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  sliver: SliverList.builder(
                    itemCount: drops.length,
                    itemBuilder: (BuildContext context, int index) {
                      final drop = drops[index];
                      return MysteryDropCard(
                        key: Key('drop_card_${drop.id}'),
                        drop: drop,
                        onGuessOption: (int optionIndex) async {
                          final res =
                              await viewModel.guessClue(drop.id, optionIndex);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(res.message)),
                          );
                        },
                        onReactEmoji: (String emoji) async {
                          final unlockedNow =
                              await viewModel.reactToDrop(drop.id, emoji);
                          if (!context.mounted) return;
                          if (unlockedNow) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Reaction threshold hit! Drop Unveiled +25 Aura 🎉',
                                ),
                              ),
                            );
                          }
                        },
                        onInstantUnlock: () async {
                          await viewModel.unlockInstant(drop.id);
                        },
                        onOpenStory: () => _openStoryViewer(
                          context,
                          drops.map((MysteryDrop d) => d.id).toList(),
                          index,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _openStoryViewer(
    BuildContext context,
    List<String> dropIds,
    int initialIndex,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoryVeilViewer(
          viewModel: viewModel,
          dropIds: dropIds,
          initialIndex: initialIndex,
        ),
      ),
    );
  }
}
