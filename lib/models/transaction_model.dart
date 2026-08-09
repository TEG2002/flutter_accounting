enum TxType { income, expense }

class TransactionModel {
  final String id;
  final String userEmail;
  final DateTime date;
  final String desc;
  final String category;
  final TxType type;
  final double amount;

  const TransactionModel({
    required this.id,
    required this.userEmail,
    required this.date,
    required this.desc,
    required this.category,
    required this.type,
    required this.amount,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      userEmail: json['userEmail'] as String,
      date: DateTime.parse(json['date'] as String),
      desc: json['desc'] as String,
      category: json['category'] as String,
      type: json['type'] == 'income' ? TxType.income : TxType.expense,
      amount: (json['amount'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userEmail': userEmail,
        'date': date.toIso8601String(),
        'desc': desc,
        'category': category,
        'type': type == TxType.income ? 'income' : 'expense',
        'amount': amount,
      };
}

/// หมวดหมู่ตั้งต้น — ตรงกับ <select id="tx-category"> ในไฟล์ HTML เดิม
const List<String> kDefaultCategories = [
  'เงินเดือน',
  'อาหาร',
  'เดินทาง',
  'ที่พัก',
  'ช้อปปิ้ง',
  'บันเทิง',
  'สุขภาพ',
  'อื่นๆ',
];
