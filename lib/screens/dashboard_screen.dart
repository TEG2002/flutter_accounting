import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/add_transaction_sheet.dart';
import 'welcome_screen.dart';

// ─── palette ────────────────────────────────────────────────────────────────
const Color _bg = Color(0xFFF4F6F8);
const Color _white = Colors.white;
const Color _ink = Color(0xFF1A2332);
const Color _muted = Color(0xFF9BA3AF);
const Color _green = Color(0xFF00B14F);
const Color _greenDark = Color(0xFF007A38);
const Color _red = Color(0xFFE53E3E);
const Color _orange = Color(0xFFFF6B2C);
const Color _blue = Color(0xFF2563EB);

// ─── Notification model ──────────────────────────────────────────────────────
class _Notif {
  final String title;
  final String body;
  final IconData icon;
  final Color color;
  bool read;
  _Notif({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    this.read = false,
  });
}

// ─── Main screen ─────────────────────────────────────────────────────────────
class DashboardScreen extends StatefulWidget {
  final UserModel user;
  const DashboardScreen({super.key, required this.user});
  static const routeName = '/dashboard';

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  // ── data ──
  List<TransactionModel> _transactions = [];
  bool _loading = true;
  bool _hideBalance = false;

  // ── navigation ──
  int _currentTab = 0;

  // ── report tab ──
  int _reportTab = 0;

  // ── notifications ──
  final List<_Notif> _notifs = [
    _Notif(
      title: 'ยินดีต้อนรับ!',
      body: 'เริ่มบันทึกรายรับ-รายจ่ายเพื่อจัดการการเงินของคุณ',
      icon: Icons.waving_hand_rounded,
      color: _green,
    ),
    _Notif(
      title: 'เคล็ดลับการออม',
      body: 'ลองตั้งเป้าหมายการออมรายเดือนเพื่อสร้างวินัยทางการเงิน',
      icon: Icons.lightbulb_rounded,
      color: _orange,
    ),
    _Notif(
      title: 'ระบบพร้อมใช้งาน',
      body: 'แอปบัญชีส่วนตัวของคุณพร้อมแล้ว เพิ่มรายการแรกได้เลย',
      icon: Icons.check_circle_rounded,
      color: _blue,
    ),
  ];

  // ── search ──
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final list = await ApiService.instance.getTransactions(widget.user.email);
    setState(() {
      _transactions = list;
      _loading = false;
    });
  }

  // ── computed ──
  double get _income => _transactions
      .where((t) => t.type == TxType.income)
      .fold(0.0, (s, t) => s + t.amount);

  double get _expense => _transactions
      .where((t) => t.type == TxType.expense)
      .fold(0.0, (s, t) => s + t.amount);

  double get _balance => _income - _expense;

  int get _unreadCount => _notifs.where((n) => !n.read).length;

  List<TransactionModel> get _filtered {
    if (_searchQuery.isEmpty) return _transactions;
    final q = _searchQuery.toLowerCase();
    return _transactions
        .where((t) =>
            t.desc.toLowerCase().contains(q) ||
            t.category.toLowerCase().contains(q))
        .toList();
  }

  Map<int, double> _monthlyData(TxType type) {
    final now = DateTime.now();
    final result = <int, double>{};
    for (int i = 5; i >= 0; i--) {
      final m = now.month - i;
      final month = m <= 0 ? m + 12 : m;
      result[month] = _transactions
          .where((t) => t.type == type && t.date.month == month)
          .fold(0.0, (s, t) => s + t.amount);
    }
    return result;
  }

  String _money(double n) {
    final fixed = n.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => ',',
    );
    return '\u0e3f$intPart.${parts[1]}';
  }

  String _formatDate(DateTime d) {
    const months = [
      '\u0e21.\u0e04.',
      '\u0e01.\u0e1e.',
      '\u0e21\u0e35.\u0e04.',
      '\u0e40\u0e21.\u0e22.',
      '\u0e1e.\u0e04.',
      '\u0e21\u0e34.\u0e22.',
      '\u0e01.\u0e04.',
      '\u0e2a.\u0e04.',
      '\u0e01.\u0e22.',
      '\u0e15.\u0e04.',
      '\u0e1e.\u0e22.',
      '\u0e18.\u0e04.',
    ];
    return '${d.day} ${months[d.month - 1]}';
  }

  String _monthName(int m) {
    const names = [
      '',
      '\u0e21.\u0e04.',
      '\u0e01.\u0e1e.',
      '\u0e21\u0e35.\u0e04.',
      '\u0e40\u0e21.\u0e22.',
      '\u0e1e.\u0e04.',
      '\u0e21\u0e34.\u0e22.',
      '\u0e01.\u0e04.',
      '\u0e2a.\u0e04.',
      '\u0e01.\u0e22.',
      '\u0e15.\u0e04.',
      '\u0e1e.\u0e22.',
      '\u0e18.\u0e04.',
    ];
    return names[m];
  }

  IconData _categoryIcon(String c) {
    if (c.contains('\u0e2d\u0e32\u0e2b\u0e32\u0e23') ||
        c.contains('\u0e01\u0e34\u0e19')) return Icons.ramen_dining_rounded;
    if (c.contains('\u0e40\u0e14\u0e34\u0e19\u0e17\u0e32\u0e07'))
      return Icons.directions_car_filled_rounded;
    if (c.contains('\u0e1a\u0e49\u0e32\u0e19') ||
        c.contains('\u0e17\u0e35\u0e48\u0e1e\u0e31\u0e01'))
      return Icons.home_rounded;
    if (c.contains('\u0e0a\u0e49\u0e2d\u0e1b') ||
        c.contains('\u0e0b\u0e37\u0e49\u0e2d'))
      return Icons.shopping_bag_rounded;
    if (c.contains('\u0e2a\u0e38\u0e02\u0e20\u0e32\u0e1e'))
      return Icons.favorite_rounded;
    if (c.contains('\u0e1a\u0e31\u0e19\u0e40\u0e17\u0e34\u0e07'))
      return Icons.sports_esports_rounded;
    if (c.contains('\u0e40\u0e07\u0e34\u0e19\u0e40\u0e14\u0e37\u0e2d\u0e19') ||
        c.contains('\u0e23\u0e32\u0e22\u0e44\u0e14\u0e49'))
      return Icons.work_outline_rounded;
    if (c.contains('\u0e42\u0e1a\u0e19\u0e31\u0e2a'))
      return Icons.emoji_events_rounded;
    if (c.contains('\u0e25\u0e07\u0e17\u0e38\u0e19'))
      return Icons.trending_up_rounded;
    return Icons.payments_outlined;
  }

  Color _categoryColor(String c, bool isIncome) {
    if (isIncome) return _green;
    if (c.contains('\u0e2d\u0e32\u0e2b\u0e32\u0e23') ||
        c.contains('\u0e01\u0e34\u0e19')) return _orange;
    if (c.contains('\u0e40\u0e14\u0e34\u0e19\u0e17\u0e32\u0e07')) return _blue;
    if (c.contains('\u0e0a\u0e49\u0e2d\u0e1b')) return const Color(0xFF9333EA);
    if (c.contains('\u0e2a\u0e38\u0e02\u0e20\u0e32\u0e1e')) return _red;
    return _orange;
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
    if (mounted) {
      setState(() {
        _notifs.insert(
          0,
          _Notif(
            title:
                '\u0e1a\u0e31\u0e19\u0e17\u0e36\u0e01\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e2a\u0e33\u0e40\u0e23\u0e47\u0e08',
            body:
                '${result['desc']} \u2014 ${_money(result['amount'] as double)}',
            icon: Icons.receipt_long_rounded,
            color: result['type'] == TxType.income ? _green : _red,
          ),
        );
      });
    }
  }

  Future<void> _deleteTransaction(TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
            '\u0e22\u0e37\u0e19\u0e22\u0e31\u0e19\u0e01\u0e32\u0e23\u0e25\u0e1a'),
        content: const Text(
            '\u0e15\u0e49\u0e2d\u0e07\u0e01\u0e32\u0e23\u0e25\u0e1a\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e19\u0e35\u0e49\u0e43\u0e0a\u0e48\u0e2b\u0e23\u0e37\u0e2d\u0e44\u0e21\u0e48?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('\u0e22\u0e01\u0e40\u0e25\u0e34\u0e01'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('\u0e25\u0e1a',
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

  void _openSearch() {
    showSearch(
        context: context,
        delegate: _TxSearchDelegate(
            _transactions, _money, _formatDate, _categoryIcon));
  }

  void _openNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NotificationSheet(
        notifs: _notifs,
        onMarkAll: () {
          setState(() {
            for (final n in _notifs) n.read = true;
          });
          Navigator.pop(context);
        },
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _green))
          : RefreshIndicator(
              onRefresh: _refresh,
              color: _green,
              child: _buildCurrentTab(),
            ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              _navItem(0, Icons.home_rounded,
                  '\u0e20\u0e32\u0e1e\u0e23\u0e27\u0e21'),
              _navItem(1, Icons.receipt_long_rounded,
                  '\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e18\u0e38\u0e23\u0e01\u0e23\u0e23\u0e21'),
              const SizedBox(width: 56),
              _navItem(2, Icons.pie_chart_outline_rounded,
                  '\u0e07\u0e1a\u0e1b\u0e23\u0e30\u0e21\u0e32\u0e13'),
              _navItem(3, Icons.person_outline_rounded,
                  '\u0e1a\u0e31\u0e0d\u0e0a\u0e35\u0e1c\u0e39\u0e49\u0e43\u0e0a\u0e49'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = _currentTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentTab = index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: selected ? _green : _muted),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? _green : _muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _green,
        boxShadow: [
          BoxShadow(
            color: _green.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: IconButton(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentTab) {
      case 0:
        return _buildOverviewTab();
      case 1:
        return _buildTransactionsTab();
      case 2:
        return _buildBudgetTab();
      case 3:
        return _buildProfileTab();
      default:
        return _buildOverviewTab();
    }
  }

  // ══ TAB 0 — ภาพรวม ═══════════════════════════════════════════════════════
  Widget _buildOverviewTab() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildTopBar()),
        SliverToBoxAdapter(child: _buildWalletSection()),
        SliverToBoxAdapter(child: _buildMonthlyReportCard()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Row(
              children: [
                const Text(
                  '\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e25\u0e48\u0e32\u0e2a\u0e38\u0e14',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: _ink),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_transactions.length}',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _green),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _currentTab = 1),
                  child: const Text(
                    '\u0e14\u0e39\u0e17\u0e31\u0e49\u0e07\u0e2b\u0e21\u0e14',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _green),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_transactions.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _buildEmpty(),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: _buildTile(_transactions[i]),
              ),
              childCount: _transactions.length > 5 ? 5 : _transactions.length,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        _hideBalance
                            ? '\u0e3f \u2022\u2022\u2022\u2022\u2022\u2022'
                            : _money(_balance),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: _ink,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _hideBalance = !_hideBalance),
                        child: Icon(
                          _hideBalance
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 22,
                          color: _ink,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _openSearch,
                  icon: const Icon(Icons.search_rounded, size: 26, color: _ink),
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: _openNotifications,
                      icon: const Icon(Icons.notifications_outlined,
                          size: 26, color: _ink),
                    ),
                    if (_unreadCount > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: _red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$_unreadCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Text('\u0e22\u0e2d\u0e14\u0e23\u0e27\u0e21',
                    style: TextStyle(fontSize: 13, color: _muted)),
                const SizedBox(width: 4),
                Icon(Icons.help_outline_rounded, size: 14, color: _muted),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
            child: Row(
              children: [
                const Text(
                  '\u0e27\u0e2d\u0e25\u0e40\u0e25\u0e47\u0e17\u0e02\u0e2d\u0e07\u0e09\u0e31\u0e19',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: _ink),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {},
                  child: const Text(
                    '\u0e14\u0e39\u0e17\u0e31\u0e49\u0e07\u0e2b\u0e21\u0e14',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _green),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 18, endIndent: 18),
          _buildWalletRow(
            icon: Icons.account_balance_wallet_rounded,
            iconBg: _orange,
            label: '\u0e40\u0e07\u0e34\u0e19\u0e2a\u0e14',
            amount: _balance,
          ),
          _buildWalletRow(
            icon: Icons.credit_card_rounded,
            iconBg: _blue,
            label:
                '\u0e1a\u0e31\u0e15\u0e23\u0e40\u0e04\u0e23\u0e14\u0e34\u0e15/\u0e40\u0e14\u0e1a\u0e34\u0e15',
            amount: 0.0,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildWalletRow({
    required IconData icon,
    required Color iconBg,
    required String label,
    required double amount,
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: Colors.grey.shade100, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w500, color: _ink),
            ),
          ),
          Text(
            _hideBalance ? '\u0e3f \u2022\u2022\u2022\u2022' : _money(amount),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyReportCard() {
    final now = DateTime.now();
    final monthExpense = _transactions
        .where((t) =>
            t.type == TxType.expense &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0.0, (s, t) => s + t.amount);
    final monthIncome = _transactions
        .where((t) =>
            t.type == TxType.income &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0.0, (s, t) => s + t.amount);

    final expenseData = _monthlyData(TxType.expense);
    final incomeData = _monthlyData(TxType.income);
    final chartData = _reportTab == 0 ? expenseData : incomeData;
    final chartColor = _reportTab == 0 ? _red : _green;
    final maxVal = chartData.values.fold<double>(0, (a, b) => a > b ? a : b);

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(
              children: [
                const Text(
                  '\u0e23\u0e32\u0e22\u0e07\u0e32\u0e19\u0e1b\u0e23\u0e30\u0e08\u0e33\u0e40\u0e14\u0e37\u0e2d\u0e19\u0e19\u0e35\u0e49',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600, color: _ink),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _currentTab = 1),
                  child: const Text(
                    '\u0e14\u0e39\u0e23\u0e32\u0e22\u0e07\u0e32\u0e19',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _green),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _reportTab = 0),
                  child: Column(
                    children: [
                      Text(
                        '\u0e01\u0e32\u0e23\u0e43\u0e0a\u0e49\u0e08\u0e48\u0e32\u0e22\u0e17\u0e31\u0e49\u0e07\u0e2b\u0e21\u0e14',
                        style: TextStyle(
                          fontSize: 12,
                          color: _reportTab == 0 ? _ink : _muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        monthExpense == 0
                            ? '0.00'
                            : monthExpense.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _reportTab == 0 ? _red : _muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 2,
                        color: _reportTab == 0 ? _red : Colors.transparent,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _reportTab = 1),
                  child: Column(
                    children: [
                      Text(
                        '\u0e23\u0e32\u0e22\u0e44\u0e14\u0e49\u0e23\u0e27\u0e21',
                        style: TextStyle(
                          fontSize: 12,
                          color: _reportTab == 1 ? _ink : _muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        monthIncome == 0
                            ? '0.00'
                            : monthIncome.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _reportTab == 1 ? _blue : _muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 2,
                        color: _reportTab == 1 ? _blue : Colors.transparent,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Divider(height: 1),
          const SizedBox(height: 16),
          _buildBarChart(chartData, chartColor, maxVal),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Row(
              children: [
                _legendDot(chartColor,
                    '\u0e40\u0e14\u0e37\u0e2d\u0e19\u0e19\u0e35\u0e49'),
                const SizedBox(width: 16),
                _legendDot(_muted,
                    '\u0e04\u0e48\u0e32\u0e40\u0e09\u0e25\u0e35\u0e48\u0e22 3 \u0e40\u0e14\u0e37\u0e2d\u0e19\u0e01\u0e48\u0e2d\u0e19\u0e2b\u0e19\u0e49\u0e32'),
                const SizedBox(width: 4),
                Icon(Icons.help_outline_rounded, size: 12, color: _muted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color c, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11, color: _muted)),
      ],
    );
  }

  Widget _buildBarChart(Map<int, double> data, Color barColor, double maxVal) {
    final sortedMonths = data.keys.toList()..sort();
    final now = DateTime.now();
    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(width: 18),
          ...sortedMonths.map((m) {
            final val = data[m] ?? 0;
            final ratio = maxVal == 0 ? 0.0 : val / maxVal;
            final barH = 8.0 + ratio * 80.0;
            final isCurrentMonth = m == now.month;
            return Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isCurrentMonth && val > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        val.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Container(
                    width: 20,
                    height: val == 0 ? 4 : barH,
                    decoration: BoxDecoration(
                      color: isCurrentMonth
                          ? barColor
                          : barColor.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _monthName(m),
                    style: TextStyle(
                      fontSize: 10,
                      color: isCurrentMonth ? barColor : _muted,
                      fontWeight:
                          isCurrentMonth ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            );
          }),
          Padding(
            padding: const EdgeInsets.only(bottom: 22, left: 4, right: 10),
            child:
                Text('0', style: const TextStyle(fontSize: 10, color: _muted)),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(TransactionModel t) {
    final isIncome = t.type == TxType.income;
    final color = _categoryColor(t.category, isIncome);
    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await _deleteTransaction(t);
        return false;
      },
      background: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration:
            BoxDecoration(color: _red, borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_categoryIcon(t.category), size: 20, color: color),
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
                        fontSize: 14, fontWeight: FontWeight.w600, color: _ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_formatDate(t.date)} \u00b7 ${t.category}',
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
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
                color: _green.withOpacity(0.10), shape: BoxShape.circle),
            child:
                const Icon(Icons.receipt_long_rounded, size: 28, color: _green),
          ),
          const SizedBox(height: 12),
          const Text(
              '\u0e22\u0e31\u0e07\u0e44\u0e21\u0e48\u0e21\u0e35\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23',
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: _ink)),
          const SizedBox(height: 6),
          const Text(
            '\u0e01\u0e23\u0e2d\u0e01\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e18\u0e38\u0e23\u0e01\u0e23\u0e23\u0e21\u0e40\u0e1e\u0e37\u0e48\u0e2d\u0e14\u0e39\u0e23\u0e32\u0e22\u0e07\u0e32\u0e19',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _muted),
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
            label: const Text(
                '\u0e40\u0e1e\u0e34\u0e48\u0e21\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e41\u0e23\u0e01'),
          ),
        ],
      ),
    );
  }

  // ══ TAB 1 — รายการธุรกรรม ════════════════════════════════════════════════
  Widget _buildTransactionsTab() {
    final Map<String, List<TransactionModel>> grouped = {};
    for (final t in _filtered) {
      final key = '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(t);
    }
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Text(
                  '\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e18\u0e38\u0e23\u0e01\u0e23\u0e23\u0e21',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: _ink),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _openSearch,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2)),
                      ],
                    ),
                    child:
                        const Icon(Icons.search_rounded, size: 22, color: _ink),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Container(
            decoration: BoxDecoration(
              color: _white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2)),
              ],
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText:
                    '\u0e04\u0e49\u0e19\u0e2b\u0e32\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23...',
                hintStyle: const TextStyle(color: _muted, fontSize: 14),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: _muted, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            color: _muted, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(
            children: [
              _summaryChip('\u0e23\u0e32\u0e22\u0e08\u0e48\u0e32\u0e22',
                  _money(_expense), _red),
              const SizedBox(width: 10),
              _summaryChip('\u0e23\u0e32\u0e22\u0e23\u0e31\u0e1a',
                  _money(_income), _green),
              const SizedBox(width: 10),
              _summaryChip('\u0e04\u0e07\u0e40\u0e2b\u0e25\u0e37\u0e2d',
                  _money(_balance), _balance >= 0 ? _green : _red),
            ],
          ),
        ),
        Expanded(
          child: _filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off_rounded,
                          size: 48, color: _muted.withOpacity(0.5)),
                      const SizedBox(height: 12),
                      const Text(
                          '\u0e44\u0e21\u0e48\u0e1e\u0e1a\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e17\u0e35\u0e48\u0e04\u0e49\u0e19\u0e2b\u0e32',
                          style: TextStyle(color: _muted, fontSize: 14)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount: sortedKeys.length,
                  itemBuilder: (_, sectionIndex) {
                    final key = sortedKeys[sectionIndex];
                    final items = grouped[key]!;
                    final parts = key.split('-');
                    final year = int.parse(parts[0]);
                    final month = int.parse(parts[1]);
                    final totalExpense = items
                        .where((t) => t.type == TxType.expense)
                        .fold(0.0, (s, t) => s + t.amount);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMonthHeader(year, month, totalExpense, items),
                        ...items.map(_buildTile),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _summaryChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w500, color: color)),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthHeader(
      int year, int month, double totalExpense, List<TransactionModel> items) {
    const fullMonths = [
      '',
      '\u0e21\u0e01\u0e23\u0e32\u0e04\u0e21',
      '\u0e01\u0e38\u0e21\u0e20\u0e32\u0e1e\u0e31\u0e19\u0e18\u0e4c',
      '\u0e21\u0e35\u0e19\u0e32\u0e04\u0e21',
      '\u0e40\u0e21\u0e29\u0e32\u0e22\u0e19',
      '\u0e1e\u0e24\u0e29\u0e20\u0e32\u0e04\u0e21',
      '\u0e21\u0e34\u0e16\u0e38\u0e19\u0e32\u0e22\u0e19',
      '\u0e01\u0e23\u0e01\u0e0e\u0e32\u0e04\u0e21',
      '\u0e2a\u0e34\u0e07\u0e2b\u0e32\u0e04\u0e21',
      '\u0e01\u0e31\u0e19\u0e22\u0e32\u0e22\u0e19',
      '\u0e15\u0e38\u0e25\u0e32\u0e04\u0e21',
      '\u0e1e\u0e24\u0e28\u0e08\u0e34\u0e01\u0e32\u0e22\u0e19',
      '\u0e18\u0e31\u0e19\u0e27\u0e32\u0e04\u0e21',
    ];
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${fullMonths[month]} ${year + 543}',
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: _ink),
              ),
              Text('${items.length} \u0e23\u0e32\u0e22\u0e01\u0e32\u0e23',
                  style: const TextStyle(fontSize: 11, color: _muted)),
            ],
          ),
          const Spacer(),
          Text(
            '\u0e04\u0e48\u0e32\u0e43\u0e0a\u0e49\u0e08\u0e48\u0e32\u0e22 ${_money(totalExpense)}',
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: _red),
          ),
        ],
      ),
    );
  }

  // ══ TAB 2 — งบประมาณ ════════════════════════════════════════════════════
  Widget _buildBudgetTab() {
    final categories = kDefaultCategories;
    final now = DateTime.now();

    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(
              children: [
                const Text(
                  '\u0e07\u0e1a\u0e1b\u0e23\u0e30\u0e21\u0e32\u0e13',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: _ink),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '\u0e40\u0e14\u0e37\u0e2d\u0e19\u0e19\u0e35\u0e49',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _green),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_greenDark, _green],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _green.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                            '\u0e23\u0e32\u0e22\u0e08\u0e48\u0e32\u0e22\u0e40\u0e14\u0e37\u0e2d\u0e19\u0e19\u0e35\u0e49',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13)),
                        Text(
                            '\u0e07\u0e1a\u0e1b\u0e23\u0e30\u0e21\u0e32\u0e13\u0e23\u0e27\u0e21',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _money(_transactions
                              .where((t) =>
                                  t.type == TxType.expense &&
                                  t.date.month == now.month)
                              .fold(0.0, (s, t) => s + t.amount)),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          '\u0e44\u0e21\u0e48\u0e08\u0e33\u0e01\u0e31\u0e14',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: 0.4,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                  '\u0e2b\u0e21\u0e27\u0e14\u0e2b\u0e21\u0e39\u0e48\u0e01\u0e32\u0e23\u0e43\u0e0a\u0e49\u0e08\u0e48\u0e32\u0e22',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
              const SizedBox(height: 12),
              ...categories.map((cat) {
                final spent = _transactions
                    .where((t) =>
                        t.type == TxType.expense &&
                        t.category == cat &&
                        t.date.month == now.month)
                    .fold(0.0, (s, t) => s + t.amount);
                final icon = _categoryIcon(cat);
                final color = _categoryColor(cat, false);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, size: 18, color: color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(cat,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _ink)),
                                Text(_money(spent),
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: spent > 0 ? _red : _muted)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: spent == 0 ? 0 : 0.4,
                                backgroundColor: color.withOpacity(0.1),
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(color),
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ══ TAB 3 — บัญชีผู้ใช้ ════════════════════════════════════════════════
  Widget _buildProfileTab() {
    final initial =
        widget.user.name.isEmpty ? 'U' : widget.user.name[0].toUpperCase();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_greenDark, _green],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Text(
                      initial,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 32),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.user.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.user.email,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              _profileStat('\u0e23\u0e32\u0e22\u0e23\u0e31\u0e1a',
                  _money(_income), _green),
              _profileStat('\u0e23\u0e32\u0e22\u0e08\u0e48\u0e32\u0e22',
                  _money(_expense), _red),
              _profileStat('\u0e04\u0e07\u0e40\u0e2b\u0e25\u0e37\u0e2d',
                  _money(_balance), _balance >= 0 ? _green : _red),
            ],
          ),
        ),
        _profileMenuItem(
            icon: Icons.person_outline_rounded,
            label:
                '\u0e02\u0e49\u0e2d\u0e21\u0e39\u0e25\u0e2a\u0e48\u0e27\u0e19\u0e15\u0e31\u0e27',
            onTap: () {}),
        _profileMenuItem(
            icon: Icons.notifications_outlined,
            label:
                '\u0e01\u0e32\u0e23\u0e41\u0e08\u0e49\u0e07\u0e40\u0e15\u0e37\u0e2d\u0e19',
            badge: _unreadCount,
            onTap: _openNotifications),
        _profileMenuItem(
            icon: Icons.security_rounded,
            label:
                '\u0e04\u0e27\u0e32\u0e21\u0e1b\u0e25\u0e2d\u0e14\u0e20\u0e31\u0e22',
            onTap: () {}),
        _profileMenuItem(
            icon: Icons.color_lens_outlined,
            label: '\u0e18\u0e35\u0e21',
            onTap: () {}),
        _profileMenuItem(
            icon: Icons.info_outline_rounded,
            label:
                '\u0e40\u0e01\u0e35\u0e48\u0e22\u0e27\u0e01\u0e31\u0e1a\u0e41\u0e2d\u0e1b',
            subtitle: 'v1.0.0',
            onTap: () {}),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ElevatedButton.icon(
            onPressed: _logout,
            style: ElevatedButton.styleFrom(
              backgroundColor: _red.withOpacity(0.1),
              foregroundColor: _red,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text(
                '\u0e2d\u0e2d\u0e01\u0e08\u0e32\u0e01\u0e23\u0e30\u0e1a\u0e1a',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _profileStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: color),
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10, color: _muted)),
          ],
        ),
      ),
    );
  }

  Widget _profileMenuItem({
    required IconData icon,
    required String label,
    String? subtitle,
    int badge = 0,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: _green),
        ),
        title: Text(label,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600, color: _ink)),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: const TextStyle(fontSize: 11, color: _muted))
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badge',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700),
                ),
              ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Notification Bottom Sheet
// ══════════════════════════════════════════════════════════════════════════════
class _NotificationSheet extends StatefulWidget {
  final List<_Notif> notifs;
  final VoidCallback onMarkAll;
  const _NotificationSheet({required this.notifs, required this.onMarkAll});

  @override
  State<_NotificationSheet> createState() => _NotificationSheetState();
}

class _NotificationSheetState extends State<_NotificationSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
            child: Row(
              children: [
                const Text(
                    '\u0e01\u0e32\u0e23\u0e41\u0e08\u0e49\u0e07\u0e40\u0e15\u0e37\u0e2d\u0e19',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _ink)),
                const Spacer(),
                TextButton(
                  onPressed: widget.onMarkAll,
                  child: const Text(
                      '\u0e2d\u0e48\u0e32\u0e19\u0e17\u0e31\u0e49\u0e07\u0e2b\u0e21\u0e14',
                      style: TextStyle(color: _green, fontSize: 13)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              shrinkWrap: true,
              itemCount: widget.notifs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final n = widget.notifs[i];
                return GestureDetector(
                  onTap: () => setState(() => n.read = true),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: n.read ? _white : n.color.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: n.read
                              ? Colors.grey.shade100
                              : n.color.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: n.color.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(n.icon, size: 20, color: n.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(n.title,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: n.read
                                              ? FontWeight.w500
                                              : FontWeight.w700,
                                          color: _ink,
                                        )),
                                  ),
                                  if (!n.read)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                          color: n.color,
                                          shape: BoxShape.circle),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(n.body,
                                  style: const TextStyle(
                                      fontSize: 11.5, color: _muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Search Delegate
// ══════════════════════════════════════════════════════════════════════════════
class _TxSearchDelegate extends SearchDelegate<void> {
  final List<TransactionModel> transactions;
  final String Function(double) money;
  final String Function(DateTime) formatDate;
  final IconData Function(String) categoryIcon;

  _TxSearchDelegate(
      this.transactions, this.money, this.formatDate, this.categoryIcon);

  @override
  String get searchFieldLabel =>
      '\u0e04\u0e49\u0e19\u0e2b\u0e32\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: _white,
        foregroundColor: _ink,
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: _muted),
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear_rounded),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildList();

  @override
  Widget buildSuggestions(BuildContext context) => _buildList();

  Widget _buildList() {
    final q = query.toLowerCase();
    final results = q.isEmpty
        ? transactions
        : transactions
            .where((t) =>
                t.desc.toLowerCase().contains(q) ||
                t.category.toLowerCase().contains(q))
            .toList();

    if (results.isEmpty) {
      return const Center(
        child: Text(
            '\u0e44\u0e21\u0e48\u0e1e\u0e1a\u0e23\u0e32\u0e22\u0e01\u0e32\u0e23\u0e17\u0e35\u0e48\u0e04\u0e49\u0e19\u0e2b\u0e32',
            style: TextStyle(color: _muted, fontSize: 14)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: results.length,
      itemBuilder: (_, i) {
        final t = results[i];
        final isIncome = t.type == TxType.income;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: (isIncome ? _green : _orange).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(categoryIcon(t.category),
                    size: 18, color: isIncome ? _green : _orange),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.desc,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _ink)),
                    Text('${formatDate(t.date)} \u00b7 ${t.category}',
                        style: const TextStyle(fontSize: 11, color: _muted)),
                  ],
                ),
              ),
              Text(
                '${isIncome ? '+' : '-'}${money(t.amount)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isIncome ? _green : _red,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
