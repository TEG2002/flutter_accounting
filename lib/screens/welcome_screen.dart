import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// หน้าที่ 1: WELCOME — หน้าต้อนรับก่อนเข้าสู่ระบบ
/// ปรับให้ responsive: ใช้งานได้ทั้งมือถือ (แนวตั้ง/แนวนอน) และเว็บ/เดสก์ท็อปจอกว้าง
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const routeName = '/welcome';

  void _goLogin(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _goRegister(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const RegisterScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            // เบรกพอยต์: < 600 มือถือ, 600-899 แท็บเล็ต, >= 900 เดสก์ท็อป/เว็บจอกว้าง
            final isMobile = width < 600;
            final isWide = width >= 900;

            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  // จำกัดความกว้างเนื้อหาบนจอใหญ่มาก ให้อ่านง่ายเหมือนเว็บทั่วไป
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TopBar(isMobile: isMobile),
                      _Hero(isWide: isWide, isMobile: isMobile),
                      _FeatureSection(isWide: isWide, isMobile: isMobile),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// ---------- Topbar ----------
/// ใช้ Wrap แทน Row ตรงๆ สำหรับกลุ่มปุ่ม เพื่อไม่ให้เกิด RenderFlex overflow
/// ไม่ว่าหน้าจอจะแคบแค่ไหน (ปุ่มจะขึ้นบรรทัดใหม่แทนการล้นขอบจอ)
class _TopBar extends StatelessWidget {
  final bool isMobile;
  const _TopBar({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 24, vertical: isMobile ? 14 : 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.rule)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BrandLogo(compact: isMobile),
          const SizedBox(width: 12),
          Flexible(
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: isMobile ? 8 : 10,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  style: isMobile
                      ? OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          textStyle: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        )
                      : null,
                  onPressed: () {
                    final ctx = context;
                    Navigator.of(ctx).push(MaterialPageRoute(
                        builder: (_) => const RegisterScreen()));
                  },
                  child: const Text('สมัครสมาชิก'),
                ),
                ElevatedButton(
                  style: isMobile
                      ? ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          textStyle: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        )
                      : null,
                  onPressed: () {
                    final ctx = context;
                    Navigator.of(ctx).push(
                        MaterialPageRoute(builder: (_) => const LoginScreen()));
                  },
                  child: const Text('เข้าสู่ระบบ'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------- Hero ----------
/// จอกว้าง (เดสก์ท็อป/เว็บ): แบ่งเป็น 2 คอลัมน์ ข้อความซ้าย + การ์ดตัวอย่างขวา
/// จอแคบ (มือถือ): เรียงคอลัมน์เดียว ไม่มีการ์ดตัวอย่าง (ประหยัดพื้นที่)
class _Hero extends StatelessWidget {
  final bool isWide;
  final bool isMobile;
  const _Hero({required this.isWide, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'บันทึกทุกบาท ทุกสตางค์',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            letterSpacing: 3,
            color: AppColors.brass,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'จดบัญชีให้เป็นระเบียบ\nเหมือนเล่มบัญชีจริง',
          style: TextStyle(
            fontSize: isMobile ? 28 : (isWide ? 40 : 34),
            height: 1.15,
            fontWeight: FontWeight.w700,
            color: AppColors.greenDeep,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'บันทึกรายรับ-รายจ่ายของคุณอย่างเป็นระบบ ดูยอดคงเหลือได้ทันที '
          'และเชื่อมต่อกับ API ของคุณเองได้อย่างยืดหยุ่น',
          style: TextStyle(fontSize: 16, height: 1.7, color: Color(0xFF4A4536)),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brass,
              ),
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: const Text('เริ่มสมัครใช้งาน'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: const Text(
                'มีบัญชีอยู่แล้ว →',
                style: TextStyle(
                    color: AppColors.ink, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );

    final padding = EdgeInsets.fromLTRB(
      isMobile ? 20 : 24,
      isMobile ? 36 : 56,
      isMobile ? 20 : 24,
      isMobile ? 28 : 40,
    );

    if (!isWide) {
      // มือถือ/แท็บเล็ต: คอลัมน์เดียว
      return Padding(padding: padding, child: content);
    }

    // เดสก์ท็อป/เว็บ: 2 คอลัมน์ — ข้อความซ้าย, การ์ดตัวอย่างขวา
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 6, child: content),
          const SizedBox(width: 48),
          const Expanded(flex: 5, child: _HeroPreviewCard()),
        ],
      ),
    );
  }
}

/// การ์ดตัวอย่างสไตล์ "สรุปยอดบัญชี" ประดับหน้า Welcome บนจอกว้าง
/// (ไม่มีข้อมูลจริง — เป็นภาพประกอบเพื่อความสวยงามเท่านั้น)
class _HeroPreviewCard extends StatelessWidget {
  const _HeroPreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(6),
        border:
            const Border(left: BorderSide(color: AppColors.brass, width: 6)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 36,
              offset: const Offset(0, 16)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text(
            'ตัวอย่างสรุปยอด',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              letterSpacing: 1.4,
              color: AppColors.textFaint,
            ),
          ),
          SizedBox(height: 18),
          _PreviewRow(
              label: 'ยอดคงเหลือ',
              value: '฿24,850.00',
              color: AppColors.greenDeep),
          SizedBox(height: 14),
          Divider(color: AppColors.ruleSoft, height: 1),
          SizedBox(height: 14),
          _PreviewRow(
              label: 'รายรับรวม', value: '฿38,200.00', color: AppColors.credit),
          SizedBox(height: 14),
          _PreviewRow(
              label: 'รายจ่ายรวม', value: '฿13,350.00', color: AppColors.debit),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _PreviewRow(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted)),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// ---------- Feature / ledger lines ----------
/// จอกว้าง: จัดเป็น 3 คอลัมน์เคียงข้างกัน
/// จอแคบ: เรียงเป็นแถวยาวแบบเดิม
class _FeatureSection extends StatelessWidget {
  final bool isWide;
  final bool isMobile;
  const _FeatureSection({required this.isWide, required this.isMobile});

  static const _items = [
    _FeatureData(
      number: '01',
      title: 'บันทึกรายรับ-รายจ่าย',
      desc: 'เพิ่มรายการได้ง่าย พร้อมหมวดหมู่และวันที่',
    ),
    _FeatureData(
      number: '02',
      title: 'สรุปยอดคงเหลือทันที',
      desc: 'เห็นยอดรวมรายรับ รายจ่าย และยอดคงเหลือแบบเรียลไทม์',
    ),
    _FeatureData(
      number: '03',
      title: 'เชื่อมต่อ API ได้เอง',
      desc: 'พร้อมสลับจากข้อมูลจำลองไปยัง backend จริงของคุณ',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          isMobile ? 20 : 24, 0, isMobile ? 20 : 24, isMobile ? 32 : 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(color: AppColors.rule, height: 1),
          if (isWide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < _items.length; i++) ...[
                    if (i > 0)
                      const VerticalDivider(color: AppColors.rule, width: 1),
                    Expanded(
                        child:
                            _LedgerLineItem(data: _items[i], vertical: true)),
                  ],
                ],
              ),
            )
          else
            for (final item in _items)
              _LedgerLineItem(data: item, vertical: false),
        ],
      ),
    );
  }
}

class _FeatureData {
  final String number;
  final String title;
  final String desc;
  const _FeatureData(
      {required this.number, required this.title, required this.desc});
}

class _LedgerLineItem extends StatelessWidget {
  final _FeatureData data;
  final bool vertical;
  const _LedgerLineItem({required this.data, required this.vertical});

  @override
  Widget build(BuildContext context) {
    final numberAndTitle = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: vertical ? MainAxisSize.min : MainAxisSize.max,
      children: [
        SizedBox(
          width: 40,
          child: Text(
            data.number,
            style: const TextStyle(
                fontFamily: 'monospace', fontSize: 13, color: AppColors.brass),
          ),
        ),
        const SizedBox(width: 10),
        if (!vertical)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(data.desc,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.textMuted, height: 1.6)),
              ],
            ),
          ),
      ],
    );

    if (vertical) {
      // เลย์เอาต์แนวตั้งสำหรับคอลัมน์บนจอกว้าง: เลขบนหัว ตามด้วยหัวข้อ+คำอธิบาย
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              data.number,
              style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: AppColors.brass),
            ),
            const SizedBox(height: 10),
            Text(data.title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(data.desc,
                style: const TextStyle(
                    fontSize: 14, color: AppColors.textMuted, height: 1.6)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.rule)),
      ),
      child: numberAndTitle,
    );
  }
}
