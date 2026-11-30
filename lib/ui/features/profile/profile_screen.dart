import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/time_formatter.dart';
import '../../core/widgets/veil_widgets.dart';
import 'profile_view_model.dart';

/// User Profile screen displaying Aura stats, Streak Flame, Unveiled Vault,
/// and Supabase Cloud connection settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.viewModel,
  });

  final ProfileViewModel viewModel;

  static const List<String> _moodPresets = <String>[
    'Midnight Detective',
    'Chai & Vibes',
    'Creator Mode',
    'Mystery Ghost',
  ];

  Future<void> _openSupabaseModal(BuildContext context) async {
    final urlCtrl = TextEditingController(text: viewModel.supabaseUrl);
    final keyCtrl = TextEditingController(text: viewModel.supabaseAnonKey);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Supabase Cloud Sync',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Run supabase_schema.sql in your Supabase SQL Editor, then paste your Project URL and Anon Key below.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: urlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Supabase Project URL',
                  hintText: 'https://your-project.supabase.co',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: keyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Supabase Anon Key',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final result = await viewModel.configureSupabase(
                      url: urlCtrl.text,
                      anonKey: keyCtrl.text,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result.message ?? 'Settings updated'),
                      ),
                    );
                  },
                  child: const Text('Save Cloud Credentials'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (BuildContext context, _) {
        final user = viewModel.user;
        final vaultDrops = viewModel.unlockedVault;
        final myDrops = viewModel.myDrops;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'My Identity',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => viewModel.signOut(),
                      tooltip: 'Switch Account / Sign Out',
                      icon: const Icon(Icons.logout_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.bgCardStroke),
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          CircleAvatarRing(
                            emoji: user.avatarEmoji,
                            accentColor: user.accentColor,
                            size: 68,
                            hasActiveVeil: true,
                            streakDays: user.streakCount,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  user.displayName,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '@${user.username} • ${user.moodBadge}',
                                  style: const TextStyle(
                                    color: AppColors.cyanGlow,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  user.bio,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: <Widget>[
                          _StatTile(
                            label: 'Streak',
                            value: '🔥 ${user.streakCount}d',
                          ),
                          _StatTile(
                            label: 'Aura',
                            value: '${user.auraPoints}',
                          ),
                          _StatTile(
                            label: 'Unveiled',
                            value: '${user.dropsUnveiled}',
                          ),
                          _StatTile(
                            label: 'Secrets',
                            value: '${user.secretsShared}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Quick Mood Badge',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _moodPresets.map((mood) {
                    return ChoiceChip(
                      selected: user.moodBadge == mood,
                      showCheckmark: false,
                      label: Text(mood),
                      onSelected: (_) => viewModel.updateMood(mood),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: viewModel.isCloudConnected
                          ? AppColors.emeraldUnlock.withValues(alpha: 0.5)
                          : AppColors.veilPurple.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            viewModel.isCloudConnected
                                ? Icons.cloud_done_rounded
                                : Icons.bolt_rounded,
                            color: viewModel.isCloudConnected
                                ? AppColors.emeraldUnlock
                                : AppColors.streakAmber,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              viewModel.isCloudConnected
                                  ? 'Supabase Cloud Connected'
                                  : 'Instant Demo Mode (Local Sync)',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        viewModel.isCloudConnected
                            ? 'Live sync enabled with ${viewModel.supabaseUrl}'
                            : 'All feeds, reels, streaks, and whispers work offline. Connect Supabase anytime using supabase_schema.sql.',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openSupabaseModal(context),
                              icon: const Icon(Icons.settings_rounded, size: 16),
                              label: const Text(
                                'Supabase Setup',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await viewModel.resetDemoData();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Demo feed refreshed!'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 16),
                              label: const Text(
                                'Reset Demo',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                      Expanded(
                        child: ChoiceChip(
                          selected: viewModel.selectedTab == 0,
                          showCheckmark: false,
                          label: Center(
                            child: Text(
                              'Vault (${vaultDrops.length})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          onSelected: (_) => viewModel.setSelectedTab(0),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          selected: viewModel.selectedTab == 1,
                          showCheckmark: false,
                          label: Center(
                            child: Text(
                              'My Drops (${myDrops.length})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          onSelected: (_) => viewModel.setSelectedTab(1),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ...((viewModel.selectedTab == 0 ? vaultDrops : myDrops)
                    .map((drop) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.bgCardStroke),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                '${drop.visibleAuthorEmoji} ${drop.visibleAuthorName}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              TimeFormatter.timeAgo(drop.createdAt),
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          drop.isUnlocked
                              ? drop.revealedCaption
                              : drop.teaserPrompt,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                })),
                if ((viewModel.selectedTab == 0 ? vaultDrops : myDrops)
                    .isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'Nothing here yet — unveil or drop a moment!',
                        style: TextStyle(color: AppColors.textMuted),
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
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}
