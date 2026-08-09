import 'package:flutter/material.dart';

/// สีทั้งหมดของแอป — ดึงมาจาก CSS variables ของไฟล์ HTML ต้นฉบับ
/// (:root { --ink, --paper, --green-deep, --brass, ... })
class AppColors {
  AppColors._();

  static const ink = Color(0xFF1B1B18);
  static const paper = Color(0xFFF6F0DF);
  static const paperDeep = Color(0xFFEEE3C7);
  static const rule = Color(0xFFCDB98D);
  static const ruleSoft = Color(0xFFE0D3AC);

  static const greenDeep = Color(0xFF12402A);
  static const greenDark = Color(0xFF0A2A1B);
  static const greenMid = Color(0xFF1C5238);

  static const brass = Color(0xFFB8862B);
  static const brassLight = Color(0xFFD8AD55);

  static const credit = Color(0xFF2F6F4E); // สีรายรับ
  static const creditBg = Color(0xFFE5EFE6);
  static const debit = Color(0xFFA23B3B); // สีรายจ่าย
  static const debitBg = Color(0xFFF3E4E0);

  static const white = Color(0xFFFFFDF8);
  static const textMuted = Color(0xFF6B6552);
  static const textFaint = Color(0xFF948A6C);
}

/// ธีมหลักของแอป — ใช้ฟอนต์ระบบแทน Google Fonts เพื่อไม่ต้องพึ่งอินเทอร์เน็ต
/// ถ้าต้องการใช้ฟอนต์ Sarabun/JetBrains Mono จริง ให้เพิ่ม package `google_fonts`
/// ใน pubspec.yaml แล้วแทนที่ fontFamily ด้วย GoogleFonts.sarabun() เป็นต้น
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.greenDeep,
        primary: AppColors.greenDeep,
        secondary: AppColors.brass,
        surface: AppColors.white,
        error: AppColors.debit,
      ),
      fontFamily: 'Sarabun',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.greenDeep,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.greenDeep,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.greenDeep,
          side: const BorderSide(color: AppColors.greenDeep, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: Color(0xFFDDD2AE), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: Color(0xFFDDD2AE), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: AppColors.greenDeep, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: const BorderSide(color: AppColors.debit, width: 1.5),
        ),
      ),
    );
  }
}
