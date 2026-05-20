import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/blueprint_background.dart';
import '../../core/widgets/game_top_bar.dart';
import '../../core/widgets/glass_panel.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlueprintBackground(
        child: Column(
          children: [
            GameTopBar(
              title: 'About RN_ARCHITECT',
              subtitle: 'Interactive architecture puzzle',
              onBack: () => context.goNamed('home'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: const [
                  _AboutHeader(),
                  SizedBox(height: 14),
                  _AboutSection(
                    icon: Icons.business_rounded,
                    title: 'Company Theme',
                    body:
                        'RN_ARCHITECT adalah perusahaan yang bergerak di bidang arsitektur dan desain bangunan. Visual game mengangkat nuansa blueprint, konstruksi premium, dan eksplorasi desain.',
                  ),
                  _AboutSection(
                    icon: Icons.flag_rounded,
                    title: 'Game Objective',
                    body:
                        'Pemain menyusun potongan gambar dari papan kosong menjadi karya arsitektur utuh sambil mengejar score, waktu terbaik, stars, dan badge.',
                  ),
                  _AboutSection(
                    icon: Icons.school_rounded,
                    title: 'Developer / Intern Project',
                    body:
                        'Game ini dibuat sebagai media interaktif untuk kebutuhan PKL sekaligus konversi mata kuliah Desain Game 2.',
                  ),
                  _AboutSection(
                    icon: Icons.contact_mail_rounded,
                    title: 'Contact Placeholder',
                    body:
                        'Email: contact@rn-architect.example\nInstagram: @rn_architect\nAlamat: Tambahkan alamat perusahaan asli di bagian ini.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutHeader extends StatelessWidget {
  const _AboutHeader();

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderColor: AppTheme.gold.withValues(alpha: 0.4),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [AppTheme.gold, AppTheme.cyan]),
            ),
            child: const Icon(
              Icons.architecture_rounded,
              size: 42,
              color: AppTheme.deepNavy,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            AppConstants.companyName,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Architecture, blueprint, and puzzle quest experience.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassPanel(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.gold, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(body, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
