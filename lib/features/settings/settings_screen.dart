import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_button.dart';
import '../../core/widgets/game_top_bar.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/responsive_content.dart';
import 'settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: Column(
          children: [
            GameTopBar(
              title: 'Settings',
              subtitle: 'Game preferences',
              onBack: () => context.goNamed('home'),
            ),
            Expanded(
              child: ResponsiveContent(
                maxWidth: 840,
                child: Consumer<SettingsController>(
                  builder: (context, controller, _) {
                    return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      GlassPanel(
                        child: Column(
                          children: [
                            _SettingsSwitch(
                              icon: Icons.volume_up_rounded,
                              title: 'Sound',
                              subtitle:
                                  'Click, drag, drop, and victory effects',
                              value: controller.soundEnabled,
                              onChanged: controller.setSoundEnabled,
                            ),
                            _SettingsSwitch(
                              icon: Icons.music_note_rounded,
                              title: 'Music',
                              subtitle: 'Background music for lobby and game',
                              value: controller.musicEnabled,
                              onChanged: controller.setMusicEnabled,
                            ),
                            _SettingsSwitch(
                              icon: Icons.vibration_rounded,
                              title: 'Vibration',
                              subtitle:
                                  'Haptic feedback for correct and wrong drops',
                              value: controller.vibrationEnabled,
                              onChanged: controller.setVibrationEnabled,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      GlassPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Progress',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 10),
                            GameButton(
                              label: 'Reset All Game Data',
                              icon: Icons.delete_forever_rounded,
                              danger: true,
                              onPressed: () => _confirmReset(context, controller),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const GlassPanel(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.info_rounded,
                            color: AppTheme.gold,
                          ),
                          title: Text('About App'),
                          subtitle: Text(
                            'Version 1.0.0+1 • RN Architect Puzzle Quest',
                          ),
                        ),
                      ),
                    ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    SettingsController controller,
  ) async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => const _ResetProgressDialog(),
    );
    if (reset == true) {
      try {
        await controller.resetAllGameData();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('All game data has been reset.')),
          );
          context.goNamed('home');
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Local data was reset, but online data could not be removed.',
              ),
            ),
          );
        }
      }
    }
  }
}

class _ResetProgressDialog extends StatelessWidget {
  const _ResetProgressDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassPanel(
        borderColor: AppTheme.danger.withValues(alpha: 0.45),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.danger.withValues(alpha: 0.15),
                border: Border.all(color: AppTheme.danger),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.danger.withValues(alpha: 0.22),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: const Icon(
                Icons.delete_forever_rounded,
                color: AppTheme.danger,
                size: 32,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Reset All Game Data?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Scores, leaderboard entries, puzzle collection, badges, rank, streak, and preferences will return to their initial state.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GameButton(
                  label: 'Cancel',
                  compact: true,
                  secondary: true,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                const SizedBox(width: 10),
                GameButton(
                  label: 'Reset',
                  compact: true,
                  danger: true,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  const _SettingsSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: AppTheme.cyan),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppTheme.gold,
    );
  }
}
