import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../theme/colors.dart';
import '../widgets/buttonApp.dart';
import '../widgets/aluna.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: const [
          AlunaTitle(),
          _SubtitleSection(),
          _ButtonSection(),
        ],
      ),
    );
  }
}

class _SubtitleSection extends StatelessWidget {
  const _SubtitleSection();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, -0.4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Text(
          'Menjadi Ruang Aman Untuk Mengenal Dirimu Yang Sebenarnya',
          textAlign: TextAlign.center,
          style: GoogleFonts.playfairDisplay(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _ButtonSection extends StatelessWidget {
  const _ButtonSection();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, 0.6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              text: "Sign In",
              color: AppColors.primary,
              textColor: Colors.white,
              onPressed: () => context.go('/get_started/login'),
            ),
            const SizedBox(height: 16),
            AppButton(
              text: "Sign Up",
              color: Colors.white,
              textColor: AppColors.primary,
              onPressed: () => context.go('/get_started/signup'),
            ),
          ],
        ),
      ),
    );
  }
}
