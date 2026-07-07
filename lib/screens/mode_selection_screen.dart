import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String leftImagePath;
  final String rightImagePath;
  final LinearGradient gradient;
  final Color borderColor;
  final String entryFee;
  final VoidCallback onTap;
  final bool flipRightImage;
  final double height;

  const ModeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.leftImagePath,
    required this.rightImagePath,
    required this.gradient,
    required this.borderColor,
    required this.entryFee,
    required this.onTap,
    this.flipRightImage = false,
    this.height = 220,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                // Top Text
                Positioned(
                  top: 5,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                // Characters
                Positioned(
                  bottom: 35,
                  left: -15,
                  child: Transform.scale(
                    scale: 1.15,
                    alignment: Alignment.bottomLeft,
                    child: Image.asset(
                      leftImagePath,
                      height: 110,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 35,
                  right: -15,
                  child: Transform.scale(
                    scale: 1.15,
                    alignment: Alignment.bottomRight,
                    child: flipRightImage
                        ? Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.rotationY(3.14159),
                            child: Image.asset(
                              rightImagePath,
                              height: 110,
                              fit: BoxFit.contain,
                            ),
                          )
                        : Image.asset(
                            rightImagePath,
                            height: 110,
                            fit: BoxFit.contain,
                          ),
                  ),
                ),

                // VS Glow and Text
                Positioned(
                  bottom: 60,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.goldMedium.withOpacity(0.5),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Text(
                        'VS',
                        style: GoogleFonts.cinzel(
                          color: const Color(0xFFFFE57F), // Light gold
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          shadows: [
                            const Shadow(color: Colors.black87, offset: Offset(2, 2), blurRadius: 4),
                            const Shadow(color: AppColors.goldDark, offset: Offset(-1, -1), blurRadius: 10),
                            const Shadow(color: AppColors.goldDark, offset: Offset(1, 1), blurRadius: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Entry Fee
                Positioned(
                  bottom: 5,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.goldMedium.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.goldMedium.withOpacity(0.8), width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Entry Fee ',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Custom Golden Coin
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFE57F), Color(0xFFFFB300), Color(0xFFFF8F00)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: const Color(0xFFFFF8E1), width: 1),
                            boxShadow: const [
                              BoxShadow(color: Colors.black87, blurRadius: 2, offset: Offset(0, 1)),
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.star, size: 8, color: Color(0xFFFFF8E1)),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          entryFee,
                          style: const TextStyle(
                            color: AppColors.goldLight,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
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
    );
  }
}

class ModeSelectionScreen extends StatelessWidget {
  const ModeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rule = ModalRoute.of(context)?.settings.arguments as String? ?? 'classic';

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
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
                        'SELECT OPPONENT',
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
              const SizedBox(height: 20),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: AnimationLimiter(
                    child: MasonryGridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        Widget card;
                        if (index == 0) {
                          card = ModeCard(
                            height: 220,
                            title: 'VS COMPUTER',
                            subtitle: 'Play with AI',
                            leftImagePath: 'assets/images/avatar_player.png',
                            rightImagePath: 'assets/images/avatar_robot.png',
                            gradient: AppColors.blueGradient,
                            borderColor: const Color(0xFF0F172A),
                            entryFee: '500',
                            onTap: () {
                              Navigator.pushNamed(context, '/game', arguments: {'rule': rule, 'mode': 'computer'});
                            },
                          );
                        } else if (index == 1) {
                          card = ModeCard(
                            height: 250,
                            title: 'VS FRIEND',
                            subtitle: 'On same device',
                            leftImagePath: 'assets/images/avatar_player.png',
                            rightImagePath: 'assets/images/avatar_friend.png',
                            gradient: AppColors.greenGradient,
                            borderColor: const Color(0xFF064E3B),
                            entryFee: '0',
                            onTap: () {
                              _showComingSoon(context, "VS Friend");
                            },
                          );
                        } else if (index == 2) {
                          card = ModeCard(
                            height: 250,
                            title: 'ONLINE MATCH',
                            subtitle: 'With real players',
                            leftImagePath: 'assets/images/avatar_player.png',
                            rightImagePath: 'assets/images/avatar_online.png',
                            gradient: AppColors.purpleGradient,
                            borderColor: const Color(0xFF2E1065),
                            entryFee: '1 000',
                            onTap: () {
                              _showComingSoon(context, "Online Match");
                            },
                          );
                        } else {
                          card = ModeCard(
                            height: 220,
                            title: 'PRACTICE',
                            subtitle: 'Improve skills',
                            leftImagePath: 'assets/images/avatar_player.png',
                            rightImagePath: 'assets/images/avatar_player.png',
                            flipRightImage: true,
                            gradient: AppColors.bronzeGradient,
                            borderColor: const Color(0xFF431407),
                            entryFee: 'Free',
                            onTap: () {
                              _showComingSoon(context, "Practice Mode");
                            },
                          );
                        }

                        return AnimationConfiguration.staggeredGrid(
                          position: index,
                          duration: const Duration(milliseconds: 600),
                          columnCount: 2,
                          child: ScaleAnimation(
                            scale: 0.3,
                            curve: Curves.easeOutBack,
                            child: FadeInAnimation(
                              child: card,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature Coming Soon!'),
        backgroundColor: AppColors.goldDark,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
