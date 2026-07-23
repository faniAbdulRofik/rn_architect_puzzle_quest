import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_button.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/responsive_content.dart';
import '../../services/auth_service.dart';
import '../../services/local_storage_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  var _loading = false;
  String? _error;

  Future<void> _signIn() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthService>();
      final needsName = await auth.signInWithGoogle();
      if (!mounted) return;
      if (needsName) {
        final saved = await _requestPlayerName(auth);
        if (!saved) {
          await auth.signOut();
          return;
        }
      }
      if (!mounted) return;
      final storage = context.read<LocalStorageService>();
      context.goNamed(storage.onboardingComplete ? 'home' : 'onboarding');
    } catch (error) {
      if (mounted) {
        setState(() => _error = _messageFor(error));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _requestPlayerName(AuthService auth) async {
    final name = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PlayerNameDialog(
        initialName: auth.displayName == AppConstants.defaultDisplayName
            ? ''
            : auth.displayName,
      ),
    );
    if (name == null) return false;
    await auth.updatePlayerName(name);
    return true;
  }

  String _messageFor(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('popup-closed') || message.contains('canceled')) {
      return 'Login dibatalkan. Silakan pilih akun Google untuk melanjutkan.';
    }
    if (message.contains('firebase is not available')) {
      return 'Firebase belum tersedia. Periksa konfigurasi dan koneksi.';
    }
    return 'Google Sign-In gagal. Pastikan provider Google sudah diaktifkan.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: SafeArea(
          child: ResponsiveContent(
            maxWidth: 520,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: GlassPanel(
                  padding: const EdgeInsets.all(28),
                  borderColor: AppTheme.gold.withValues(alpha: 0.42),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.architecture_rounded,
                        size: 68,
                        color: AppTheme.gold,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        AppConstants.appName,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Masuk untuk menyimpan skor, koleksi, dan progres puzzle di semua perangkat.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 26),
                      SizedBox(
                        width: double.infinity,
                        child: GameButton(
                          label: _loading
                              ? 'Signing in...'
                              : 'Continue with Google',
                          icon: Icons.login_rounded,
                          onPressed: _loading ? null : _signIn,
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.danger),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerNameDialog extends StatefulWidget {
  const _PlayerNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_PlayerNameDialog> createState() => _PlayerNameDialogState();
}

class _PlayerNameDialogState extends State<_PlayerNameDialog> {
  late final TextEditingController _controller;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.length < 2) {
      setState(() => _validationError = 'Nama minimal 2 karakter.');
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: GlassPanel(
          borderColor: AppTheme.gold.withValues(alpha: 0.45),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose Your Player Name',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Nama ini akan ditampilkan pada leaderboard.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                maxLength: 24,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Player name',
                  hintText: 'Contoh: Fani Architect',
                  errorText: _validationError,
                  prefixIcon: const Icon(Icons.badge_rounded),
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: GameButton(
                  label: 'Save and Continue',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
