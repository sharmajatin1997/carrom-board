import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../managers/striker_manager.dart';
import '../managers/board_manager.dart';

class StoreScreen extends StatefulWidget {
  final int initialTabIndex;
  const StoreScreen({super.key, this.initialTabIndex = 0});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late PageController _boardPageController;
  late PageController _strikerPageController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTabIndex);
    
    // Find initial indices to center the currently equipped items
    int boardIndex = BoardManager().availableBoards.indexOf(BoardManager().selectedBoard.value);
    int strikerIndex = StrikerManager().availableStrikers.indexOf(StrikerManager().selectedStriker.value);
    
    _boardPageController = PageController(viewportFraction: 0.75, initialPage: boardIndex >= 0 ? boardIndex : 0);
    _strikerPageController = PageController(viewportFraction: 0.65, initialPage: strikerIndex >= 0 ? strikerIndex : 0);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _boardPageController.dispose();
    _strikerPageController.dispose();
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
                  const SizedBox(width: 16),
                  Text(
                    'STORE',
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
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black.withOpacity(0.8), Colors.black.withOpacity(0.4)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.goldMedium, width: 1.5),
                      boxShadow: [
                        BoxShadow(color: AppColors.goldDark.withOpacity(0.2), blurRadius: 8, spreadRadius: 1)
                      ]
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.monetization_on, color: AppColors.goldLight, size: 18),
                        const SizedBox(width: 6),
                        Text('1 000', style: GoogleFonts.cinzel(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/coins');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppColors.goldMedium, AppColors.goldDark]),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: AppColors.goldMedium.withOpacity(0.4), blurRadius: 8)],
                        border: Border.all(color: AppColors.goldLight.withOpacity(0.5)),
                      ),
                      child: const Icon(Icons.add, color: Colors.black, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              indicatorColor: AppColors.goldMedium,
              labelColor: AppColors.goldMedium,
              unselectedLabelColor: AppColors.textGrey,
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'STRIKERS'),
                Tab(text: 'BOARDS'),
                Tab(text: 'PUCKS'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildStrikersCarousel(),
                  _buildBoardsCarousel(),
                  const Center(child: Text("Pucks Content", style: TextStyle(color: Colors.white))),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildStrikersCarousel() {
    return ValueListenableBuilder<String>(
      valueListenable: StrikerManager().selectedStriker,
      builder: (context, selectedStriker, child) {
        final strikers = StrikerManager().availableStrikers;
        return PageView.builder(
          controller: _strikerPageController,
          itemCount: strikers.length,
          itemBuilder: (context, index) {
            String strikerPath = strikers[index];
            bool isSelected = selectedStriker == strikerPath;
            
            return AnimatedBuilder(
              animation: _strikerPageController,
              builder: (context, child) {
                double value = 1.0;
                if (_strikerPageController.hasClients && _strikerPageController.position.haveDimensions) {
                  value = _strikerPageController.page! - index;
                  value = (1 - (value.abs() * 0.25)).clamp(0.0, 1.0);
                } else {
                  value = (1 - (((_strikerPageController.initialPage) - index).abs() * 0.25)).clamp(0.0, 1.0);
                }
                
                return Center(
                  child: SizedBox(
                    height: Curves.easeOut.transform(value) * 350,
                    width: Curves.easeOut.transform(value) * 250,
                    child: child,
                  ),
                );
              },
              child: _buildStrikerCard(strikerPath, isSelected),
            );
          },
        );
      },
    );
  }

  Widget _buildStrikerCard(String strikerPath, bool isSelected) {
    return GestureDetector(
      onTap: () {
        StrikerManager().setStriker(strikerPath);
      },
      child: Container(
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 3),
            // Striker Image
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.goldDark, width: 4),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.9), blurRadius: 20, offset: const Offset(0, 10)),
                  if (isSelected) BoxShadow(color: AppColors.goldMedium.withOpacity(0.4), blurRadius: 25, spreadRadius: 5)
                ],
                image: DecorationImage(image: AssetImage(strikerPath), fit: BoxFit.cover),
              ),
            ),
            const Spacer(flex: 2),
            // Equip Button
            Container(
              width: 180,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: isSelected 
                  ? const LinearGradient(colors: [AppColors.goldLight, AppColors.goldDark])
                  : LinearGradient(colors: [Colors.black.withOpacity(0.8), Colors.black.withOpacity(0.9)]),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: isSelected ? Colors.white : AppColors.goldMedium, width: 2),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4)),
                  if (isSelected) BoxShadow(color: AppColors.goldMedium.withOpacity(0.5), blurRadius: 15)
                ]
              ),
              child: Center(
                child: Text(
                  isSelected ? 'EQUIPPED' : 'EQUIP', 
                  style: GoogleFonts.cinzel(
                    color: isSelected ? Colors.black : AppColors.goldMedium, 
                    fontSize: 16, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 2
                  )
                ),
              ),
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
    );
  }

  Widget _buildBoardsCarousel() {
    return ValueListenableBuilder<String>(
      valueListenable: BoardManager().selectedBoard,
      builder: (context, selectedBoard, child) {
        final boards = BoardManager().availableBoards;
        return PageView.builder(
          controller: _boardPageController,
          itemCount: boards.length,
          itemBuilder: (context, index) {
            String boardPath = boards[index];
            String boardName = BoardManager().boardNames[boardPath] ?? 'Board';
            bool isSelected = selectedBoard == boardPath;
            
            return AnimatedBuilder(
              animation: _boardPageController,
              builder: (context, child) {
                double value = 1.0;
                if (_boardPageController.hasClients && _boardPageController.position.haveDimensions) {
                  value = _boardPageController.page! - index;
                  value = (1 - (value.abs() * 0.25)).clamp(0.0, 1.0);
                } else {
                  value = (1 - (((_boardPageController.initialPage) - index).abs() * 0.25)).clamp(0.0, 1.0);
                }
                
                return Center(
                  child: SizedBox(
                    height: Curves.easeOut.transform(value) * 450,
                    width: Curves.easeOut.transform(value) * 320,
                    child: child,
                  ),
                );
              },
              child: _buildBoardCard(boardPath, boardName, isSelected),
            );
          },
        );
      },
    );
  }

  Widget _buildBoardCard(String boardPath, String boardName, bool isSelected) {
    return GestureDetector(
      onTap: () {
        BoardManager().setBoard(boardPath);
      },
      child: Container(
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 2),
            // Board Image
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.goldDark, width: 4),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.9), blurRadius: 20, offset: const Offset(0, 10)),
                  if (isSelected) BoxShadow(color: AppColors.goldMedium.withOpacity(0.4), blurRadius: 30, spreadRadius: 5)
                ],
                image: DecorationImage(image: AssetImage(boardPath), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 24),
            // Board Name
            Text(
              boardName, 
              textAlign: TextAlign.center,
              style: GoogleFonts.cinzel(
                color: isSelected ? AppColors.goldLight : Colors.white, 
                fontWeight: FontWeight.bold,
                fontSize: 22,
                shadows: [Shadow(color: Colors.black.withOpacity(0.8), blurRadius: 4)]
              ),
            ),
            const Spacer(flex: 1),
            // Equip Button
            Container(
              width: 200,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: isSelected 
                  ? const LinearGradient(colors: [AppColors.goldLight, AppColors.goldDark])
                  : LinearGradient(colors: [Colors.black.withOpacity(0.8), Colors.black.withOpacity(0.9)]),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: isSelected ? Colors.white : AppColors.goldMedium, width: 2),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4)),
                  if (isSelected) BoxShadow(color: AppColors.goldMedium.withOpacity(0.5), blurRadius: 15)
                ]
              ),
              child: Center(
                child: Text(
                  isSelected ? 'EQUIPPED' : 'EQUIP', 
                  style: GoogleFonts.cinzel(
                    color: isSelected ? Colors.black : AppColors.goldMedium, 
                    fontSize: 16, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 2
                  )
                ),
              ),
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
    );
  }
}
