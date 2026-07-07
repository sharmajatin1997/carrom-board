import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GradientButton extends StatelessWidget {
  final String text;
  final String? subtext;
  final IconData? icon;
  final LinearGradient gradient;
  final Color borderColor;
  final VoidCallback onTap;
  final Color textColor;
  final double width;

  const GradientButton({
    super.key,
    required this.text,
    this.subtext,
    this.icon,
    required this.gradient,
    this.borderColor = Colors.black,
    required this.onTap,
    this.textColor = Colors.white,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: subtext != null ? 70 : 56,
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
        // This padding creates the 3D bottom border thickness
        padding: const EdgeInsets.only(bottom: 4, left: 1, right: 1, top: 1),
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
              ), // Inner bottom shadow
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (icon != null)
                Positioned(
                  left: 20,
                  child: Icon(icon, color: textColor, size: 28),
                ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  if (subtext != null)
                    Text(
                      subtext!,
                      style: TextStyle(
                        color: textColor.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
