import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BottomNavButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const BottomNavButton({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 70,
        decoration: BoxDecoration(
          gradient: AppColors.navButtonGradient,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.goldDark.withOpacity(0.5), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              offset: const Offset(0, 4),
              blurRadius: 4,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.goldLight, size: 28),
            const SizedBox(height: 6),
            Text(
              text,
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
