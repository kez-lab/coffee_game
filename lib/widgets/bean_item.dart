import 'package:flutter/material.dart';
import 'package:coffee_game/theme/app_theme.dart';

class BeanItem extends StatelessWidget {
  final bool isRevealed;
  final bool isBomb;
  final VoidCallback onTap;

  const BeanItem({
    super.key,
    required this.isRevealed,
    required this.isBomb,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isRevealed
              ? (isBomb ? Colors.red.shade100 : Colors.white)
              : AppTheme.beanBrown,
          borderRadius: BorderRadius.circular(12),
          boxShadow: !isRevealed
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: isRevealed
              ? Text(
                  isBomb ? "💥" : "😄",
                  style: const TextStyle(fontSize: 32),
                )
              : const Icon(
                  Icons.coffee_rounded,
                  color: Colors.white,
                  size: 32,
                ),
        ),
      ),
    );
  }
}
