import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import 'package:coffee_game/theme/app_theme.dart';

class BottleSpinGameScreen extends StatefulWidget {
  const BottleSpinGameScreen({super.key});

  @override
  State<BottleSpinGameScreen> createState() => _BottleSpinGameScreenState();
}

class _BottleSpinGameScreenState extends State<BottleSpinGameScreen>
    with TickerProviderStateMixin {
  // Animation
  late AnimationController _spinController;
  double _currentRotation = 0.0;
  bool _isSpinning = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _spinBottle() {
    if (_isSpinning) return;

    setState(() {
      _isSpinning = true;
    });

    // Random duration: 3 to 5 seconds
    final duration = Duration(milliseconds: 3000 + Random().nextInt(2000));
    
    // Random rotation: 5 to 10 full spins + random stop angle
    final double spins = 5.0 + Random().nextDouble() * 5.0;
    final double targetRotation = _currentRotation + (spins * 2 * pi);

    _spinController.duration = duration;
    
    final animation = Tween<double>(
      begin: _currentRotation,
      end: targetRotation,
    ).animate(CurvedAnimation(
      parent: _spinController,
      curve: Curves.decelerate, // Starts fast, slows down
    ));

    animation.addListener(() {
      setState(() {
        _currentRotation = animation.value;
      });
    });

    _spinController.forward(from: 0).then((_) {
      setState(() {
        _isSpinning = false;
        _currentRotation = targetRotation % (2 * pi); // Normalize angle
      });
    });

    // Haptic feedback loop
    _playHaptics(duration);
  }

  Future<void> _playHaptics(Duration duration) async {
    if (await Vibration.hasVibrator() ?? false) {
      final int totalSteps = 20; // Number of vibrations
      final int stepDuration = duration.inMilliseconds ~/ totalSteps;
      
      for (int i = 0; i < totalSteps; i++) {
        if (!_isSpinning) break;
        
        // Vibrate with decreasing intensity/frequency simulation
        // Since we can't easily control intensity on all devices, we just tick
        Vibration.vibrate(duration: 15);
        
        // Wait longer as it slows down (simulating deceleration)
        // Simple linear increase in delay isn't perfect for decelerate curve but works for feel
        // Let's just use the curve value if possible, but here we just approximate
        await Future.delayed(Duration(milliseconds: stepDuration));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('소주병 돌리기'),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.blueGrey[900], // Dark charcoal background
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Status Text
            Text(
              _isSpinning ? "두구두구..." : "병을 눌러서 돌려보세요!",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 60),
            
            // Bottle Widget
            GestureDetector(
              onTap: _spinBottle,
              child: Transform.rotate(
                angle: _currentRotation,
                child: const SojuBottleWidget(),
              ),
            ),
            
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class SojuBottleWidget extends StatelessWidget {
  const SojuBottleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Soju Green Color
    final Color sojuGreen = Colors.green[700]!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Cap
        Container(
          width: 30,
          height: 15,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          ),
        ),
        // Neck
        Container(
          width: 24,
          height: 60,
          color: sojuGreen,
        ),
        // Shoulder (Transition)
        Container(
          width: 80,
          height: 20,
          decoration: BoxDecoration(
            color: sojuGreen,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
        ),
        // Body
        Container(
          width: 80,
          height: 140,
          decoration: BoxDecoration(
            color: sojuGreen,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(10)),
          ),
          child: Center(
            // Label
            child: Container(
              width: 80,
              height: 50,
              color: Colors.white.withOpacity(0.9),
              child: Center(
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      "참",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
