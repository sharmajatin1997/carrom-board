import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../managers/board_manager.dart';
import '../managers/striker_manager.dart';
import 'store_screen.dart';
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _vibrationEnabled = true;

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
                  Text(
                    'SETTINGS',
                    style: GoogleFonts.cinzel(
                      color: AppColors.textWhite,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView(
                  children: [
                    _buildSwitchItem('Sound', Icons.volume_up, _soundEnabled, (val) {
                      setState(() => _soundEnabled = val);
                    }),
                    _buildDivider(),
                    _buildSwitchItem('Music', Icons.music_note, _musicEnabled, (val) {
                      setState(() => _musicEnabled = val);
                    }),
                    _buildDivider(),
                    _buildSwitchItem('Vibration', Icons.vibration, _vibrationEnabled, (val) {
                      setState(() => _vibrationEnabled = val);
                    }),
                    _buildDivider(),
                    _buildSelectItem('Board', Icons.dashboard, BoardManager().selectedBoard, BoardManager().boardNames, () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const StoreScreen(initialTabIndex: 1)));
                    }),
                    _buildDivider(),
                    _buildSelectItem('Striker', Icons.lens, StrikerManager().selectedStriker, null, () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const StoreScreen(initialTabIndex: 0)));
                    }),
      
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSwitchItem(String title, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.goldMedium, size: 24),
          const SizedBox(width: 16),
          Text(
            title,
            style: const TextStyle(color: AppColors.textWhite, fontSize: 18),
          ),
          const Spacer(),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: Colors.green,
            inactiveThumbColor: Colors.grey,
            inactiveTrackColor: Colors.grey.withOpacity(0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectItem(String title, IconData icon, ValueNotifier<String> notifier, Map<String, String>? nameMap, [VoidCallback? onTap]) {
    return ValueListenableBuilder<String>(
      valueListenable: notifier,
      builder: (context, selectedPath, child) {
        String displayName = 'Unknown';
        if (nameMap != null && nameMap.containsKey(selectedPath)) {
          displayName = nameMap[selectedPath]!;
        } else {
          final parts = selectedPath.split('/');
          final filename = parts.isNotEmpty ? parts.last : '';
          final nameStr = filename.split('.').first;
          if (nameStr.isNotEmpty) {
            displayName = nameStr;
          }
        }
        
        return InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              children: [
                Icon(icon, color: AppColors.goldMedium, size: 24),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: const TextStyle(color: AppColors.textWhite, fontSize: 18),
                ),
                const Spacer(),
                Text(
                  displayName.toUpperCase(),
                  style: TextStyle(color: AppColors.textWhite.withOpacity(0.7), fontSize: 16),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios, color: AppColors.goldMedium, size: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDivider() {
    return Divider(
      color: AppColors.goldMedium.withOpacity(0.2),
      thickness: 1,
      height: 1,
    );
  }
}
