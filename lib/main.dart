import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'managers/striker_manager.dart';
import 'managers/board_manager.dart';
import 'screens/home_screen.dart';
import 'screens/mode_selection_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/store_screen.dart';
import 'screens/coin_store_screen.dart';
import 'screens/game_screen.dart';
import 'screens/rule_selection_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await StrikerManager().init();
  await BoardManager().init();

  runApp(const CarromApp());
}

class CarromApp extends StatelessWidget {
  const CarromApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carrom Board',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFECA641),
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.cinzelTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/rule': (context) => const RuleSelectionScreen(),
        '/mode': (context) => const ModeSelectionScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/store': (context) => const StoreScreen(),
        '/coins': (context) => const CoinStoreScreen(),
        '/game': (context) => const GameScreen(),
      },
    );
  }
}
