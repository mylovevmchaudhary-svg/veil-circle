import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/mystery_drop.dart';

/// Glowing VeilCircle emblem used on Onboarding and headers.
class VeilBrandEmblem extends StatelessWidget {
  const VeilBrandEmblem({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.brandGradient,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.veilPurple.withValues(alpha: 0.45),
            blurRadius: size * 0.42,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.72,
          height: size * 0.72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bgDeep.withValues(alpha: 0.85),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 1.4,
            ),
          ),
          child: Icon(
            Icons.visibility_off_rounded,
            size: size * 0.38,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Compact streak badge showing active daily flame count.
class StreakPill extends StatelessWidget {
  const StreakPill({
    super.key,
    required this.days,
    this.compact = false,
  });

  final int days;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 11,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.streakGradient,
        borderRadius: BorderRadius.circular(999),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.streakAmber.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '🔥',
            style: TextStyle(fontSize: compact ? 11 : 13),
          ),
          const SizedBox(width: 4),
          Text(
            '${days}d',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: compact ? 11 : 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact pill displaying earned Mystery Aura score.
class AuraBadge extends StatelessWidget {
  const AuraBadge({super.key, required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.veilPurple.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.auto_awesome_rounded,
            size: 14,
            color: AppColors.cyanGlow,
          ),
          const SizedBox(width: 5),
          Text(
            '$points Aura',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular avatar with Instagram/Snapchat-inspired unrevealed mystery ring.
class CircleAvatarRing extends StatelessWidget {
  const CircleAvatarRing({
    super.key,
    required this.emoji,
    required this.accentColor,
    this.size = 58,
    this.hasActiveVeil = false,
    this.streakDays,
    this.onTap,
  });

  final String emoji;
  final Color accentColor;
  final double size;
  final bool hasActiveVeil;
  final int? streakDays;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(2.8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: hasActiveVeil
                ? AppColors.brandGradient
                : LinearGradient(
                    colors: <Color>[
                      accentColor.withValues(alpha: 0.7),
                      AppColors.bgCardStroke,
                    ],
                  ),
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgSurface,
              border: Border.all(color: AppColors.bgDeep, width: 2),
            ),
            child: Center(
              child: Text(
                emoji,
                style: TextStyle(fontSize: size * 0.42),
              ),
            ),
          ),
        ),
        if (streakDays != null && streakDays! > 0)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.bgDeep,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.streakAmber.withValues(alpha: 0.75),
                ),
              ),
              child: Text(
                '🔥$streakDays',
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.streakAmber,
                ),
              ),
            ),
          ),
      ],
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }
}

/// Renders either a local/network snap photo or a rich atmospheric preset canvas,
/// optionally covered by an interactive blurred Mystery Veil overlay.
class DropVisualCanvas extends StatelessWidget {
  const DropVisualCanvas({
    super.key,
    required this.preset,
    required this.sceneTag,
    required this.isVeiled,
    required this.veilStyle,
    this.localImagePath,
    this.height = 240,
    this.borderRadius = 20,
    this.overlayChild,
    this.filterPreset = SnapFilterPreset.normal,
    this.stickerBadge,
    this.overlayCaption,
  });

  final DropThemePreset preset;
  final String sceneTag;
  final bool isVeiled;
  final VeilStyle veilStyle;
  final String? localImagePath;
  final double height;
  final double borderRadius;
  final Widget? overlayChild;
  final SnapFilterPreset filterPreset;
  final String? stickerBadge;
  final String? overlayCaption;

  @override
  Widget build(BuildContext context) {
    final colors = preset.gradientColors;
    final rawLayer = _buildBackgroundLayer(colors);
    final filteredLayer = filterPreset.colorFilter == null
        ? rawLayer
        : ColorFiltered(colorFilter: filterPreset.colorFilter!, child: rawLayer);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            filteredLayer,
            if (isVeiled) _buildVeilFilterOverlay(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.black.withValues(alpha: 0.14),
                    Colors.black.withValues(alpha: isVeiled ? 0.56 : 0.34),
                  ],
                ),
              ),
            ),
            if (!isVeiled && stickerBadge != null && stickerBadge!.isNotEmpty)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.45),
                  ),
                  child: Text(
                    stickerBadge!,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
            if (!isVeiled &&
                overlayCaption != null &&
                overlayCaption!.isNotEmpty)
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    overlayCaption!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            if (overlayChild != null) overlayChild!,
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundLayer(List<Color> colors) {
    if (localImagePath != null && localImagePath!.isNotEmpty) {
      final file = File(localImagePath!);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildArtisticCanvas(colors),
        );
      }
    }
    return _buildArtisticCanvas(colors);
  }

  Widget _buildArtisticCanvas(List<Color> colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -32,
            right: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -44,
            left: -24,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.22),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Icon(
                    preset.moodIcon,
                    size: 38,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    sceneTag,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVeilFilterOverlay() {
    final blurSigma = switch (veilStyle) {
      VeilStyle.frostedBlur => 18.0,
      VeilStyle.pixelVeil => 14.0,
      VeilStyle.noirSilhouette => 22.0,
      VeilStyle.confessionMask => 20.0,
    };

    final tint = switch (veilStyle) {
      VeilStyle.frostedBlur => AppColors.veilPurple.withValues(alpha: 0.16),
      VeilStyle.pixelVeil => AppColors.cyanGlow.withValues(alpha: 0.14),
      VeilStyle.noirSilhouette => Colors.black.withValues(alpha: 0.52),
      VeilStyle.confessionMask => AppColors.neonCoral.withValues(alpha: 0.22),
    };

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
      child: Container(color: tint),
    );
  }
}
