import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_button.dart';
import '../../core/widgets/glass_panel.dart';
import '../../core/widgets/responsive_content.dart';
import '../../services/local_storage_service.dart';
import '../../services/sound_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  var _index = 0;

  final _slides = const [
    _OnboardingSlide(
      icon: Icons.dashboard_customize_rounded,
      title: 'Build the Design',
      description:
          'Susun potongan desain arsitektur dari papan kosong sampai menjadi gambar utuh.',
    ),
    _OnboardingSlide(
      icon: Icons.military_tech_rounded,
      title: 'Choose Your Challenge',
      description:
          'Pilih level Easy, Medium, Hard, atau Expert dengan ukuran grid dan hint berbeda.',
    ),
    _OnboardingSlide(
      icon: Icons.workspace_premium_rounded,
      title: 'Become the Master Architect',
      description:
          'Kejar skor tinggi, waktu terbaik, leaderboard, stars, dan architect badge.',
    ),
  ];

  Future<void> _finish() async {
    final soundService = context.read<SoundService>();
    final localStorageService = context.read<LocalStorageService>();
    await soundService.play(GameSfx.click);
    await localStorageService.setOnboardingComplete(true);
    if (!mounted) return;
    context.goNamed('home');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ResponsiveContent(
              maxWidth: 720,
              child: Column(
                children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _finish,
                    child: const Text('Skip'),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (value) => setState(() => _index = value),
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return Center(
                        child:
                            GlassPanel(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 92,
                                        height: 92,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppTheme.gold,
                                              AppTheme.cyan,
                                            ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.cyan.withValues(
                                                alpha: 0.32,
                                              ),
                                              blurRadius: 30,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          slide.icon,
                                          color: AppTheme.deepNavy,
                                          size: 48,
                                        ),
                                      ),
                                      const SizedBox(height: 26),
                                      Text(
                                        slide.title,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineMedium,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        slide.description,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyLarge,
                                      ),
                                    ],
                                  ),
                                )
                                .animate()
                                .fadeIn(duration: 420.ms)
                                .slideY(begin: 0.12),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (index) {
                    final active = index == _index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: active ? 26 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: active ? AppTheme.gold : Colors.white30,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 18),
                GameButton(
                  label: _index == _slides.length - 1 ? 'Get Started' : 'Next',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () {
                    if (_index == _slides.length - 1) {
                      _finish();
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
