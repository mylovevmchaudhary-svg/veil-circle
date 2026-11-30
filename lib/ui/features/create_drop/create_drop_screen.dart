import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/models/mystery_drop.dart';
import '../../core/widgets/veil_widgets.dart';
import 'create_drop_view_model.dart';

/// Studio screen for dropping either a Mystery Snap/Confession or a Short Reel.
class CreateDropScreen extends StatefulWidget {
  const CreateDropScreen({
    super.key,
    required this.viewModel,
    required this.onPublishedDrop,
    required this.onPublishedReel,
    this.onOpenCamera,
  });

  final CreateDropViewModel viewModel;
  final VoidCallback onPublishedDrop;
  final VoidCallback onPublishedReel;
  final VoidCallback? onOpenCamera;

  @override
  State<CreateDropScreen> createState() => _CreateDropScreenState();
}

class _CreateDropScreenState extends State<CreateDropScreen> {
  final TextEditingController _teaserCtrl = TextEditingController();
  final TextEditingController _revealedCtrl = TextEditingController();
  final TextEditingController _hintCtrl = TextEditingController();
  final TextEditingController _sceneTagCtrl =
      TextEditingController(text: 'Late Night • Secret Spot');
  final TextEditingController _opt1Ctrl = TextEditingController();
  final TextEditingController _opt2Ctrl = TextEditingController();
  final TextEditingController _opt3Ctrl = TextEditingController();

  final TextEditingController _reelTitleCtrl = TextEditingController();
  final TextEditingController _reelCaptionCtrl = TextEditingController();
  final TextEditingController _reelAudioCtrl =
      TextEditingController(text: 'Midnight Synth Loop');
  final TextEditingController _reelTagCtrl =
      TextEditingController(text: 'Chai & Midnight');
  final TextEditingController _spoilerCtrl = TextEditingController(
    text: 'Tap to see the unexpected plot twist!',
  );

  @override
  void dispose() {
    _teaserCtrl.dispose();
    _revealedCtrl.dispose();
    _hintCtrl.dispose();
    _sceneTagCtrl.dispose();
    _opt1Ctrl.dispose();
    _opt2Ctrl.dispose();
    _opt3Ctrl.dispose();
    _reelTitleCtrl.dispose();
    _reelCaptionCtrl.dispose();
    _reelAudioCtrl.dispose();
    _reelTagCtrl.dispose();
    _spoilerCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = widget.viewModel;
    if (vm.mode == CreateContentMode.mysteryDrop) {
      final ok = await vm.publishDrop(
        teaserPrompt: _teaserCtrl.text,
        revealedCaption: _revealedCtrl.text,
        clueHint: _hintCtrl.text,
        clueOptions: <String>[
          _opt1Ctrl.text,
          _opt2Ctrl.text,
          _opt3Ctrl.text,
        ],
        sceneTag: _sceneTagCtrl.text,
      );
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Add both a Teaser Clue and the Revealed Caption first!',
            ),
          ),
        );
        return;
      }
      _teaserCtrl.clear();
      _revealedCtrl.clear();
      _hintCtrl.clear();
      _opt1Ctrl.clear();
      _opt2Ctrl.clear();
      _opt3Ctrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mystery Drop posted! Streak +1 & +40 Aura 🔥'),
        ),
      );
      widget.onPublishedDrop();
    } else {
      final ok = await vm.publishReel(
        title: _reelTitleCtrl.text,
        caption: _reelCaptionCtrl.text,
        audioTrack: _reelAudioCtrl.text,
        circleTag: _reelTagCtrl.text,
        spoilerPrompt: _spoilerCtrl.text,
      );
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a Reel title before posting!')),
        );
        return;
      }
      _reelTitleCtrl.clear();
      _reelCaptionCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reel published to Circle Feed +30 Aura 🎬'),
        ),
      );
      widget.onPublishedReel();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (BuildContext context, _) {
        final vm = widget.viewModel;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Drop Studio',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Wrap a snap behind a Mystery Veil or post a Vertical Reel.',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.onOpenCamera != null) ...<Widget>[
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: widget.onOpenCamera,
                        icon: const Icon(Icons.camera_alt_rounded, size: 17),
                        label: const Text('Snap Cam'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _ModeTab(
                        label: 'Mystery Snap',
                        icon: Icons.visibility_off_rounded,
                        selected: vm.mode == CreateContentMode.mysteryDrop,
                        onTap: () => vm.setMode(CreateContentMode.mysteryDrop),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ModeTab(
                        label: 'Short Reel',
                        icon: Icons.play_circle_fill_rounded,
                        selected: vm.mode == CreateContentMode.shortReel,
                        onTap: () => vm.setMode(CreateContentMode.shortReel),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Stack(
                  children: <Widget>[
                    DropVisualCanvas(
                      preset: vm.themePreset,
                      sceneTag: vm.mode == CreateContentMode.mysteryDrop
                          ? _sceneTagCtrl.text
                          : (_reelTitleCtrl.text.isEmpty
                              ? 'Reel Canvas Preview'
                              : _reelTitleCtrl.text),
                      isVeiled: vm.mode == CreateContentMode.mysteryDrop
                          ? vm.previewVeiled
                          : vm.hasMysterySpoiler && vm.previewVeiled,
                      veilStyle: vm.veilStyle,
                      localImagePath: vm.localImagePath,
                      height: 180,
                    ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: ActionChip(
                        backgroundColor: Colors.black.withValues(alpha: 0.65),
                        label: Text(
                          vm.previewVeiled ? 'Preview: Veiled' : 'Preview: Clear',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: vm.togglePreviewVeil,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: vm.pickFromGallery,
                        icon: const Icon(Icons.photo_library_rounded, size: 18),
                        label: const Text('Gallery Photo'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: vm.captureFromCamera,
                        icon: const Icon(Icons.camera_alt_rounded, size: 18),
                        label: const Text('Camera Snap'),
                      ),
                    ),
                    if (vm.localImagePath != null) ...<Widget>[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: vm.clearPickedImage,
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Remove Photo',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Mood Backdrop',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: DropThemePreset.values.map((preset) {
                      final selected = vm.themePreset == preset;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          label: Text(preset.label),
                          onSelected: (_) => vm.setThemePreset(preset),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                if (vm.mode == CreateContentMode.mysteryDrop)
                  _buildMysteryForm(vm)
                else
                  _buildReelForm(vm),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ElevatedButton.icon(
                      key: const Key('publish_drop_btn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: vm.isSubmitting ? null : _submit,
                      icon: Icon(
                        vm.mode == CreateContentMode.mysteryDrop
                            ? Icons.auto_fix_high_rounded
                            : Icons.movie_creation_rounded,
                      ),
                      label: Text(
                        vm.mode == CreateContentMode.mysteryDrop
                            ? 'Drop Mystery Snap (+40 Aura)'
                            : 'Publish Vertical Reel (+30 Aura)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMysteryForm(CreateDropViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          key: const Key('teaser_input'),
          controller: _teaserCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Teaser Clue (Visible while blurred)',
            hintText: 'e.g., Guess who surprised us at midnight chai!',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('revealed_input'),
          controller: _revealedCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Secret Reveal Caption (Shown after unlock)',
            hintText: 'e.g., Kabir showed up straight from the station!',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _sceneTagCtrl,
          decoration: const InputDecoration(
            labelText: 'Scene Tag',
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Veil Style',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: VeilStyle.values.map((style) {
            return ChoiceChip(
              selected: vm.veilStyle == style,
              showCheckmark: false,
              label: Text(style.label),
              onSelected: (_) => vm.setVeilStyle(style),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        const Text(
          'How Friends Unlock It',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: UnlockRule.values.map((rule) {
            return ChoiceChip(
              selected: vm.unlockRule == rule,
              showCheckmark: false,
              label: Text(rule.label),
              onSelected: (_) => vm.setUnlockRule(rule),
            );
          }).toList(),
        ),
        if (vm.unlockRule == UnlockRule.guessClue) ...<Widget>[
          const SizedBox(height: 12),
          TextField(
            controller: _hintCtrl,
            decoration: const InputDecoration(
              labelText: 'Optional Hint',
              hintText: 'e.g., Starts with M or near the seaface',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _opt1Ctrl,
                  decoration: const InputDecoration(labelText: 'Option 1'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _opt2Ctrl,
                  decoration: const InputDecoration(labelText: 'Option 2'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _opt3Ctrl,
            decoration: const InputDecoration(labelText: 'Option 3'),
          ),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              const Text(
                'Correct Answer:',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ...List<Widget>.generate(3, (i) {
                return ChoiceChip(
                  selected: vm.correctOptionIndex == i,
                  showCheckmark: false,
                  label: Text('#${i + 1}'),
                  onSelected: (_) => vm.setCorrectOptionIndex(i),
                );
              }),
            ],
          ),
        ],
        const SizedBox(height: 10),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Anonymous Confession Mode',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          subtitle: const Text(
            'Hide your name and avatar until a friend unlocks the drop.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          value: vm.isAnonymous,
          onChanged: vm.setAnonymous,
        ),
        if (vm.circles.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          const Text(
            'Post to Circle',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: vm.circles.map((c) {
              return ChoiceChip(
                selected: vm.selectedCircleId == c.id,
                showCheckmark: false,
                label: Text('${c.emoji} ${c.name}'),
                onSelected: (_) => vm.setSelectedCircleId(c.id),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildReelForm(CreateDropViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextField(
          key: const Key('reel_title_input'),
          controller: _reelTitleCtrl,
          decoration: const InputDecoration(
            labelText: 'Reel Title',
            hintText: 'e.g., 2 AM Rooftop Jam Session',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _reelCaptionCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Caption',
            hintText: 'Share the story behind this clip...',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: _reelAudioCtrl,
                decoration: const InputDecoration(labelText: 'Audio Track'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _reelTagCtrl,
                decoration: const InputDecoration(labelText: 'Circle Tag'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Mystery Spoiler Veil',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          subtitle: const Text(
            'Blur the reel preview until viewers tap to reveal.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          value: vm.hasMysterySpoiler,
          onChanged: vm.setHasMysterySpoiler,
        ),
        if (vm.hasMysterySpoiler)
          TextField(
            controller: _spoilerCtrl,
            decoration: const InputDecoration(
              labelText: 'Spoiler Teaser Prompt',
            ),
          ),
      ],
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.brandGradient : null,
          color: selected ? null : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.bgCardStroke,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
