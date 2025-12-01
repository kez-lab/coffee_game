import 'package:flutter/material.dart';
import 'package:coffee_game/screens/rotten_bean_game_screen.dart';
import 'package:coffee_game/screens/russian_roulette_game_screen.dart';
import 'package:coffee_game/screens/treasure_hunt_game_screen.dart';
import 'package:coffee_game/screens/dice_game_screen.dart';
import 'package:coffee_game/widgets/game_card.dart';
import 'package:coffee_game/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘의 내기'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "게임을 선택하세요",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkBrown,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  GameCard(
                    title: "썩은 원두 찾기",
                    icon: Icons.coffee,
                    color: AppTheme.beanBrown,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RottenBeanGameScreen(),
                        ),
                      );
                    },
                  ),
                  GameCard(
                    title: "러시안 룰렛",
                    icon: Icons.settings_backup_restore,
                    color: Colors.red.shade700,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RussianRouletteGameScreen(),
                        ),
                      );
                    },
                  ),
                  GameCard(
                    title: "보물섬 찾기",
                    icon: Icons.diamond,
                    color: Colors.cyan,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TreasureHuntGameScreen(),
                        ),
                      );
                    },
                  ),
                  GameCard(
                    title: "다이스 마스터",
                    icon: Icons.casino,
                    color: Colors.green.shade800,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DiceGameScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
