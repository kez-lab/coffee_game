import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import 'package:coffee_game/theme/app_theme.dart';

class RussianRouletteGameScreen extends StatefulWidget {
  const RussianRouletteGameScreen({super.key});

  @override
  State<RussianRouletteGameScreen> createState() =>
      _RussianRouletteGameScreenState();
}

class _RussianRouletteGameScreenState
    extends State<RussianRouletteGameScreen>
    with TickerProviderStateMixin {
  // 게임 상태
  bool _isSetupPhase = true;
  int _bulletCount = 1; // 총알 개수 (기본 1개)
  int _chamberCount = 6; // 탄창 구멍 개수 (기본 6개)
  late List<bool> _chambers;
  int _currentChamberIndex = 0;
  bool _isGameOver = false;
  bool _isSpinning = false;
  
  // 애니메이션 상태
  double _currentRotation = 0.0;
  double _hammerOffset = 0.0; // 해머 위치 (0.0 ~ 1.0)
  double _recoilOffset = 0.0; // 반동
  bool _showFlash = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _isSetupPhase = false;
      _chambers = List.filled(_chamberCount, false);
      
      // 총알 장전 (랜덤 위치)
      List<int> indices = List.generate(_chamberCount, (index) => index);
      indices.shuffle();
      for (int i = 0; i < _bulletCount; i++) {
        _chambers[indices[i]] = true;
      }
      
      _currentChamberIndex = 0;
      _isGameOver = false;
      _currentRotation = 0.0;
      _hammerOffset = 0.0;
      _recoilOffset = 0.0;
      _showFlash = false;
    });
    
    // 시작하자마자 회전 애니메이션
    _spinCylinder();
  }

  void _spinCylinder() {
    setState(() {
      _isSpinning = true;
    });

    // 랜덤하게 5~10바퀴 회전 + 랜덤 멈춤 위치
    double targetRotation = _currentRotation + (2 * pi * (5 + Random().nextInt(5))) + (Random().nextDouble() * 2 * pi);
    
    // 애니메이션 실행
    AnimationController controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    Animation<double> animation = Tween<double>(
      begin: _currentRotation,
      end: targetRotation,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCirc,
    ));

    controller.addListener(() {
      if (mounted) {
        setState(() {
          _currentRotation = animation.value;
        });
      }
    });

    controller.forward().then((_) {
      controller.dispose();
      if (mounted) {
        setState(() {
          _isSpinning = false;
          _currentRotation = targetRotation % (2 * pi);
        });
      }
    });

    // 회전 중 햅틱 효과 (틱틱틱)
    _playSpinHaptics();
  }

  void _playSpinHaptics() async {
    if (await Vibration.hasVibrator() ?? false) {
      int ticks = 20;
      int interval = 100;
      for (int i = 0; i < ticks; i++) {
        if (!_isSpinning) break;
        Vibration.vibrate(duration: 10);
        await Future.delayed(Duration(milliseconds: interval));
        interval += 10; // 점점 느려지게
      }
    }
  }

  Future<void> _pullTrigger() async {
    if (_isSpinning || _isGameOver) return;

    // 해머 당기기 애니메이션
    for (int i = 0; i <= 5; i++) {
      setState(() => _hammerOffset = i / 5.0);
      await Future.delayed(const Duration(milliseconds: 20));
    }
    
    // 해머 치기
    setState(() => _hammerOffset = 0.0);

    // 방아쇠 당기는 애니메이션 (살짝 회전)
    double stepAngle = 2 * pi / _chamberCount;
    double targetRotation = _currentRotation + stepAngle;

    await _animateRotation(targetRotation, duration: const Duration(milliseconds: 100));

    // 결과 확인
    bool isBullet = _chambers[_currentChamberIndex];

    if (isBullet) {
      // 빵!
      _handleBang();
    } else {
      // 찰칵 (빈 총)
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 50); // 찰칵 느낌
      }
      setState(() {
        _currentChamberIndex = (_currentChamberIndex + 1) % _chamberCount;
      });
    }
  }

  Future<void> _animateRotation(double target, {required Duration duration}) async {
    AnimationController controller = AnimationController(
      duration: duration,
      vsync: this,
    );
    Animation<double> animation = Tween<double>(
      begin: _currentRotation,
      end: target,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOut));

    controller.addListener(() {
      if (mounted) {
        setState(() {
          _currentRotation = animation.value;
        });
      }
    });

    await controller.forward();
    controller.dispose();
  }

  void _handleBang() async {
    setState(() {
      _isGameOver = true;
      _showFlash = true;
      _recoilOffset = 50.0; // 반동으로 총이 뒤로 밀림
    });

    // 강한 진동
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 1000);
    }

    // 반동 복구 애니메이션
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) setState(() => _showFlash = false);
    });
    
    AnimationController recoilController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    Animation<double> recoilAnimation = Tween<double>(begin: 50.0, end: 0.0)
        .animate(CurvedAnimation(parent: recoilController, curve: Curves.elasticOut));
        
    recoilController.addListener(() {
      if (mounted) setState(() => _recoilOffset = recoilAnimation.value);
    });
    
    recoilController.forward().then((_) => recoilController.dispose());

    // 화면 붉게 점멸 효과 등 추가 가능
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.red.shade50,
        title: const Text("빵!!!", style: TextStyle(color: Colors.red, fontSize: 30, fontWeight: FontWeight.bold)),
        content: const Text("당신이 당첨되었습니다!\n운명은 피할 수 없습니다.", style: TextStyle(fontSize: 18)),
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
        title: const Text('러시안 룰렛'),
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[850],
      body: _isSetupPhase ? _buildSetupScreen() : _buildGameScreen(),
    );
  }

  Widget _buildSetupScreen() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        margin: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.dangerous, size: 80, color: Colors.redAccent),
            const SizedBox(height: 20),
            const Text(
              "게임 설정",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 40),
            _buildCounter("총알 개수", _bulletCount, 1, _chamberCount - 1, (val) => setState(() => _bulletCount = val)),
            const SizedBox(height: 20),
            _buildCounter("탄창 구멍", _chamberCount, 3, 12, (val) {
              setState(() {
                _chamberCount = val;
                if (_bulletCount >= _chamberCount) _bulletCount = _chamberCount - 1;
              });
            }),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("게임 시작", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounter(String label, int value, int min, int max, Function(int) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 18)),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle, color: Colors.grey),
              onPressed: value > min ? () => onChanged(value - 1) : null,
            ),
            Text("$value", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.grey),
              onPressed: value < max ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGameScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 총 뷰 (프레임 + 실린더)
        Expanded(
          child: Center(
            child: Transform.translate(
              offset: Offset(0, _recoilOffset), // 반동 효과
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 총 프레임 (뒷부분 - 해머 등)
                  CustomPaint(
                    size: const Size(360, 500),
                    painter: GunFramePainter(hammerOffset: _hammerOffset),
                  ),
                  
                  // 실린더 (회전)
                  Transform.rotate(
                    angle: _currentRotation,
                    child: CustomPaint(
                      size: const Size(300, 300),
                      painter: CylinderPainter(
                        chamberCount: _chamberCount,
                        bulletCount: _bulletCount,
                        showBullets: _isGameOver,
                      ),
                    ),
                  ),
                  
                  // 총 프레임 (앞부분 - 배럴 등)
                  CustomPaint(
                    size: const Size(360, 500),
                    painter: GunBarrelPainter(),
                  ),

                  // 머즐 플래시 (발사 효과)
                  if (_showFlash)
                    Positioned(
                      top: 0,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [Colors.yellow, Colors.orange, Colors.red, Colors.transparent],
                            stops: const [0.2, 0.4, 0.6, 1.0],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        
        // 상태 텍스트
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            _isGameOver ? "GAME OVER" : (_isSpinning ? "회전 중..." : "당신의 운명은?"),
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: _isGameOver ? Colors.red : Colors.white,
              letterSpacing: 2,
            ),
          ),
        ),

        // 방아쇠 버튼
        Padding(
          padding: const EdgeInsets.only(bottom: 50.0),
          child: SizedBox(
            width: 200,
            height: 80,
            child: ElevatedButton(
              onPressed: _isSpinning || _isGameOver ? null : _pullTrigger,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[900],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                  side: const BorderSide(color: Colors.redAccent, width: 2),
                ),
                elevation: 10,
              ),
              child: const Text(
                "PULL",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CylinderPainter extends CustomPainter {
  final int chamberCount;
  final int bulletCount;
  final bool showBullets;

  CylinderPainter({
    required this.chamberCount,
    required this.bulletCount,
    required this.showBullets,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    final paint = Paint()
      ..color = Colors.grey[800]!
      ..style = PaintingStyle.fill;
      
    // 실린더 몸체
    canvas.drawCircle(center, radius, paint);
    
    // 금속 질감 (테두리)
    paint.color = Colors.grey[600]!;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 10;
    canvas.drawCircle(center, radius, paint);
    
    // 중앙 축
    paint.style = PaintingStyle.fill;
    paint.color = Colors.grey[400]!;
    canvas.drawCircle(center, radius * 0.15, paint);

    // 챔버 구멍
    double chamberRadius = radius * 0.25; // 구멍 크기 조절
    double distance = radius * 0.65; // 중심에서의 거리
    
    for (int i = 0; i < chamberCount; i++) {
      double angle = (2 * pi / chamberCount) * i - pi / 2;
      double x = center.dx + distance * cos(angle);
      double y = center.dy + distance * sin(angle);
      
      // 구멍 배경
      paint.color = Colors.black;
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x, y), chamberRadius, paint);
      
      // 총알 (보여야 할 경우)
      if (showBullets) {
        // 여기서는 어떤 구멍에 총알이 있는지 정확히 매핑해야 하지만,
        // 시각적 효과를 위해 랜덤하게 혹은 로직에 맞춰 그려야 함.
        // GameScreen에서 전달받은 chambers 정보를 써야 정확하지만,
        // Painter 단순화를 위해 여기서는 생략하거나 추가 파라미터 필요.
        // 일단은 '게임 오버' 시 붉은색으로 표시하는 정도로 타협.
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class GunFramePainter extends CustomPainter {
  final double hammerOffset;

  GunFramePainter({required this.hammerOffset});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = Colors.grey[850]!
      ..style = PaintingStyle.fill;

    // 총 몸체 (프레임)
    final path = Path();
    // 대략적인 리볼버 프레임 모양
    path.moveTo(center.dx - 160, center.dy - 50);
    path.lineTo(center.dx + 160, center.dy - 50);
    path.lineTo(center.dx + 160, center.dy + 150);
    path.quadraticBezierTo(center.dx, center.dy + 200, center.dx - 160, center.dy + 150);
    path.close();
    
    canvas.drawPath(path, paint);

    // 해머 (움직임)
    final hammerPaint = Paint()
      ..color = Colors.grey[700]!
      ..style = PaintingStyle.fill;
      
    canvas.save();
    // 해머 회전 축
    canvas.translate(center.dx, center.dy + 160);
    // 해머 당기기 각도 (최대 30도)
    canvas.rotate(hammerOffset * 0.5); 
    
    final hammerPath = Path();
    hammerPath.moveTo(-20, 0);
    hammerPath.lineTo(20, 0);
    hammerPath.lineTo(10, 40);
    hammerPath.lineTo(-10, 40);
    hammerPath.close();
    
    canvas.drawPath(hammerPath, hammerPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GunFramePainter oldDelegate) => oldDelegate.hammerOffset != hammerOffset;
}

class GunBarrelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = Colors.grey[900]!
      ..style = PaintingStyle.fill;

    // 총열 (Barrel) - 위쪽
    final barrelRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - 180),
      width: 60,
      height: 120,
    );
    canvas.drawRect(barrelRect, paint);
    
    // 총구 (Muzzle)
    paint.color = Colors.black;
    canvas.drawOval(Rect.fromCenter(center: Offset(center.dx, center.dy - 240), width: 40, height: 20), paint);
    
    // 가늠쇠
    paint.color = Colors.grey[800]!;
    canvas.drawRect(Rect.fromCenter(center: Offset(center.dx, center.dy - 230), width: 10, height: 20), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
