import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class RuleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final Color borderColor;
  final VoidCallback onTap;

  const RuleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: borderColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              offset: const Offset(0, 6),
              blurRadius: 8,
            ),
          ],
        ),
        padding: const EdgeInsets.only(bottom: 5, left: 1, right: 1, top: 1),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                offset: const Offset(0, -2),
                blurRadius: 4,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Glowing Icon
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.3),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 64,
                  color: Colors.white.withOpacity(0.95),
                  shadows: const [
                    Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(2, 2)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  shadows: [Shadow(color: Colors.black45, blurRadius: 2, offset: Offset(1, 1))],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RuleSelectionScreen extends StatelessWidget {
  const RuleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Padding(
                          padding: EdgeInsets.only(left: 6.0),
                          child: Icon(Icons.arrow_back_ios, color: AppColors.goldMedium, size: 20),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFFE57F), Color(0xFFFFB300), Color(0xFFFF8F00)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ).createShader(bounds),
                      child: Text(
                        'SELECT RULES',
                        style: GoogleFonts.cinzel(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.5,
                          shadows: const [
                            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 2)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Image.asset(
                'assets/images/img_app_name.png',
                width: MediaQuery.of(context).size.width * 0.75,
                fit: BoxFit.contain,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: AnimationLimiter(
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.85,
                    children: AnimationConfiguration.toStaggeredList(
                      duration: const Duration(milliseconds: 600),
                      childAnimationBuilder: (widget) => ScaleAnimation(
                        scale: 0.3,
                        curve: Curves.easeOutBack,
                        child: FadeInAnimation(
                          child: widget,
                        ),
                      ),
                      children: [
                        RuleCard(
                          title: 'CLASSIC\nCARROM',
                          subtitle: 'White vs Black\nQueen rules apply',
                          icon: Icons.lens_outlined, // Carrom coin shape
                          gradient: AppColors.bronzeGradient,
                          borderColor: const Color(0xFF431407),
                          onTap: () {
                            Navigator.pushNamed(context, '/mode', arguments: 'classic');
                          },
                        ),
                        RuleCard(
                          title: 'FREESTYLE\nCARROM',
                          subtitle: 'Score points\nAny coin goes',
                          icon: Icons.api_rounded, // Futuristic nodes shape
                          gradient: AppColors.blueGradient,
                          borderColor: const Color(0xFF0F172A),
                          onTap: () {
                            Navigator.pushNamed(context, '/mode', arguments: 'freestyle');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
