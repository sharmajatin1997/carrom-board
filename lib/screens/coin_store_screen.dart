import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class CoinStoreScreen extends StatelessWidget {
  const CoinStoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(child: _buildList(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    final packs = [
      {
        "imagePath": "assets/images/packs/img_starter.png",
        "price": "\$0.99",
        "oldPrice": "",
      },
      {
        "imagePath": "assets/images/packs/img_popular.png",
        "price": "\$2.99",
        "oldPrice": "\$3.99",
      },
      {
        "imagePath": "assets/images/packs/img_pro.png",
        "price": "\$7.99",
        "oldPrice": "\$11.99",
      },
      {
        "imagePath": "assets/images/packs/img_mega.png",
        "price": "\$19.99",
        "oldPrice": "\$35.99",
      },
    ];

    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        itemCount: packs.length,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 600),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Align(
                    heightFactor: 0.45,
                    child: GestureDetector(
                      onTap: () {
                        // Implement buy logic here
                      },
                      child: Stack(
                        children: [
                          Image.asset(
                            packs[index]["imagePath"]!,
                            fit: BoxFit.fitWidth,
                            width: double.infinity,
                          ),
                          Positioned.fill(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 32.0, bottom: 45.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (packs[index]["oldPrice"] != "")
                                      Text(
                                        packs[index]["oldPrice"]!,
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.6),
                                          fontSize: 12,
                                          decoration: TextDecoration.lineThrough,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    Text(
                                      packs[index]["price"]!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        shadows: [Shadow(color: Colors.black87, blurRadius: 4, offset: Offset(1, 1))],
                                        letterSpacing: 0.5,
                                      ),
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
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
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
          const SizedBox(width: 16),
          Text(
            'BUY COINS',
            style: GoogleFonts.cinzel(
              color: AppColors.goldLight,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
              shadows: [
                const Shadow(color: AppColors.goldDark, blurRadius: 10),
              ]
            ),
          ),
        ],
      ),
    );
  }
}
