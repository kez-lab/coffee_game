import 'dart:math';
import 'package:flutter/material.dart';

class CylinderWidget extends StatelessWidget {
  final int playerCount;
  final List<bool> chambers;
  final int currentChamber;
  final bool isGameOver;

  const CylinderWidget({
    super.key,
    required this.playerCount,
    required this.chambers,
    required this.currentChamber,
    required this.isGameOver,
  });

  @override
  Widget build(BuildContext context) {
    const cylinderRadius = 120.0;
    const chamberRadius = 20.0;

    return SizedBox(
      width: cylinderRadius * 2 + chamberRadius * 2 + 20,
      height: cylinderRadius * 2 + chamberRadius * 2 + 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 탄창 몸통 (큰 원)
          Container(
            width: cylinderRadius * 2,
            height: cylinderRadius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade800,
              border: Border.all(
                color: Colors.grey.shade700,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),

          // 중앙 핀
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade600,
              border: Border.all(
                color: Colors.grey.shade500,
                width: 2,
              ),
            ),
          ),

          // 탄창 구멍들 (작은 원들을 원형으로 배치)
          ...List.generate(playerCount, (index) {
            // 각도 계산 (360도를 인원수로 나눔)
            final angle = (2 * pi / playerCount) * index - pi / 2;

            // x, y 좌표 계산
            final x = cylinderRadius * cos(angle);
            final y = cylinderRadius * sin(angle);

            // 구멍 상태 결정
            Color chamberColor;
            if (isGameOver && chambers[index]) {
              chamberColor = Colors.red; // 총알이었던 구멍
            } else if (index < currentChamber) {
              chamberColor = Colors.grey.shade400; // 이미 확인된 구멍 (생존)
            } else {
              chamberColor = Colors.black; // 아직 확인 안 된 구멍
            }

            return Positioned(
              left: cylinderRadius + chamberRadius + 10 + x - chamberRadius,
              top: cylinderRadius + chamberRadius + 10 + y - chamberRadius,
              child: Container(
                width: chamberRadius * 2,
                height: chamberRadius * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: chamberColor,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: isGameOver && chambers[index]
                      ? const Icon(
                          Icons.whatshot,
                          color: Colors.white,
                          size: 20,
                        )
                      : null,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
