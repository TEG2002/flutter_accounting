import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/brand_logo.dart';
import 'welcome_screen.dart';

/// หน้าที่ 4: รายการบัญชี (Dashboard) — สรุปยอด + ตาราง/รายการธุรกรรม
/// รวมหน้าที่ 5 ด้วย: เพิ่มรายการบันทึก (เปิด AddTransactionSheet) และลบรายการ
class DashboardScreen extends StatefulWidget {
  final UserModel user;
  const DashboardScreen({super.key, required this.user});

  static const routeName = '/dashboard';

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<TransactionModel> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final list = await ApiService.instance.getTransactions(widget.user.email);
    setState(() {
      _transactions = list;
      _loading = false;
    });
  }

  double get _income => _transactions
      .where((t) => t.type == TxType.income)
      .fold(0.0, (s, t) => s + t.amount);

  double get _expense => _transactions
      .where((t) => t.type == TxType.expense)
      .fold(0.0, (s, t) => s + t.amount);

  String _money(double n) {
    // จัดรูปแบบเงินบาทแบบง่าย ไม่ต้องพึ่ง package intl
    final fixed = n.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => ',',
    );
    return '฿$intPart.${parts[1]}';
  }

  String _formatDate(DateTime d) {
    const months = [
      'ม.ค.',
      'ก.พ.',
      'มี.ค.',
      'เม.ย.',
      'พ.ค.',
      'มิ.ย.',
      'ก.ค.',
      'ส.ค.',
      'ก.ย.',
      'ต.ค.',
      'พ.ย.',
      'ธ.ค.',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year + 543}';
  }

  Future<void> _openAddSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTransactionSheet(),
    );
    if (result == null) return;

    await ApiService.instance.addTransaction(
      userEmail: widget.user.email,
      date: result['date'] as DateTime,
      desc: result['desc'] as String,
      category: result['category'] as String,
      type: result['type'] as TxType,
      amount: result['amount'] as double,
    );
    await _refresh();
  }

  Future<void> _deleteTransaction(TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: const Text('ต้องการลบรายการนี้ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('ลบ', style: TextStyle(color: AppColors.debit)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ApiService.instance.deleteTransaction(tx.id);
    await _refresh();
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // < 700px (มือถือ/แท็บเล็ตแนวตั้ง) ใช้เลย์เอาต์แบบย่อ กัน AppBar overflow
    final isNarrow = screenWidth < 700;

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        titleSpacing: 12,
        title: BrandLogo(onTap: _refresh, compact: isNarrow),
        actions: isNarrow
            ? [
                // จอแคบ: ซ่อนอีเมลผู้ใช้ เหลือแค่ไอคอนออกจากระบบ (มี tooltip บอกชื่อ)
                IconButton(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, size: 20),
                  tooltip: 'ออกจากระบบ (${widget.user.name})',
                  color: AppColors.greenDeep,
                ),
                const SizedBox(width: 4),
              ]
            : [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: Text(
                        '${widget.user.name} · ${widget.user.email}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
                TextButton(onPressed: _logout, child: const Text('ออกจากระบบ')),
                const SizedBox(width: 8),
              ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        backgroundColor: AppColors.brass,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('เพิ่มรายการ', style: TextStyle(color: Colors.white)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  // จำกัดความกว้างบนจอเดสก์ท็อป/เว็บ ให้อ่านง่าย ไม่ยืดเต็มจอ
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                    children: [
                      const Text(
                        'รายการบัญชี',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.greenDeep,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'บันทึกและติดตามรายรับ-รายจ่ายของคุณวันนี้',
                        style:
                            TextStyle(fontSize: 14, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 20),

                      // ---------- Summary cards ----------
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isNarrow = constraints.maxWidth < 560;
                          final cards = [
                            _SummaryStamp(
                              label: 'ยอดคงเหลือ',
                              value: _money(_income - _expense),
                              color: AppColors.greenDeep,
                            ),
                            _SummaryStamp(
                              label: 'รายรับรวม',
                              value: _money(_income),
                              color: AppColors.credit,
                            ),
                            _SummaryStamp(
                              label: 'รายจ่ายรวม',
                              value: _money(_expense),
                              color: AppColors.debit,
                            ),
                          ];
                          if (isNarrow) {
                            return Column(
                              children: cards
                                  .map(
                                    (c) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: c,
                                    ),
                                  )
                                  .toList(),
                            );
                          }
                          return Row(
                            children: cards
                                .map(
                                  (c) => Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: c,
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 24),

                      // ---------- Transaction list ----------
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          border: Border.all(color: AppColors.rule, width: 1.5),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 16,
                              ),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: AppColors.rule,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'รายการทั้งหมด',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${_transactions.length} รายการ',
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      color: AppColors.textFaint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_transactions.isEmpty)
                              const _EmptyState()
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _transactions.length,
                                separatorBuilder: (_, __) => const Divider(
                                  height: 1,
                                  color: AppColors.ruleSoft,
                                ),
                                itemBuilder: (context, i) {
                                  final t = _transactions[i];
                                  final isIncome = t.type == TxType.income;
                                  return ListTile(
                                    title: Text(
                                      t.desc,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Row(
                                        children: [
                                          Text(
                                            _formatDate(t.date),
                                            style: const TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 12,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.paperDeep,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                20,
                                              ),
                                            ),
                                            child: Text(
                                              t.category,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: Color(0xFF5A5440),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${isIncome ? '+' : '-'}${_money(t.amount)}',
                                          style: TextStyle(
                                            fontFamily: 'monospace',
                                            fontWeight: FontWeight.w600,
                                            color: isIncome
                                                ? AppColors.credit
                                                : AppColors.debit,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: AppColors.debit,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _deleteTransaction(t),
                                          tooltip: 'ลบ',
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Center(
                        child: Text(
                          'เล่มบัญชี — ข้อมูลอยู่ในหน่วยความจำของเซสชันนี้เท่านั้น',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11.5,
                            color: Color(0xFFA89F80),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _SummaryStamp extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryStamp({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.rule, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 4,
            color: color,
            margin: const EdgeInsets.only(bottom: 12),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              letterSpacing: 1.2,
              color: AppColors.textFaint,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      child: Column(
        children: const [
          Icon(Icons.receipt_long_outlined, size: 56, color: AppColors.rule),
          SizedBox(height: 16),
          Text(
            'ยังไม่มีรายการ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 6),
          Text(
            'เริ่มบันทึกรายการแรกของคุณโดยกดปุ่ม "เพิ่มรายการ"',
            style: TextStyle(fontSize: 13.5, color: AppColors.textFaint),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
