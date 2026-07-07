import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../game/carrom_game.dart';
import 'package:flame/game.dart';
import '../managers/board_manager.dart';
import '../managers/striker_manager.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late CarromGame _game;
  double _sliderValue = 0.5;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      String mode = 'friend';
      String rule = 'classic';
      
      if (args is Map<String, dynamic>) {
        mode = args['mode'] as String? ?? 'friend';
        rule = args['rule'] as String? ?? 'classic';
      } else if (args is String) {
        mode = args;
      }
      
      _game = CarromGame(mode: mode, rule: rule);
      _game.isBoardResting.addListener(_onBoardRestStateChanged);
      _game.ruleEngine.gameWinner.addListener(_onGameOver);
      _initialized = true;
    }
  }

  void _onBoardRestStateChanged() {
    if (_game.isBoardResting.value) {
      setState(() {
        _sliderValue = 0.5;
      });
    }
  }

  void _onGameOver() {
    if (_game.ruleEngine.gameWinner.value != null) {
      _showGameOverDialog(_game.ruleEngine.gameWinner.value!);
    }
  }

  void _showGameOverDialog(String winner) {
    String message = winner == 'Player 1' ? 'You Win!' : (_game.mode == 'computer' ? 'AI Wins!' : 'Opponent Wins!');
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panelBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.goldMedium, width: 2),
        ),
        title: Text('GAME OVER', style: GoogleFonts.cinzel(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2), textAlign: TextAlign.center,),
        content: Text(message, textAlign: TextAlign.center, style: GoogleFonts.cinzel(color: AppColors.goldLight, fontSize: 28, fontWeight: FontWeight.bold)),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldMedium,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              onPressed: () {
                Navigator.of(context).pop(); // dialog
                Navigator.of(context).pop(); // game screen
              },
              child: Text('BACK TO MENU', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _game.isBoardResting.removeListener(_onBoardRestStateChanged);
    _game.ruleEngine.gameWinner.removeListener(_onGameOver);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
      
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1, // Board is square
                  child: ValueListenableBuilder<String>(
                    valueListenable: BoardManager().selectedBoard,
                    builder: (context, selectedBoard, child) {
                      bool isClassic = selectedBoard == 'assets/images/board.png';
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: isClassic ? Border.all(color: AppColors.goldDark, width: 6) : null,
                          borderRadius: BorderRadius.circular(isClassic ? 20 : 14),
                          gradient: isClassic ? const RadialGradient(
                            colors: [
                              Color(0xFFF3C08D), // Light wood center
                              Color(0xFFC78B53), // Darker wood edge
                            ],
                            radius: 0.8,
                          ) : null,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.6),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: GameWidget(
                            game: _game,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: _buildPlayerProfile(true)),
          _buildCenterCoins(),
          Expanded(child: _buildPlayerProfile(false)),
        ],
      ),
    );
  }

  Widget _buildCenterCoins() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldDark.withOpacity(0.5), width: 1),
        boxShadow: [
          BoxShadow(color: AppColors.goldDark.withOpacity(0.2), blurRadius: 8)
        ]
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.monetization_on, color: AppColors.goldLight, size: 18),
          const SizedBox(width: 6),
          Text('1 000', style: GoogleFonts.cinzel(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildPlayerProfile(bool isPlayer1) {
    return ValueListenableBuilder<bool>(
      valueListenable: _game.ruleEngine.isPlayer1Turn,
      builder: (context, isP1Turn, child) {
        bool isMyTurn = isPlayer1 ? isP1Turn : !isP1Turn;
        
        String avatarImage = 'assets/images/avatar_player.png';
        if (!isPlayer1) {
          if (_game.mode == 'computer') avatarImage = 'assets/images/avatar_robot.png';
          else if (_game.mode == 'friend') avatarImage = 'assets/images/avatar_friend.png';
          else if (_game.mode == 'online') avatarImage = 'assets/images/avatar_online.png';
          else avatarImage = 'assets/images/avatar_player.png';
        }
        
        List<Widget> children = [
          // Avatar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isMyTurn ? const LinearGradient(colors: [AppColors.goldLight, AppColors.goldDark]) : null,
              border: isMyTurn ? null : Border.all(color: Colors.white24, width: 2),
            ),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
                border: Border.all(color: isMyTurn ? AppColors.goldLight : Colors.grey, width: 2),
                image: DecorationImage(
                  image: AssetImage(avatarImage),
                  fit: BoxFit.cover,
                ),
                boxShadow: isMyTurn ? [
                  BoxShadow(color: AppColors.goldMedium.withOpacity(0.5), blurRadius: 8, spreadRadius: 1)
                ] : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Stats
          Expanded(
            child: Column(
              crossAxisAlignment: isPlayer1 ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isPlayer1 ? 'YOU' : (_game.mode == 'computer' ? 'AI' : 'OPPONENT'), 
                  style: GoogleFonts.cinzel(color: isMyTurn ? AppColors.goldLight : Colors.white70, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 6),
                _buildScoreIndicator(isPlayer1),
              ],
            ),
          ),
        ];

        return Row(
          mainAxisAlignment: isPlayer1 ? MainAxisAlignment.start : MainAxisAlignment.end,
          children: isPlayer1 ? children : children.reversed.toList(),
        );
      },
    );
  }

  Widget _buildScoreIndicator(bool isPlayer1) {
    if (_game.rule == 'classic') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: isPlayer1 ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          Container(
            width: 14, height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle, 
              color: isPlayer1 ? Colors.white : Colors.black, 
              border: Border.all(color: Colors.grey.withOpacity(0.8), width: 1),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 2, offset: const Offset(0,1))]
            ),
          ),
          const SizedBox(width: 6),
          ValueListenableBuilder<int>(
            valueListenable: isPlayer1 ? _game.ruleEngine.p1WhiteCount : _game.ruleEngine.p2BlackCount,
            builder: (context, count, child) {
              return Text('$count/9', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14));
            },
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<bool>(
            valueListenable: isPlayer1 ? _game.ruleEngine.p1HasQueen : _game.ruleEngine.p2HasQueen,
            builder: (context, hasQueen, child) {
              if (!hasQueen) return const SizedBox.shrink();
              return Container(
                width: 16, height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle, 
                  color: Colors.redAccent, 
                  border: Border.all(color: AppColors.goldLight, width: 1.5),
                  boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.5), blurRadius: 4)]
                ),
              );
            },
          ),
        ],
      );
    } else {
      // Freestyle
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: isPlayer1 ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          ValueListenableBuilder<int>(
            valueListenable: isPlayer1 ? _game.ruleEngine.p1Score : _game.ruleEngine.p2Score,
            builder: (context, score, child) {
              return Text('$score', style: const TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold, fontSize: 16));
            },
          ),
          const Text(' pts', style: TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      );
    }
  }

  Widget _buildBottomControls() {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Center(
        child: ValueListenableBuilder<bool>(
          valueListenable: _game.isBoardResting,
          builder: (context, isResting, child) {
            return ValueListenableBuilder<bool>(
              valueListenable: _game.ruleEngine.isPlayer1Turn,
              builder: (context, isP1Turn, child) {
                // Hide slider if it's the computer's turn
                bool shouldShow = isResting && (_game.mode == 'computer' ? isP1Turn : true);
                
                return Visibility(
                  visible: shouldShow,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: ValueListenableBuilder<String>(
                valueListenable: StrikerManager().selectedStriker,
                builder: (context, selectedStriker, child) {
                  return CustomStrikerSlider(
                    value: _sliderValue,
                    strikerImagePath: selectedStriker,
                    onChanged: (val) {
                      setState(() {
                        _sliderValue = val;
                      });
                      _game.setStrikerSliderPosition(val);
                    },
                  );
                },
              ),
            );
              },
            );
          },
        ),
      ),
    );
  }
}

class CustomStrikerSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final String strikerImagePath;

  const CustomStrikerSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.strikerImagePath,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double trackWidth = constraints.maxWidth;
        const double thumbSize = 56.0;
        const double trackHeight = 36.0;
        final double maxThumbPosition = trackWidth - thumbSize;
        final double currentThumbPosition = maxThumbPosition * value;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragUpdate: (details) {
            double newValue = value + (details.primaryDelta! / maxThumbPosition);
            newValue = newValue.clamp(0.0, 1.0);
            onChanged(newValue);
          },
          onTapDown: (details) {
            double newValue = (details.localPosition.dx - (thumbSize / 2)) / maxThumbPosition;
            newValue = newValue.clamp(0.0, 1.0);
            onChanged(newValue);
          },
          child: Container(
            height: 70, // Total height to contain the thumb
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.centerLeft,
              clipBehavior: Clip.none,
              children: [
                // Track
                Container(
                  width: trackWidth,
                  height: trackHeight,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF151515), Color(0xFF331E12)], // Dark to warm brown
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(trackHeight / 2),
                    border: Border.all(color: AppColors.goldMedium, width: 2.5),
                    boxShadow: const [
                      BoxShadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 2)),
                    ]
                  ),
                  child: Stack(
                    children: [
                      // Faint center marking
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: trackHeight - 4,
                          height: trackHeight - 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.04),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.goldDark.withOpacity(0.4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Thumb
                Positioned(
                  left: currentThumbPosition,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black,
                      border: Border.all(color: AppColors.goldLight, width: 3),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.8), blurRadius: 8, offset: const Offset(0, 4)),
                        BoxShadow(color: AppColors.goldMedium.withOpacity(0.4), blurRadius: 10, spreadRadius: 1),
                      ],
                      image: DecorationImage(
                        image: AssetImage(strikerImagePath),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

