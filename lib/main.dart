import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const LedgerBookApp());
}

class LedgerBookApp extends StatelessWidget {
  const LedgerBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'เล่มบัญชี — Ledger Book',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // เริ่มต้นที่หน้า Welcome เสมอ — ตรงกับ view-welcome ในไฟล์ HTML เดิม
      home: const WelcomeScreen(),
    );
  }
}
