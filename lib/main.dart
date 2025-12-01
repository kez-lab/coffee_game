import 'package:flutter/material.dart';
import 'package:coffee_game/screens/home_screen.dart';
import 'package:coffee_game/theme/app_theme.dart';

// ==========================================
// [설정 및 실행 방법]
// 1. pubspec.yaml 파일에 아래 패키지를 추가하세요.
// dependencies:
//   flutter:
//     sdk: flutter
//   vibration: ^1.9.0 (또는 최신 버전)
//
// 2. Android 설정 (android/app/src/main/AndroidManifest.xml)
//    <manifest ...> 태그 안에 아래 권한을 추가하세요.
//    <uses-permission android:name="android.permission.VIBRATE"/>
// ==========================================

void main() {
  runApp(const MiniGameApp());
}

class MiniGameApp extends StatelessWidget {
  const MiniGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오늘의 내기',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeScreen(),
    );
  }
}
