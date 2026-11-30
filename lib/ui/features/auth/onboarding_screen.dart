import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/social_repository.dart';
import '../../core/widgets/veil_widgets.dart';

/// Welcome & authentication screen supporting 1-tap Demo Mode and live Supabase Auth.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.repository,
  });

  final SocialRepository repository;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController =
      TextEditingController(text: 'Aryan Mehta');
  final TextEditingController _handleController =
      TextEditingController(text: 'aryan_vibes');
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _selectedEmoji = '🕶️';
  bool _showCloudAuth = false;
  bool _isSignUp = false;
  bool _isLoading = false;
  String? _statusMessage;

  static const List<String> _avatarChoices = <String>[
    '🕶️',
    '🦋',
    '⚡',
    '🔮',
    '🎧',
    '🌸',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _handleController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _enterDemoMode() async {
    setState(() => _isLoading = true);
    await widget.repository.enterDemoMode(
      displayName: _nameController.text,
      username: _handleController.text,
      avatarEmoji: _selectedEmoji,
    );
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitCloudAuth() async {
    if (!widget.repository.isCloudConnected) {
      _openSupabaseConfigSheet();
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.length < 6) {
      setState(() {
        _statusMessage = 'Enter a valid email and password (6+ characters).';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    final result = _isSignUp
        ? await widget.repository.signUpWithSupabase(
            email: email,
            password: password,
            displayName: _nameController.text,
            username: _handleController.text,
          )
        : await widget.repository.signInWithSupabase(
            email: email,
            password: password,
          );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _statusMessage = result.message;
    });
  }

  Future<void> _openSupabaseConfigSheet() async {
    final urlCtrl = TextEditingController(text: widget.repository.supabaseUrl);
    final keyCtrl =
        TextEditingController(text: widget.repository.supabaseAnonKey);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                'Connect Supabase Project',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Paste your Supabase URL and Anon Key (and run supabase_schema.sql in SQL Editor) to switch from Demo Mode to live cloud sync.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: urlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Supabase Project URL',
                  hintText: 'https://xxxx.supabase.co',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: keyCtrl,
                decoration: const InputDecoration(
                  labelText: 'Supabase Anon Key',
                  hintText: 'eyJhbGciOi...',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final res = await widget.repository.configureSupabase(
                      url: urlCtrl.text,
                      anonKey: keyCtrl.text,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (mounted) {
                      setState(() => _statusMessage = res.message);
                    }
                  },
                  child: const Text('Save & Connect Supabase'),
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
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const VeilBrandEmblem(size: 54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          AppConfig.appName,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.6,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          AppConfig.appTagline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color:
                                AppColors.textSecondary.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: <Color>[
                      AppColors.veilPurple.withValues(alpha: 0.22),
                      AppColors.neonCoral.withValues(alpha: 0.14),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: AppColors.veilPurple.withValues(alpha: 0.45),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Not just another feed.',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• Snaps & confessions stay blurred behind a Mystery Veil.\n'
                      '• Friends guess the clue or react together to unlock.\n'
                      '• Swipe vertical Reels with Spoiler mode & Circle Streaks.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Pick your circle persona',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _avatarChoices.map((emoji) {
                  final selected = emoji == _selectedEmoji;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedEmoji = emoji),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected
                            ? AppColors.veilPurple.withValues(alpha: 0.28)
                            : AppColors.bgElevated,
                        border: Border.all(
                          color: selected
                              ? AppColors.neonCoral
                              : AppColors.bgCardStroke,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(emoji, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _handleController,
                decoration: const InputDecoration(
                  labelText: 'Circle Handle',
                  prefixText: '@',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.veilPurple.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    key: const Key('enter_demo_btn'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _isLoading ? null : _enterDemoMode,
                    icon: const Icon(Icons.bolt_rounded),
                    label: Text(
                      _isLoading
                          ? 'Opening Circle...'
                          : 'Enter Instant Demo Mode',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    setState(() => _showCloudAuth = !_showCloudAuth);
                  },
                  icon: Icon(
                    _showCloudAuth
                        ? Icons.expand_less_rounded
                        : Icons.cloud_outlined,
                    size: 18,
                  ),
                  label: Text(
                    _showCloudAuth
                        ? 'Hide Supabase Cloud Login'
                        : 'Or sign in with Supabase Cloud',
                  ),
                ),
              ),
              if (_showCloudAuth) ...<Widget>[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.bgCardStroke),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            _isSignUp ? 'Create Cloud Account' : 'Cloud Sign In',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          TextButton(
                            onPressed: _openSupabaseConfigSheet,
                            child: Text(
                              widget.repository.isCloudConnected
                                  ? 'Supabase Ready ✓'
                                  : 'Configure Keys',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: FilledButton(
                              onPressed: _isLoading ? null : _submitCloudAuth,
                              child: Text(_isSignUp ? 'Sign Up' : 'Sign In'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          TextButton(
                            onPressed: () =>
                                setState(() => _isSignUp = !_isSignUp),
                            child: Text(_isSignUp ? 'Have account?' : 'New?'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              if (_statusMessage != null) ...<Widget>[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.cyanGlow.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
