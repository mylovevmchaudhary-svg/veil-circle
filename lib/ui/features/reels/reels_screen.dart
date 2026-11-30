import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/time_formatter.dart';
import '../../../domain/models/reel_item.dart';
import '../../core/widgets/veil_widgets.dart';
import 'reels_view_model.dart';

/// Full-screen vertical Reels feed with Mystery Spoiler mode, double-tap
/// hearts, interactive playback beat visualizer, and comments bottom sheet.
class ReelsScreen extends StatefulWidget {
  const ReelsScreen({
    super.key,
    required this.viewModel,
    required this.onCreateReelTap,
    this.isActive = true,
  });

  final ReelsViewModel viewModel;
  final VoidCallback onCreateReelTap;
  final bool isActive;

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _pulseController;
  bool _isPaused = false;
  String? _heartBurstReelId;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.isActive) {
      _pulseController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ReelsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive && !_isPaused) {
        _pulseController.repeat();
      } else {
        _pulseController.stop();
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _pulseController.stop();
      } else {
        _pulseController.repeat();
      }
    });
  }

  Future<void> _onDoubleTapReel(ReelItem reel) async {
    setState(() => _heartBurstReelId = reel.id);
    await widget.viewModel.toggleLike(reel.id, forceLike: true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (mounted && _heartBurstReelId == reel.id) {
      setState(() => _heartBurstReelId = null);
    }
  }

  Future<void> _openCommentsSheet(ReelItem reel) async {
    final commentCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext ctx) {
        return ListenableBuilder(
          listenable: widget.viewModel,
          builder: (BuildContext _, __) {
            final latestReel = widget.viewModel.reels.firstWhere(
              (r) => r.id == reel.id,
              orElse: () => reel,
            );

            return Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                16,
                18,
                MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: SizedBox(
                height: 390,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.bgCardStroke,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Circle Comments (${latestReel.commentsCount})',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: latestReel.comments.isEmpty
                          ? const Center(
                              child: Text(
                                'No comments yet — drop the first vibe!',
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            )
                          : ListView.separated(
                              itemCount: latestReel.comments.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (BuildContext _, int i) {
                                final comment = latestReel.comments[i];
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    CircleAvatar(
                                      radius: 17,
                                      backgroundColor: AppColors.bgElevated,
                                      child: Text(comment.authorEmoji),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Row(
                                            children: <Widget>[
                                              Text(
                                                comment.authorName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                TimeFormatter.timeAgo(
                                                  comment.createdAt,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: AppColors.textMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            comment.text,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: commentCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Add a reaction or comment...',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: () async {
                            final text = commentCtrl.text;
                            if (text.trim().isEmpty) return;
                            commentCtrl.clear();
                            await widget.viewModel.addComment(reel.id, text);
                          },
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (BuildContext context, _) {
        final reels = widget.viewModel.reels;
        if (reels.isEmpty) {
          return Center(
            child: FilledButton.icon(
              onPressed: widget.onCreateReelTap,
              icon: const Icon(Icons.videocam_rounded),
              label: const Text('Create First Reel'),
            ),
          );
        }

        return Stack(
          children: <Widget>[
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: reels.length,
              onPageChanged: widget.viewModel.setActiveIndex,
              itemBuilder: (BuildContext context, int index) {
                final reel = reels[index];
                return _ReelPage(
                  reel: reel,
                  pulse: _pulseController,
                  isPaused: _isPaused,
                  showHeartBurst: _heartBurstReelId == reel.id,
                  onTapCanvas: _togglePlayPause,
                  onDoubleTap: () => _onDoubleTapReel(reel),
                  onLikeTap: () => widget.viewModel.toggleLike(reel.id),
                  onCommentTap: () => _openCommentsSheet(reel),
                  onSaveTap: () => widget.viewModel.toggleSave(reel.id),
                  onFollowTap: () => widget.viewModel.toggleFollow(reel.id),
                  onShareTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Shared "${reel.title}" link to your circle!',
                        ),
                      ),
                    );
                  },
                  onUnveilSpoiler: () async {
                    await widget.viewModel.unveilSpoiler(reel.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Reel spoiler unveiled +10 Aura ✨'),
                      ),
                    );
                  },
                );
              },
            ),
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          const Flexible(
                            child: Text(
                              'Circle Reels',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                shadows: <Shadow>[
                                  Shadow(blurRadius: 12, color: Colors.black54),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.neonCoral.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'LIVE',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.45),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: widget.onCreateReelTap,
                      icon: const Icon(Icons.video_call_rounded),
                      tooltip: 'Create Reel',
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ReelPage extends StatelessWidget {
  const _ReelPage({
    required this.reel,
    required this.pulse,
    required this.isPaused,
    required this.showHeartBurst,
    required this.onTapCanvas,
    required this.onDoubleTap,
    required this.onLikeTap,
    required this.onCommentTap,
    required this.onSaveTap,
    required this.onFollowTap,
    required this.onShareTap,
    required this.onUnveilSpoiler,
  });

  final ReelItem reel;
  final Animation<double> pulse;
  final bool isPaused;
  final bool showHeartBurst;
  final VoidCallback onTapCanvas;
  final VoidCallback onDoubleTap;
  final VoidCallback onLikeTap;
  final VoidCallback onCommentTap;
  final VoidCallback onSaveTap;
  final VoidCallback onFollowTap;
  final VoidCallback onShareTap;
  final VoidCallback onUnveilSpoiler;

  @override
  Widget build(BuildContext context) {
    final colors = reel.themePreset.gradientColors;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Positioned.fill(
          child: GestureDetector(
            onTap: onTapCanvas,
            onDoubleTap: onDoubleTap,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                _buildVisualBackdrop(colors),
                if (reel.isCurrentlyVeiled)
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.42),
                    ),
                  ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.black.withValues(alpha: 0.42),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.85),
                      ],
                      stops: const <double>[0.0, 0.42, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
          if (reel.isCurrentlyVeiled)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.neonCoral.withValues(alpha: 0.65),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.visibility_off_rounded,
                        size: 38,
                        color: AppColors.neonCoral,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'MYSTERY SPOILER VEIL',
                        style: TextStyle(
                          color: AppColors.neonCoral,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        reel.spoilerPrompt,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.veilPurple,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: onUnveilSpoiler,
                        icon: const Icon(Icons.lock_open_rounded, size: 18),
                        label: const Text('Tap to Unveil Twist'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (isPaused && !reel.isCurrentlyVeiled)
            Center(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.55),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 46,
                ),
              ),
            ),
          if (showHeartBurst)
            const Center(
              child: Icon(
                Icons.favorite_rounded,
                color: AppColors.neonCoral,
                size: 108,
              ),
            ),
          Positioned(
            right: 12,
            bottom: 104,
            child: Column(
              children: <Widget>[
                _ReelRailButton(
                  icon: reel.isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: TimeFormatter.compactCount(reel.likesCount),
                  color: reel.isLiked ? AppColors.neonCoral : Colors.white,
                  onTap: onLikeTap,
                ),
                const SizedBox(height: 16),
                _ReelRailButton(
                  icon: Icons.chat_bubble_rounded,
                  label: TimeFormatter.compactCount(reel.commentsCount),
                  color: Colors.white,
                  onTap: onCommentTap,
                ),
                const SizedBox(height: 16),
                _ReelRailButton(
                  icon: reel.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  label: reel.isSaved ? 'Saved' : 'Save',
                  color: reel.isSaved ? AppColors.streakAmber : Colors.white,
                  onTap: onSaveTap,
                ),
                const SizedBox(height: 16),
                _ReelRailButton(
                  icon: Icons.near_me_rounded,
                  label: TimeFormatter.compactCount(reel.sharesCount),
                  color: Colors.white,
                  onTap: onShareTap,
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 84,
            bottom: 92,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '# ${reel.circleTag} • ${reel.durationSeconds}s',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    CircleAvatarRing(
                      emoji: reel.creatorEmoji,
                      accentColor: AppColors.neonCoral,
                      size: 38,
                      hasActiveVeil: true,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        reel.creatorHandle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: reel.isFollowingCreator
                              ? AppColors.emeraldUnlock
                              : Colors.white.withValues(alpha: 0.7),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: onFollowTap,
                      child: Text(
                        reel.isFollowingCreator ? 'In Circle ✓' : 'Follow',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  reel.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reel.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.music_note_rounded,
                      color: AppColors.cyanGlow,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        reel.audioTrack,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 76,
            child: AnimatedBuilder(
              animation: pulse,
              builder: (BuildContext _, __) {
                return LinearProgressIndicator(
                  value: pulse.value,
                  minHeight: 2.5,
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.neonCoral),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildVisualBackdrop(List<Color> colors) {
    if (reel.localImagePath != null && reel.localImagePath!.isNotEmpty) {
      final file = File(reel.localImagePath!);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildAnimatedStage(colors),
        );
      }
    }
    return _buildAnimatedStage(colors);
  }

  Widget _buildAnimatedStage(List<Color> colors) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (BuildContext context, _) {
        final angle = pulse.value * 2 * math.pi;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment(math.cos(angle) * 0.5, -1),
              end: Alignment(-math.sin(angle) * 0.5, 1),
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Transform.scale(
                  scale: 1.0 + math.sin(angle) * 0.06,
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.28),
                        width: 1.6,
                      ),
                    ),
                    child: Icon(
                      reel.themePreset.moodIcon,
                      size: 52,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List<Widget>.generate(7, (i) {
                    final barHeight =
                        12 + (math.sin(angle + i * 0.9).abs() * 24);
                    return Container(
                      width: 5,
                      height: barHeight,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReelRailButton extends StatelessWidget {
  const _ReelRailButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.4),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
