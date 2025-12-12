import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import 'package:coffee_game/theme/app_theme.dart';

class TurtleRaceGameScreen extends StatefulWidget {
  const TurtleRaceGameScreen({super.key});

  @override
  State<TurtleRaceGameScreen> createState() => _TurtleRaceGameScreenState();
}

class _TurtleRaceGameScreenState extends State<TurtleRaceGameScreen> {
  // Game State
  bool _isSetupPhase = true;
  bool _isRacing = false;
  bool _isFinished = false;
  int _turtleCount = 4; // Default 4 turtles
  
  // Race State
  late List<double> _turtlePositions; // 0.0 to 1.0 (progress)
  late List<Color> _turtleColors;
  String _leaderName = "";
  Timer? _raceTimer;
  Timer? _hapticTimer;

  // Constants
  final List<Color> _availableColors = [
    Colors.red,
    Colors.blue,
    Colors.yellow,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.pink,
    Colors.teal,
    Colors.indigo,
    Colors.brown,
  ];

  @override
  void dispose() {
    _raceTimer?.cancel();
    _hapticTimer?.cancel();
    super.dispose();
  }

  void _startRace() {
    setState(() {
      _isSetupPhase = false;
      _isRacing = false; // Wait for countdown
      _isFinished = false;
      _turtlePositions = List.filled(_turtleCount, 0.0);
      _turtleColors = List.generate(_turtleCount, (index) => _availableColors[index % _availableColors.length]);
      _leaderName = "준비...";
    });

    _startCountdown();
  }

  void _startCountdown() async {
    for (int i = 3; i > 0; i--) {
      if (!mounted) return;
      setState(() => _leaderName = "$i...");
      await Future.delayed(const Duration(seconds: 1));
    }

    if (!mounted) return;
    setState(() {
      _leaderName = "GO!";
      _isRacing = true;
    });

    _startRaceTimer();
    _startHapticTimer();
  }

  void _startRaceTimer() {
    _raceTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) return;

      setState(() {
        // Move each turtle
        for (int i = 0; i < _turtleCount; i++) {
          if (_isFinished) break;

          // Random movement logic
          double move = Random().nextDouble() * 0.005; // Base speed (approx 0.5% per tick)
          
          // Event: Boost (1% chance)
          if (Random().nextDouble() < 0.01) {
            move += 0.02; // +2% boost
          }
          // Event: Nap (1% chance)
          else if (Random().nextDouble() < 0.01) {
            move = 0; // Stop
          }

          _turtlePositions[i] += move;

          // Check Win
          if (_turtlePositions[i] >= 0.9) { // Finish line at 90%
            _finishRace(i);
            return;
          }
        }

        // Update Leader
        int leaderIndex = 0;
        double maxPos = -1;
        for (int i = 0; i < _turtleCount; i++) {
          if (_turtlePositions[i] > maxPos) {
            maxPos = _turtlePositions[i];
            leaderIndex = i;
          }
        }
        _leaderName = "현재 1등: Player ${leaderIndex + 1}";
      });
    });
  }

  void _startHapticTimer() {
    // Irregular haptic feedback during race
    _hapticTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) async {
      if (!_isRacing || _isFinished) {
        timer.cancel();
        return;
      }
      if (Random().nextBool() && await Vibration.hasVibrator() == true) {
        Vibration.vibrate(duration: 10);
      }
    });
  }

  void _finishRace(int winnerIndex) async {
    _raceTimer?.cancel();
    _hapticTimer?.cancel();

    setState(() {
      _isFinished = true;
      _isRacing = false;
      _leaderName = "승리: Player ${winnerIndex + 1}!";
    });

    // Victory Haptics
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 1000);
    }

    // Victory Dialog
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("🏁 경기 종료! 🏁", textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "🎉",
              style: TextStyle(fontSize: 60),
            ),
            const SizedBox(height: 16),
            Text(
              "Player ${winnerIndex + 1}",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _turtleColors[winnerIndex],
              ),
            ),
            const Text("우승을 축하합니다!", style: TextStyle(fontSize: 18)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _isSetupPhase = true;
              });
            },
            child: const Text("다시 하기"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isSetupPhase ? '거북이 경주 설정' : _leaderName),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: _isSetupPhase ? _buildSetupScreen() : _buildRaceScreen(),
    );
  }

  Widget _buildSetupScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("🐢", style: TextStyle(fontSize: 80)),
            const SizedBox(height: 24),
            const Text(
              "참가할 거북이 수",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            Text(
              "$_turtleCount마리",
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            Slider(
              value: _turtleCount.toDouble(),
              min: 2,
              max: 10,
              divisions: 8,
              activeColor: Colors.green[800],
              onChanged: (value) {
                setState(() {
                  _turtleCount = value.toInt();
                });
              },
            ),
            const SizedBox(height: 60),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _startRace,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[800],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  "경기장 입장",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRaceScreen() {
    return Column(
      children: [
        // Finish Line Area
        Container(
          height: 40,
          color: Colors.black12,
          child: Row(
            children: List.generate(
              20,
              (index) => Expanded(
                child: Icon(
                  Icons.flag,
                  size: 20,
                  color: index % 2 == 0 ? Colors.black : Colors.white,
                ),
              ),
            ),
          ),
        ),
        
        // Race Track
        Expanded(
          child: Row(
            children: List.generate(_turtleCount, (index) {
              return Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: index % 2 == 0 ? Colors.brown[200] : Colors.green[200],
                    border: Border(
                      right: BorderSide(color: Colors.black12, width: 1),
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Lane Number
                      Positioned(
                        bottom: 10,
                        left: 0,
                        right: 0,
                        child: Text(
                          "${index + 1}",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      
                      // Turtle
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Calculate position based on progress (0.0 - 1.0)
                          // 0.0 = bottom, 1.0 = top (minus turtle size)
                          double trackHeight = constraints.maxHeight - 40; // Leave space for turtle
                          double currentPos = _turtlePositions[index] * trackHeight;
                          
                          return Positioned(
                            bottom: currentPos,
                            left: 0,
                            right: 0,
                            child: Column(
                              children: [
                                Text(
                                  "🐢",
                                  style: TextStyle(fontSize: 30),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _turtleColors[index],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    "P${index + 1}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
