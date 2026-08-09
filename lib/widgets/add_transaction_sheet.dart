import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';

/// เรียกใช้ผ่าน `showModalBottomSheet` หรือ `showDialog` จากหน้า Dashboard
/// คืนค่าเป็น Map ของข้อมูลรายการใหม่ เมื่อผู้ใช้กด "บันทึกรายการ" สำเร็จ
/// หรือคืนค่า null ถ้ายกเลิก
class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();

  DateTime _date = DateTime.now();
  String _category = kDefaultCategories.first;
  TxType _type = TxType.income;
  String? _errorMsg;

  @override
  void dispose() {
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _submit() {
    setState(() => _errorMsg = null);
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (!_formKey.currentState!.validate() || amount == null || amount <= 0) {
      setState(() => _errorMsg = 'กรุณากรอกข้อมูลให้ครบถ้วนและถูกต้อง');
      return;
    }
    Navigator.of(context).pop({
      'date': _date,
      'desc': _descCtrl.text.trim(),
      'category': _category,
      'type': _type,
      'amount': amount,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // ดันขึ้นให้พ้นคีย์บอร์ด
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          // จำกัดความกว้างบนจอเดสก์ท็อป/เว็บ ไม่ให้ฟอร์มยืดเต็มจอ
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'เพิ่มรายการบันทึก',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.greenDeep),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                FormMessage(text: _errorMsg, isError: true),

                // ---------- Type toggle ----------
                Row(
                  children: [
                    Expanded(
                      child: _TypeButton(
                        label: 'รายรับ',
                        selected: _type == TxType.income,
                        color: AppColors.credit,
                        bg: AppColors.creditBg,
                        onTap: () => setState(() => _type = TxType.income),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TypeButton(
                        label: 'รายจ่าย',
                        selected: _type == TxType.expense,
                        color: AppColors.debit,
                        bg: AppColors.debitBg,
                        onTap: () => setState(() => _type = TxType.expense),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // ---------- Date ----------
                const Text('วันที่', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 7),
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(),
                    child: Text(
                      '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // ---------- Description ----------
                const Text('รายละเอียด', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 7),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(hintText: 'เช่น ค่าอาหารกลางวัน'),
                  validator: (v) => Validators.notEmpty(v, 'กรุณากรอกรายละเอียด'),
                ),
                const SizedBox(height: 18),

                // ---------- Category ----------
                const Text('หมวดหมู่', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 7),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(),
                  items: kDefaultCategories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v ?? _category),
                ),
                const SizedBox(height: 18),

                // ---------- Amount ----------
                const Text('จำนวนเงิน (บาท)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 7),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(hintText: '0.00'),
                  validator: (v) {
                    final n = double.tryParse(v?.trim() ?? '');
                    if (n == null || n <= 0) return 'กรุณากรอกจำนวนเงินให้ถูกต้อง';
                    return null;
                  },
                ),
                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('ยกเลิก'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: const Text('บันทึกรายการ'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
          ),
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(3),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? bg : AppColors.paper,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: selected ? color : const Color(0xFFDDD2AE), width: 1.5),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: selected ? color : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
