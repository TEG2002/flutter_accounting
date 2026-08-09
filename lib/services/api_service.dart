import '../models/transaction_model.dart';
import '../models/user_model.dart';

/// =========================================================================
/// API SERVICE (MOCK)
/// -------------------------------------------------------------------------
/// ตอนนี้ทำงานด้วยข้อมูลจำลองในหน่วยความจำ (mock) เหมือนใน HTML ต้นฉบับ
/// เพื่อให้ทดสอบ UI ได้ทันทีโดยไม่ต้องมี backend จริง
///
/// เมื่อพร้อมเชื่อมกับ API จริง ให้:
///   1. เพิ่ม package `http` ใน pubspec.yaml
///   2. แก้ไขแต่ละ method ด้านล่างให้เรียก http.post / http.get ไปยัง
///      endpoint จริงของคุณแทน (ดูตัวอย่าง TODO ในแต่ละ method)
///
/// โครงสร้าง endpoint ที่แนะนำ (ตรงกับต้นฉบับ):
///   POST   /auth/register   { name, email, password }        -> { token, user }
///   POST   /auth/login      { email, password }               -> { token, user }
///   GET    /transactions    (header: Authorization: Bearer)   -> [ {...}, ... ]
///   POST   /transactions    { date, desc, category, type, amount } -> { id, ... }
///   DELETE /transactions/:id                                  -> { success: true }
/// =========================================================================
class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  ApiService._internal();
  static final ApiService instance = ApiService._internal();

  // ignore: unused_field
  static const String _apiBaseUrl = 'https://your-api.com/api'; // TODO: เปลี่ยนเป็น URL จริง

  // mock in-memory store (ข้อมูลจะหายเมื่อรีสตาร์ทแอป — ใช้สำหรับทดสอบ UI เท่านั้น)
  final List<Map<String, String>> _mockUsers = []; // {name, email, password}
  final List<TransactionModel> _mockTransactions = [];

  int _txCounter = 0;

  Future<void> _delay([int ms = 300]) =>
      Future.delayed(Duration(milliseconds: ms));

  /// สมัครสมาชิก
  Future<({String token, UserModel user})> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _delay(400);
    // TODO (API จริง): final res = await http.post(Uri.parse('$_apiBaseUrl/auth/register'), body: {...});
    final exists = _mockUsers.any((u) => u['email'] == email);
    if (exists) throw ApiException('อีเมลนี้ถูกใช้งานแล้ว');
    _mockUsers.add({'name': name, 'email': email, 'password': password});
    final user = UserModel(name: name, email: email);
    return (token: 'mock-token-${DateTime.now().millisecondsSinceEpoch}', user: user);
  }

  /// เข้าสู่ระบบ
  Future<({String token, UserModel user})> login({
    required String email,
    required String password,
  }) async {
    await _delay(400);
    // TODO (API จริง): final res = await http.post(Uri.parse('$_apiBaseUrl/auth/login'), body: {...});
    final match = _mockUsers.where(
      (u) => u['email'] == email && u['password'] == password,
    );
    if (match.isEmpty) throw ApiException('อีเมลหรือรหัสผ่านไม่ถูกต้อง');
    final u = match.first;
    final user = UserModel(name: u['name']!, email: u['email']!);
    return (token: 'mock-token-${DateTime.now().millisecondsSinceEpoch}', user: user);
  }

  /// ดึงรายการบัญชีของผู้ใช้ (เรียงใหม่ล่าสุดก่อน)
  Future<List<TransactionModel>> getTransactions(String userEmail) async {
    await _delay(250);
    // TODO (API จริง): final res = await http.get(Uri.parse('$_apiBaseUrl/transactions'), headers: {...});
    final list = _mockTransactions.where((t) => t.userEmail == userEmail).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// เพิ่มรายการบัญชีใหม่
  Future<TransactionModel> addTransaction({
    required String userEmail,
    required DateTime date,
    required String desc,
    required String category,
    required TxType type,
    required double amount,
  }) async {
    await _delay(300);
    // TODO (API จริง): final res = await http.post(Uri.parse('$_apiBaseUrl/transactions'), body: {...});
    _txCounter++;
    final tx = TransactionModel(
      id: 'tx-${DateTime.now().millisecondsSinceEpoch}-$_txCounter',
      userEmail: userEmail,
      date: date,
      desc: desc,
      category: category,
      type: type,
      amount: amount,
    );
    _mockTransactions.add(tx);
    return tx;
  }

  /// ลบรายการบัญชี
  Future<void> deleteTransaction(String id) async {
    await _delay(250);
    // TODO (API จริง): await http.delete(Uri.parse('$_apiBaseUrl/transactions/$id'));
    _mockTransactions.removeWhere((t) => t.id == id);
  }
}
