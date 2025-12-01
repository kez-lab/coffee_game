import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

class DiceGameScreen extends StatefulWidget {
  const DiceGameScreen({super.key});

  @override
  State<DiceGameScreen> createState() => _DiceGameScreenState();
}

class _DiceGameScreenState extends State<DiceGameScreen> {
  int _diceCount = 2;
  List<int> _diceValues = [1, 1];
  bool _isRolling = false;
  int _total = 2;
  Timer? _rollTimer;

  @override
  void initState() {
    super.initState();
    _updateDiceCount(_diceCount);
  }

  @override
  void dispose() {
    _rollTimer?.cancel();
    super.dispose();
  }

  void _updateDiceCount(int newCount) {
    setState(() {
      _diceCount = newCount;
      _diceValues = List.generate(_diceCount, (_) => 1);
      _calculateTotal();
    });
  }

  void _calculateTotal() {
    _total = _diceValues.fold(0, (sum, val) => sum + val);
  }

  void _rollDice() async {
    if (_isRolling) return;

    setState(() {
      _isRolling = true;
    });

    // 가변 속도 (점점 느려짐)
    int rollCount = 10;
    int currentDelay = 50;

    for (int i = 0; i < rollCount; i++) {
      await Future.delayed(Duration(milliseconds: currentDelay));
      
      if (!mounted) return;

      setState(() {
        for (int j = 0; j < _diceCount; j++) {
          _diceValues[j] = Random().nextInt(6) + 1;
        }
        _calculateTotal();
      });

      // 굴러가는 동안 약한 진동
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 15);
      }

      // 딜레이 증가 (Ease-out 효과)
      if (i > rollCount ~/ 2) {
        currentDelay += 30;
      }
    }

    _finishRolling();
  }

  void _finishRolling() async {
    setState(() {
      _isRolling = false;
    });
    
    // 멈출 때 강한 진동
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 200);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('다이스 마스터'),
        backgroundColor: Colors.green[800],
      ),
      backgroundColor: Colors.green[900], // 카지노 테이블 느낌
      body: Column(
        children: [
          // 상단: 합계 표시
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            color: Colors.black26,
            child: Column(
              children: [
                const Text(
                  "TOTAL",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "$_total",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // 중앙: 주사위 영역
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 20,
                    runSpacing: 20,
                    children: _diceValues.map((value) => DiceWidget(value: value)).toList(),
                  ),
                ),
              ),
            ),
          ),

          // 하단: 컨트롤 영역
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // 주사위 개수 조절
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "주사위 개수: ",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.white),
                      onPressed: _isRolling || _diceCount <= 1 
                          ? null 
                          : () => _updateDiceCount(_diceCount - 1),
                    ),
                    Text(
                      "$_diceCount",
                      style: const TextStyle(
                        color: Colors.white, 
                        fontSize: 24, 
                        fontWeight: FontWeight.bold
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                      onPressed: _isRolling || _diceCount >= 6 
                          ? null 
                          : () => _updateDiceCount(_diceCount + 1),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // ROLL 버튼
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isRolling ? null : _rollDice,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[700],
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      "ROLL",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DiceWidget extends StatefulWidget {
  final int value;
  final double size;

  const DiceWidget({
    super.key,
    required this.value,
    this.size = 80,
  });

  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget> {
  double _turns = 0.0;
  double _scale = 1.0;

  @override
  void didUpdateWidget(covariant DiceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      // 값이 바뀔 때마다 회전 및 스케일 효과
      setState(() {
        _turns += 0.25 + Random().nextDouble() * 0.5; // 90도 ~ 270도 회전
        _scale = 1.1; // 살짝 커짐
      });
      
      // 스케일 복구
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() {
            _scale = 1.0;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: _turns,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(widget.size * 0.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(4, 4),
              ),
            ],
          ),
          child: CustomPaint(
            painter: DicePainter(widget.value),
          ),
        ),
      ),
    );
  }
}

class DicePainter extends CustomPainter {
  final int value;

  DicePainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final double dotSize = size.width * 0.18;
    final double center = size.width / 2;
    final double left = size.width * 0.25;
    final double right = size.width * 0.75;
    final double top = size.height * 0.25;
    final double bottom = size.height * 0.75;

    // 점 위치 정의
    final Map<int, List<Offset>> dots = {
      1: [Offset(center, center)],
      2: [Offset(left, top), Offset(right, bottom)],
      3: [Offset(left, top), Offset(center, center), Offset(right, bottom)],
      4: [Offset(left, top), Offset(right, top), Offset(left, bottom), Offset(right, bottom)],
      5: [Offset(left, top), Offset(right, top), Offset(center, center), Offset(left, bottom), Offset(right, bottom)],
      6: [Offset(left, top), Offset(right, top), Offset(left, center), Offset(right, center), Offset(left, bottom), Offset(right, bottom)],
    };

    if (dots.containsKey(value)) {
      for (final offset in dots[value]!) {
        canvas.drawCircle(offset, dotSize / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
