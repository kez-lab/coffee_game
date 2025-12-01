import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import 'package:coffee_game/widgets/bean_item.dart';
import 'package:coffee_game/theme/app_theme.dart';

class RottenBeanGameScreen extends StatefulWidget {
  const RottenBeanGameScreen({super.key});

  @override
  State<RottenBeanGameScreen> createState() => _RottenBeanGameScreenState();
}

class _RottenBeanGameScreenState extends State<RottenBeanGameScreen> {
  final int _gridSize = 16; // 4x4
  late List<bool> _isRevealed;
  late int _bombIndex;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    setState(() {
      _isRevealed = List.generate(_gridSize, (index) => false);
      _bombIndex = Random().nextInt(_gridSize);
      _isGameOver = false;
    });
  }

  Future<void> _handleTap(int index) async {
    if (_isGameOver || _isRevealed[index]) return;

    setState(() {
      _isRevealed[index] = true;
    });

    if (index == _bombIndex) {
      // 💣 폭탄 발견!
      _isGameOver = true;

      // 강한 진동
      try {
        final hasVibrator = await Vibration.hasVibrator();
        if (hasVibrator == true) {
          Vibration.vibrate(duration: 1000);
        }
      } catch (e) {
        // Vibration not supported
      }

      if (!mounted) return;
      _showGameOverDialog();
    } else {
      // 😄 성공!
      // 약한 진동 (햅틱)
      try {
        final hasVibrator = await Vibration.hasVibrator();
        if (hasVibrator == true) {
          Vibration.vibrate(duration: 50);
        }
      } catch (e) {
        // Vibration not supported
      }
    }
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("💥 펑! 당첨!"),
        content: const Text("오늘 커피는 당신이 쏘세요! ☕️"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text("확인"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('썩은 원두 찾기'),
      ),
      body: Column(
        children: [
          // 상단 안내
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              _isGameOver ? "💥 당첨되었습니다! 💥" : "썩은 원두를 피하세요!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _isGameOver ? Colors.red : AppTheme.darkBrown,
              ),
            ),
          ),

          // 게임 그리드
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _gridSize,
                itemBuilder: (context, index) {
                  return BeanItem(
                    isRevealed: _isRevealed[index],
                    isBomb: index == _bombIndex,
                    onTap: () => _handleTap(index),
                  );
                },
              ),
            ),
          ),

          // 하단 버튼
          Padding(
            padding: const EdgeInsets.only(bottom: 40.0, top: 20.0),
            child: SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _startNewGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.coffeeBrown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text(
                  "다시 섞기",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
