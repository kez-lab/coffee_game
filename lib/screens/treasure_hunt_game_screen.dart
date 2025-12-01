import 'dart:math';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:coffee_game/theme/app_theme.dart';

class TreasureHuntGameScreen extends StatefulWidget {
  const TreasureHuntGameScreen({super.key});

  @override
  State<TreasureHuntGameScreen> createState() => _TreasureHuntGameScreenState();
}

class _TreasureHuntGameScreenState extends State<TreasureHuntGameScreen> {
  // 게임 설정
  static const int gridSize = 5;
  static const int totalItems = gridSize * gridSize;
  
  // 아이템 정의
  static const String treasure = '💎';
  static const List<String> duds = ['👢', '🐟', '🦀', '🐚'];
  
  // 상태 변수
  late List<String> _items;
  late List<bool> _isRevealed;
  bool _isGameOver = false;
  int _treasureCount = 1; // 보물 개수 (기본 1개)
  int _foundCount = 0; // 찾은 보물 개수
  
  // 광고 관련
  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;
  final String _adUnitId = 'ca-app-pub-3940256099942544/1033173712'; // 테스트 ID

  @override
  void initState() {
    super.initState();
    _resetGame();
    _loadAd();
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _loadAd() {
    InterstitialAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isAdLoaded = true;
          _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadAd(); // 다음을 위해 미리 로드
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _loadAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('InterstitialAd failed to load: $error');
          _isAdLoaded = false;
        },
      ),
    );
  }

  void _resetGame() {
    setState(() {
      _isGameOver = false;
      _foundCount = 0;
      _isRevealed = List.filled(totalItems, false);
      
      // 아이템 배치
      int dudCount = totalItems - _treasureCount;
      _items = List.generate(dudCount, (index) {
        return duds[Random().nextInt(duds.length)];
      });
      
      for (int i = 0; i < _treasureCount; i++) {
        _items.add(treasure);
      }
      
      _items.shuffle();
    });
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        int tempCount = _treasureCount;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('보물 개수 설정'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('보물 개수: $tempCount개'),
                  Slider(
                    value: tempCount.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: '$tempCount',
                    onChanged: (value) {
                      setDialogState(() {
                        tempCount = value.toInt();
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _treasureCount = tempCount;
                      _resetGame();
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('확인'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _handleTap(int index) async {
    if (_isGameOver || _isRevealed[index]) return;

    setState(() {
      _isRevealed[index] = true;
    });

    if (_items[index] == treasure) {
      // 보물 발견!
      setState(() {
        _foundCount++;
      });
      
      if (_foundCount >= _treasureCount) {
        // 모든 보물 발견!
        _handleWin();
      } else {
        // 중간 보물 발견
        if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate(pattern: [0, 200, 50, 200]); // 중간 강도 진동
        }
      }
    } else {
      // 꽝
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 30, amplitude: 30); // 약한 진동
      }
    }
  }

  void _handleWin() async {
    setState(() {
      _isGameOver = true;
    });

    // 강하고 경쾌한 진동
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [0, 500, 100, 500, 100, 1000]);
    }

    // 다이얼로그 표시
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 축하합니다! 🎉'),
        content: const Text('모든 보물을 찾았습니다!\n행운의 주인공이 되셨습니다!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _tryShowAd();
            },
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _tryShowAd() {
    // 50% 확률로 광고 표시
    if (Random().nextBool() && _isAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('보물섬 찾기'),
        backgroundColor: Colors.lightBlue[300],
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettingsDialog,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.lightBlue[100]!, // SkyBlue 느낌
              Colors.orange[100]!,    // Sand 느낌
            ],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const Text(
                    "모래 언덕을 파서\n보물을 찾아보세요!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.brown,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "찾은 보물: $_foundCount / $_treasureCount",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridSize,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: totalItems,
                  itemBuilder: (context, index) {
                    return _buildGridItem(index);
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: ElevatedButton.icon(
                onPressed: _resetGame,
                icon: const Icon(Icons.refresh),
                label: const Text("다시 묻기"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown[400],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(int index) {
    final isRevealed = _isRevealed[index];
    final item = _items[index];
    final isTreasure = item == treasure;

    return GestureDetector(
      onTap: () => _handleTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isRevealed
              ? (isTreasure ? Colors.yellow[100] : Colors.grey[300])
              : Colors.brown[300], // SandyBrown
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
          border: isRevealed && isTreasure
              ? Border.all(color: Colors.amber, width: 3)
              : null,
        ),
        child: Center(
          child: isRevealed
              ? Text(
                  item,
                  style: const TextStyle(fontSize: 32),
                )
              : const Text(
                  '🏖️',
                  style: TextStyle(fontSize: 24),
                ),
        ),
      ),
    );
  }
}
