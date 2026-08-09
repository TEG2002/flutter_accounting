import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// โลโก้ "เล่มบัญชี — Ledger Book" ใช้ซ้ำได้ทุกหน้า (welcome / login / register / dashboard)
class BrandLogo extends StatelessWidget {
  final VoidCallback? onTap;

  /// เมื่อ true จะย่อขนาดโลโก้และซ่อนคำว่า "LEDGER BOOK"
  /// ใช้บนหน้าจอแคบ (มือถือ) เพื่อกัน overflow ใน AppBar
  final bool compact;

  const BrandLogo({super.key, this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final boxSize = compact ? 28.0 : 34.0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: boxSize,
            height: boxSize,
            decoration: BoxDecoration(
              color: AppColors.greenDeep,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: AppColors.brass, width: 1.2),
            ),
            child: Center(
              child: Container(
                width: 4,
                height: boxSize,
                color: AppColors.brass,
                alignment: Alignment.center,
              ),
            ),
          ),
          SizedBox(width: compact ? 8 : 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'เล่มบัญชี',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 16 : 20,
                  color: AppColors.greenDeep,
                ),
              ),
              if (!compact)
                const Text(
                  'LEDGER BOOK',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 9,
                    letterSpacing: 2,
                    color: AppColors.brass,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ฟังก์ชันตรวจสอบข้อมูลฟอร์ม ใช้ร่วมกันระหว่างหน้า login / register
class Validators {
  Validators._();

  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (!_emailRegex.hasMatch(v)) return 'กรุณากรอกอีเมลให้ถูกต้อง';
    return null;
  }

  static String? notEmpty(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < 6)
      return 'รหัสผ่านอย่างน้อย 6 ตัวอักษร';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty || value != original) {
      return 'รหัสผ่านไม่ตรงกัน';
    }
    return null;
  }
}

/// กล่องข้อความแจ้งเตือนแบบใน HTML เดิม (.form-msg.success / .form-msg.error)
class FormMessage extends StatelessWidget {
  final String? text;
  final bool isError;
  const FormMessage({super.key, required this.text, required this.isError});

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.isEmpty) return const SizedBox.shrink();
    final bg = isError ? AppColors.debitBg : AppColors.creditBg;
    final fg = isError ? AppColors.debit : AppColors.credit;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(3)),
      child: Text(text!, style: TextStyle(color: fg, fontSize: 13.5)),
    );
  }
}
