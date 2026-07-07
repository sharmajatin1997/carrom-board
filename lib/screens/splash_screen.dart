import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacityName = 0.0;
  double _opacityPockers = 0.0;

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  void _startAnimation() async {
    // Small delay before first fade in
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Fade in Name image
    if (mounted) setState(() => _opacityName = 1.0);
    await Future.delayed(const Duration(milliseconds: 600));
    
    // Fade in Pockers image
    if (mounted) setState(() => _opacityPockers = 1.0);
    await Future.delayed(const Duration(milliseconds: 1500));
    
    // Navigate to home
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: AnimatedOpacity(
            opacity: _opacityName,
            duration: const Duration(milliseconds: 600),
            child: Image.asset(
              'assets/images/img_app_name.png',
              width: size.width,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
