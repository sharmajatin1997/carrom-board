import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../widgets/gradient_button.dart';
import '../widgets/bottom_nav_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _floatController;
  late Animation<Offset> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _floatAnimation = Tween<Offset>(begin: Offset.zero, end: const Offset(0, 0.04)).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _entranceController.forward().then((_) {
      _floatController.repeat(reverse: true);
    });
  }

  Animation<double> _fade(double start, double end) {
    return Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceController, curve: Interval(start, end, curve: Curves.easeOut)),
    );
  }

  Animation<Offset> _slide(double start, double end) {
    return Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _entranceController, curve: Interval(start, end, curve: Curves.easeOutBack)),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.42,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 0,
                      child: FadeTransition(
                        opacity: _fade(0.0, 0.4),
                        child: SlideTransition(
                          position: _slide(0.0, 0.4),
                          child: Image.asset(
                            'assets/images/img_app_name.png',
                            width: MediaQuery.of(context).size.width * 0.75,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).size.height * 0.15,
                      child: FadeTransition(
                        opacity: _fade(0.2, 0.6),
                        child: SlideTransition(
                          position: _slide(0.2, 0.6),
                          child: SlideTransition(
                            position: _floatAnimation,
                            child: Image.asset(
                              'assets/images/img_pockers.png',
                              width: MediaQuery.of(context).size.width * 0.8,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Spacer(flex: 2),
              // Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    FadeTransition(
                      opacity: _fade(0.4, 0.8),
                      child: SlideTransition(
                        position: _slide(0.4, 0.8),
                        child: GradientButton(
                          text: 'PLAY',
                          icon: Icons.play_arrow,
                          gradient: AppColors.goldGradient,
                          borderColor: const Color(0xFF5A2A0C),
                          textColor: Colors.black87,
                          onTap: () {
                            Navigator.pushNamed(context, '/rule');
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeTransition(
                      opacity: _fade(0.5, 0.9),
                      child: SlideTransition(
                        position: _slide(0.5, 0.9),
                        child: GradientButton(
                          text: 'PLAY ONLINE',
                          icon: Icons.language,
                          gradient: AppColors.blueGradient,
                          borderColor: const Color(0xFF0F172A),
                          onTap: () {
                            _showComingSoon(context, "Online Match");
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeTransition(
                      opacity: _fade(0.6, 1.0),
                      child: SlideTransition(
                        position: _slide(0.6, 1.0),
                        child: GradientButton(
                          text: 'PLAY WITH FRIENDS',
                          icon: Icons.people,
                          gradient: AppColors.greenGradient,
                          borderColor: const Color(0xFF064E3B),
                          onTap: () {
                            Navigator.pushNamed(context, '/rule');
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 3),
              // Bottom Nav
              FadeTransition(
                opacity: _fade(0.7, 1.0),
                child: SlideTransition(
                  position: _slide(0.7, 1.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        BottomNavButton(
                          icon: Icons.settings,
                          text: 'SETTINGS',
                          onTap: () {
                            Navigator.pushNamed(context, '/settings');
                          },
                        ),
                        BottomNavButton(
                          icon: Icons.storefront,
                          text: 'STORE',
                          onTap: () {
                            Navigator.pushNamed(context, '/store');
                          },
                        ),
                        BottomNavButton(
                          icon: Icons.leaderboard,
                          text: 'LEADERBOARD',
                          onTap: () {
                            _showComingSoon(context, "Leaderboard");
                          },
                        ),
                      ],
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
