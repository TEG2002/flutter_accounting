import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/add_transaction_sheet.dart';
import 'welcome_screen.dart';

/// Dashboard สไตล์ modern fintech พร้อม Drawer Menu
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
  bool _hideBalance = false;

  // ---------- palette ----------
  static const Color _bg = Color(0xFFF6F5F1);
  static const Color _ink = Color(0xFF22302B);
  static const Color _muted = Color(0xFF9AA096);
  static const Color _green = Color(0xFF12855C);
  static const Color _greenDark = Color(0xFF0B4A36);
  static const Color _red = Color(0xFFE05252);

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

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'สวัสดีตอนเช้า ☀️';
    if (h < 17) return 'สวัสดีตอนบ่าย';
    return 'สวัสดีตอนเย็น 🌙';
  }

  IconData _categoryIcon(String c) {
    if (c.contains('อาหาร') || c.contains('กิน')) return Icons.ramen_dining;
    if (c.contains('เดินทาง')) return Icons.directions_car_filled_rounded;
    if (c.contains('บ้าน') || c.contains('ที่พัก')) return Icons.home_rounded;
    if (c.contains('ช้อป') || c.contains('ซื้อ'))
      return Icons.shopping_bag_rounded;
    if (c.contains('สุขภาพ')) return Icons.favorite_rounded;
    if (c.contains('บันเทิง')) return Icons.sports_esports_rounded;
    if (c.contains('เงินเดือน') || c.contains('รายได้'))
      return Icons.work_outline_rounded;
    if (c.contains('โบนัส')) return Icons.emoji_events_rounded;
    if (c.contains('ลงทุน')) return Icons.trending_up_rounded;
    return Icons.payments_outlined;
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('ยืนยันการลบ'),
        content: const Text('ต้องการลบรายการนี้ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('ลบ',
                style: TextStyle(color: _red, fontWeight: FontWeight.w700)),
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

  // ---------- Drawer ----------
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: _bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ส่วนหัว drawer: รูปผู้ใช้ + ชื่อ + อีเมล
            Container(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_greenDark, _green],
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Text(
                      widget.user.name.isEmpty
                          ? 'U'
                          : widget.user.name[0].toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _drawerItem(
              icon: Icons.home_rounded,
              label: 'หน้าหลัก',
              selected: true,
              onTap: () => Navigator.of(context).pop(),
            ),
            _drawerItem(
              icon: Icons.add_circle_outline_rounded,
              label: 'เพิ่มรายการ',
              onTap: () {
                Navigator.of(context).pop();
                _openAddSheet();
              },
            ),
            _drawerItem(
              icon: Icons.refresh_rounded,
              label: 'รีเฟรชข้อมูล',
              onTap: () {
                Navigator.of(context).pop();
                _refresh();
              },
            ),
            const Divider(indent: 20, endIndent: 20, height: 24),
            _drawerItem(
              icon: Icons.logout_rounded,
              label: 'ออกจากระบบ',
              iconColor: _red,
              textColor: _red,
              onTap: _logout,
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Center(
                child: Text('v1.0.0',
                    style: TextStyle(fontSize: 11, color: _muted)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String label,
    bool selected = false,
    Color? iconColor,
    Color? textColor,
    required VoidCallback onTap,
  }) {
    final c = iconColor ?? (selected ? _green : _ink);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        selected: selected,
        selectedTileColor: _green.withOpacity(0.12),
        leading: Icon(icon, size: 22, color: c),
        title: Text(
          label,
          style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: textColor ?? c),
        ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      drawer: _buildDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        backgroundColor: _green,
        foregroundColor: Colors.white,
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('เพิ่มรายการ',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: _green,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: _green))
            : SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 110),
                      children: [
                        _buildHeader(),
                        _buildHeroCard(),
                        _buildWeekChart(),
                        _buildTransactions(),
                        const SizedBox(height: 28),
                        const Center(
                          child: Text(
                            'ข้อมูลเก็บไว้ในหน่วยความจำของเซสชันนี้',
                            style: TextStyle(fontSize: 10.5, color: _muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  // ---------- header ----------
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded, color: _ink),
              tooltip: 'เมนู',
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          const SizedBox(width: 4),
          CircleAvatar(
            radius: 22,
            backgroundColor: _greenDark,
            child: Text(
              widget.user.name.isEmpty
                  ? 'U'
                  : widget.user.name[0].toUpperCase(),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting(),
                    style: const TextStyle(fontSize: 12, color: _muted)),
                const SizedBox(height: 2),
                Text(
                  widget.user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700, color: _ink),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _logout,
            tooltip: 'ออกจากระบบ',
            icon: const Icon(Icons.logout_rounded, color: _muted, size: 22),
          ),
        ],
      ),
    );
  }

  // ---------- hero balance card ----------
  Widget _buildHeroCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_greenDark, _green],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: _green.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'ยอดคงเหลือ',
                style: TextStyle(
                    fontSize: 13, color: Colors.white70, letterSpacing: 0.5),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: _hideBalance ? 'แสดงยอด' : 'ซ่อนยอด',
                onPressed: () => setState(() => _hideBalance = !_hideBalance),
                icon: Icon(
                  _hideBalance
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  size: 19,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _hideBalance ? '฿ ••••••' : _money(_income - _expense),
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontFamily: 'monospace',
              height: 1.1,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _heroStat(Icons.arrow_downward_rounded, 'รายรับ', _money(_income),
                  const Color(0xFF7FE0B4)),
              const SizedBox(width: 12),
              _heroStat(Icons.arrow_upward_rounded, 'รายจ่าย', _money(_expense),
                  const Color(0xFFFFB4A6)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(IconData icon, String label, String value, Color tint) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white.withOpacity(0.16),
              child: Icon(icon, size: 16, color: tint),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style:
                          const TextStyle(fontSize: 11, color: Colors.white70)),
                  const SizedBox(height: 2),
                  Text(
                    _hideBalance ? '••••' : value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- 7-day chart ----------
  Widget _buildWeekChart() {
    const wd = ['อา.', 'จ.', 'อ.', 'พ.', 'พฤ.', 'ศ.', 'ส.'];
    final today = DateTime.now();
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final values = days
        .map((d) => _transactions
            .where((t) =>
                t.type == TxType.expense &&
                t.date.day == d.day &&
                t.date.month == d.month &&
                t.date.year == d.year)
            .fold<double>(0, (s, t) => s + t.amount))
        .toList();
    final maxV = values.fold<double>(0, (a, b) => a > b ? a : b);
    final weekTotal = values.fold<double>(0, (a, b) => a + b);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'การใช้จ่าย 7 วันล่าสุด',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700, color: _ink),
              ),
              const Spacer(),
              Text(_money(weekTotal),
                  style: const TextStyle(
                      fontSize: 12, fontFamily: 'monospace', color: _muted)),
            ],
          ),
          const SizedBox(height: 16),
          if (weekTotal == 0)
            const SizedBox(
              height: 90,
              child: Center(
                child: Text(
                  'ยังไม่มีข้อมูลการใช้จ่ายสัปดาห์นี้',
                  style: TextStyle(fontSize: 12.5, color: _muted),
                ),
              ),
            )
          else
            SizedBox(
              height: 96,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  final isToday = i == 6;
                  final h = 8 + (values[i] / maxV) * 56;
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 14,
                          height: values[i] == 0 ? 4 : h,
                          decoration: BoxDecoration(
                            color: isToday ? _green : _green.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          wd[days[i].weekday % 7],
                          style: TextStyle(
                            fontSize: 10,
                            color: isToday ? _green : _muted,
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  // ---------- transactions ----------
  Widget _buildTransactions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'รายการล่าสุด',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700, color: _ink),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _green.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_transactions.length}',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700, color: _green),
                ),
              ),
              const Spacer(),
              if (_transactions.isNotEmpty)
                const Text('ปัดซ้ายเพื่อลบ',
                    style: TextStyle(fontSize: 11, color: _muted)),
            ],
          ),
          const SizedBox(height: 12),
          if (_transactions.isEmpty) _buildEmpty(),
          ..._transactions.map(_buildTile),
        ],
      ),
    );
  }

  Widget _buildTile(TransactionModel t) {
    final isIncome = t.type == TxType.income;
    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await _deleteTransaction(t);
        return false;
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration:
            BoxDecoration(color: _red, borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isIncome
                    ? _green.withOpacity(0.12)
                    : _red.withOpacity(0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_categoryIcon(t.category),
                  size: 20, color: isIncome ? _green : _red),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.desc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: _ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_formatDate(t.date)} · ${t.category}',
                    style: const TextStyle(fontSize: 11.5, color: _muted),
                  ),
                ],
              ),
            ),
            Text(
              '${isIncome ? '+' : '-'}${_money(t.amount)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
                color: isIncome ? _green : _red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
                color: _green.withOpacity(0.10), shape: BoxShape.circle),
            child:
                const Icon(Icons.receipt_long_rounded, size: 32, color: _green),
          ),
          const SizedBox(height: 14),
          const Text('ยังไม่มีรายการ',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
          const SizedBox(height: 6),
          const Text(
            'เริ่มบันทึกธุรกรรมแรกของคุณเพื่อเห็นภาพรวมการเงิน',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: _muted),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _openAddSheet,
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('เพิ่มรายการแรก'),
          ),
        ],
      ),
    );
  }
}
