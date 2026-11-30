import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/social_repository.dart';
import '../../../data/services/snap_camera_service.dart';
import '../../../domain/models/mystery_drop.dart';
import '../../core/widgets/veil_widgets.dart';

/// Snapchat-inspired Live Camera, Color Filter & View-Once Snap Studio.
/// Automatically falls back to a Studio Canvas Viewfinder when running on
/// emulators or test environments without hardware camera access.
class SnapCameraScreen extends StatefulWidget {
  const SnapCameraScreen({
    super.key,
    required this.repository,
    required this.cameraService,
  });

  final SocialRepository repository;
  final SnapCameraService cameraService;

  @override
  State<SnapCameraScreen> createState() => _SnapCameraScreenState();
}

class _SnapCameraScreenState extends State<SnapCameraScreen> {
  List<CameraDescription> _cameras = <CameraDescription>[];
  CameraController? _controller;
  int _cameraIndex = 0;
  bool _flashOn = false;
  bool _isInitializing = true;
  bool _isSending = false;

  String? _capturedImagePath;
  bool _isCapturedStage = false;

  SnapFilterPreset _filter = SnapFilterPreset.cyberNeon;
  DropThemePreset _studioBackdrop = DropThemePreset.midnightNeon;
  String? _selectedSticker = '🔥';
  int? _selfDestructSeconds = 5;
  UnlockRule _unlockRule = UnlockRule.instantCircle;
  bool _isAnonymous = false;

  final TextEditingController _overlayCaptionCtrl = TextEditingController();
  final TextEditingController _teaserCtrl = TextEditingController();

  static const List<String> _stickers = <String>[
    '🔥',
    '💣',
    '🤫',
    '👀',
    '⚡',
    '☕',
  ];

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await widget.cameraService.getAvailableCameras();
    if (!mounted) return;
    _cameras = cameras;
    if (cameras.isEmpty) {
      setState(() => _isInitializing = false);
      return;
    }
    await _startController(cameras[_cameraIndex]);
  }

  Future<void> _startController(CameraDescription description) async {
    final old = _controller;
    _controller = null;
    await old?.dispose();

    final ctrl = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _controller = ctrl;
        _isInitializing = false;
      });
    } catch (_) {
      await ctrl.dispose();
      if (mounted) {
        setState(() {
          _controller = null;
          _isInitializing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _overlayCaptionCtrl.dispose();
    _teaserCtrl.dispose();
    super.dispose();
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) {
      setState(() {
        final values = DropThemePreset.values;
        _studioBackdrop = values[(_studioBackdrop.index + 1) % values.length];
      });
      return;
    }
    setState(() => _isInitializing = true);
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _startController(_cameras[_cameraIndex]);
  }

  Future<void> _toggleFlash() async {
    final ctrl = _controller;
    final nextFlash = !_flashOn;
    setState(() => _flashOn = nextFlash);
    if (ctrl != null && ctrl.value.isInitialized) {
      try {
        await ctrl.setFlashMode(nextFlash ? FlashMode.torch : FlashMode.off);
      } catch (_) {}
    }
  }

  void _cycleTimer() {
    setState(() {
      _selfDestructSeconds = switch (_selfDestructSeconds) {
        null => 5,
        5 => 10,
        _ => null,
      };
    });
  }

  Future<void> _captureSnap() async {
    final ctrl = _controller;
    String? path;
    if (ctrl != null && ctrl.value.isInitialized) {
      try {
        final shot = await ctrl.takePicture();
        path = shot.path;
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _capturedImagePath = path;
      _isCapturedStage = true;
    });
  }

  void _retake() {
    setState(() {
      _capturedImagePath = null;
      _isCapturedStage = false;
    });
  }

  Future<void> _sendSnap() async {
    if (_isSending) return;
    setState(() => _isSending = true);

    try {
      final overlay = _overlayCaptionCtrl.text.trim();
      final timerLabel = _selfDestructSeconds != null
          ? '${_selfDestructSeconds}s View-Once Bomb Snap'
          : 'Live Camera Snap';
      final teaser = _teaserCtrl.text.trim().isNotEmpty
          ? _teaserCtrl.text.trim()
          : '$timerLabel (${_filter.label} filter) — tap to unveil!';
      final revealed = overlay.isNotEmpty
          ? overlay
          : 'Captured live in ${_filter.label} mode!';

      final circles = widget.repository.circles;
      final circleId = circles.isNotEmpty ? circles.first.id : 'c_midnight';

      await widget.repository.createMysteryDrop(
        teaserPrompt: teaser,
        revealedCaption: revealed,
        clueHint: _selfDestructSeconds != null
            ? 'Vanishes ${_selfDestructSeconds}s after unveiling!'
            : 'Live circle capture',
        clueOptions: _unlockRule == UnlockRule.guessClue
            ? const <String>['Night Ride', 'Chai Stop', 'Studio']
            : const <String>[],
        correctOptionIndex: 0,
        veilStyle: VeilStyle.frostedBlur,
        unlockRule: _unlockRule,
        themePreset: _studioBackdrop,
        isAnonymous: _isAnonymous,
        circleId: circleId,
        sceneTag: _selfDestructSeconds != null
            ? '💣 ${_selfDestructSeconds}s Snap • ${_filter.label}'
            : '📷 Live Snap • ${_filter.label}',
        localImagePath: _capturedImagePath,
        filterPreset: _filter,
        stickerBadge: _selectedSticker,
        overlayCaption: overlay.isEmpty ? null : overlay,
        selfDestructSeconds: _selfDestructSeconds,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final timerText =
        _selfDestructSeconds == null ? '24h' : '${_selfDestructSeconds}s 💣';

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: _isCapturedStage
                        ? _retake
                        : () => Navigator.of(context).pop(false),
                    icon: Icon(
                      _isCapturedStage
                          ? Icons.arrow_back_rounded
                          : Icons.close_rounded,
                      color: Colors.white,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgSurface.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.veilPurple.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          _controller != null
                              ? 'LIVE SNAP • ${_filter.label}'
                              : 'STUDIO LENS • ${_filter.label}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _toggleFlash,
                    icon: Icon(
                      _flashOn
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      color: _flashOn ? AppColors.streakAmber : Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: _flipCamera,
                    icon: const Icon(
                      Icons.cameraswitch_rounded,
                      color: Colors.white,
                    ),
                    tooltip: 'Flip Camera / Backdrop',
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      _buildViewfinder(),
                      if (_selectedSticker != null)
                        Positioned(
                          top: 18,
                          right: 18,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black.withValues(alpha: 0.45),
                            ),
                            child: Text(
                              _selectedSticker!,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                      if (_overlayCaptionCtrl.text.trim().isNotEmpty)
                        Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              _overlayCaptionCtrl.text.trim(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      if (_isCapturedStage)
                        Positioned(
                          left: 14,
                          right: 14,
                          bottom: 14,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.bgSurface.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.bgCardStroke),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                TextField(
                                  key: const Key('snap_overlay_input'),
                                  controller: _overlayCaptionCtrl,
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    hintText: 'Add snap sticker caption...',
                                    isDense: true,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  key: const Key('snap_teaser_input'),
                                  controller: _teaserCtrl,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Optional mystery teaser before unlock...',
                                    isDense: true,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: <Widget>[
                                    ChoiceChip(
                                      selected: _unlockRule ==
                                          UnlockRule.instantCircle,
                                      showCheckmark: false,
                                      label: const Text('Tap Unveil'),
                                      onSelected: (_) => setState(
                                        () => _unlockRule =
                                            UnlockRule.instantCircle,
                                      ),
                                    ),
                                    ChoiceChip(
                                      selected: _unlockRule ==
                                          UnlockRule.mutualReactions,
                                      showCheckmark: false,
                                      label: const Text('2 Reactions'),
                                      onSelected: (_) => setState(
                                        () => _unlockRule =
                                            UnlockRule.mutualReactions,
                                      ),
                                    ),
                                    FilterChip(
                                      selected: _isAnonymous,
                                      label: const Text('Anonymous'),
                                      onSelected: (bool v) =>
                                          setState(() => _isAnonymous = v),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: SnapFilterPreset.values.map((preset) {
                  final selected = _filter == preset;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.veilPurple,
                      backgroundColor: AppColors.bgSurface,
                      label: Text(
                        preset.label,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      onSelected: (_) => setState(() => _filter = preset),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: _isCapturedStage
                  ? Row(
                      children: <Widget>[
                        OutlinedButton.icon(
                          onPressed: _cycleTimer,
                          icon: const Icon(Icons.timer_rounded, size: 18),
                          label: Text(timerText),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: FilledButton.icon(
                              key: const Key('send_snap_btn'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.neonCoral,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _isSending ? null : _sendSnap,
                              icon: const Icon(Icons.send_rounded, size: 18),
                              label: Text(
                                _isSending ? 'Sending...' : 'Send Snap 🔥',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: PopupMenuButton<String?>(
                            tooltip: 'Pick Sticker',
                            color: AppColors.bgSurface,
                            onSelected: (String? sticker) {
                              setState(() => _selectedSticker = sticker);
                            },
                            itemBuilder: (BuildContext _) {
                              return <PopupMenuEntry<String?>>[
                                const PopupMenuItem<String?>(
                                  value: null,
                                  child: Text('No Sticker'),
                                ),
                                ..._stickers.map(
                                  (s) => PopupMenuItem<String?>(
                                    value: s,
                                    child: Text(
                                      '$s Sticker',
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  ),
                                ),
                              ];
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.bgSurface,
                                borderRadius: BorderRadius.circular(999),
                                border:
                                    Border.all(color: AppColors.bgCardStroke),
                              ),
                              child: Text(
                                _selectedSticker == null
                                    ? '😀 Sticker'
                                    : '$_selectedSticker Sticker',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          key: const Key('snap_shutter_btn'),
                          onTap: _captureSnap,
                          child: Container(
                            width: 74,
                            height: 74,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 4,
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: AppColors.neonCoral.withValues(
                                    alpha: 0.45,
                                  ),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.brandGradient,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: GestureDetector(
                            key: const Key('snap_timer_btn'),
                            onTap: _cycleTimer,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: _selfDestructSeconds != null
                                    ? AppColors.neonCoral
                                        .withValues(alpha: 0.25)
                                    : AppColors.bgSurface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: _selfDestructSeconds != null
                                      ? AppColors.neonCoral
                                      : AppColors.bgCardStroke,
                                ),
                              ),
                              child: Text(
                                '⏱️ $timerText',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewfinder() {
    Widget content;

    if (_capturedImagePath != null && File(_capturedImagePath!).existsSync()) {
      content = Image.file(File(_capturedImagePath!), fit: BoxFit.cover);
    } else if (_isInitializing) {
      content = const Center(
        child: CircularProgressIndicator(color: AppColors.veilPurple),
      );
    } else if (_controller != null && _controller!.value.isInitialized) {
      content = CameraPreview(_controller!);
    } else {
      content = DropVisualCanvas(
        preset: _studioBackdrop,
        sceneTag: _selfDestructSeconds != null
            ? '💣 ${_selfDestructSeconds}s Self-Destruct Preview'
            : '📷 Live Studio Viewfinder',
        isVeiled: false,
        veilStyle: VeilStyle.frostedBlur,
        height: double.infinity,
        borderRadius: 0,
      );
    }

    final filter = _filter.colorFilter;
    if (filter != null) {
      return ColorFiltered(colorFilter: filter, child: content);
    }
    return content;
  }
}
