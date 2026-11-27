import 'package:flutter/material.dart';

void main() => runApp(const VyroApp());

const Color bg = Color(0xFF080812);
const Color panel = Color(0xFF151326);
const Color purple = Color(0xFFB026FF);
const Color cyan = Color(0xFF00E5FF);
const Color pink = Color(0xFFFF24D6);

class VyroApp extends StatelessWidget {
  const VyroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VYRO',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: purple,
          secondary: cyan,
          surface: panel,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;
  final pages = const [
    FeedPage(),
    DiscoverPage(),
    ChallengesPage(),
    InboxPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selected, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0D0C19),
          border: Border(top: BorderSide(color: purple.withOpacity(.28))),
          boxShadow: [BoxShadow(color: purple.withOpacity(.10), blurRadius: 18)],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _nav(Icons.play_circle_outline, 'الرئيسية', 0),
              _nav(Icons.explore_outlined, 'اكتشف', 1),
              GestureDetector(
                onTap: () => _showCreate(context),
                child: Container(
                  margin: const EdgeInsets.only(top: 7, bottom: 5),
                  width: 48, height: 43,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [purple, cyan]),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: purple.withOpacity(.45), blurRadius: 15)],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 30),
                ),
              ),
              _nav(Icons.emoji_events_outlined, 'التحديات', 2),
              _nav(Icons.person_outline, 'حسابي', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nav(IconData icon, String label, int index) {
    final active = selected == index;
    return InkWell(
      onTap: () => setState(() => selected = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: active ? cyan : Colors.white54, size: 23),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 10, color: active ? cyan : Colors.white54)),
        ]),
      ),
    );
  }

  void _showCreate(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(5))),
          const SizedBox(height: 20),
          const Text('ابدأ إبداعك على VYRO', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          _actionTile(Icons.video_library_outlined, 'رفع مقطع', 'شارك فيديو من جهازك'),
          _actionTile(Icons.bolt, 'ابدأ تحدياً', 'أنشئ تحدياً للمجتمع'),
          _actionTile(Icons.auto_awesome, 'قصة تفاعلية', 'خلّي المشاهد يختار النهاية'),
          const SizedBox(height: 8),
        ]),
      )),
    );
  }

  Widget _actionTile(IconData icon, String title, String subtitle) => ListTile(
    leading: Icon(icon, color: cyan),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54)),
    onTap: () => Navigator.pop(context),
  );
}

class FeedPage extends StatelessWidget {
  const FeedPage({super.key});
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
    Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF211044), Color(0xFF090914), Color(0xFF101B32)]),
      ),
      child: CustomPaint(painter: GlowPainter()),
    ),
    SafeArea(child: Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(children: [
          const Text('VYR', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const Text('O', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: cyan, letterSpacing: 2)),
          const Spacer(),
          _topTab('لك', true), const SizedBox(width: 18), _topTab('متابعة', false),
          const SizedBox(width: 15), const Icon(Icons.search, color: Colors.white, size: 25),
        ]),
      ),
      const Spacer(),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 22),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(.30),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cyan.withOpacity(.35)),
          boxShadow: [BoxShadow(color: purple.withOpacity(.20), blurRadius: 25)],
        ),
        child: Column(children: [
          const Icon(Icons.play_circle_fill, size: 76, color: cyan),
          const SizedBox(height: 12),
          const Text('مساحة الفيديو بانتظار إبداعك', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('هنا تظهر المقاطع القصيرة بعد ربط التطبيق بمصدر الفيديوهات.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5)),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [purple, Color(0xFF6428FF)]), borderRadius: BorderRadius.circular(30)),
            child: const Text('اكتشف عالم VYRO', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
      const Spacer(),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
        child: Row(children: [
          const CircleAvatar(backgroundColor: purple, child: Icon(Icons.person, color: Colors.white)),
          const SizedBox(width: 10),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('@vyro_creator', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('أول خطوة بعالمك الجديد ✨', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
          _sideAction(Icons.favorite_border, '0'),
          _sideAction(Icons.mode_comment_outlined, '0'),
          _sideAction(Icons.share_outlined, ''),
        ]),
      ),
    ])),
  ]);
}

Widget _topTab(String text, bool active) => Column(children: [
  Text(text, style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.white : Colors.white60)),
  const SizedBox(height: 5),
  if (active) Container(width: 22, height: 3, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(5))),
]);

Widget _sideAction(IconData icon, String count) => Padding(
  padding: const EdgeInsets.only(left: 15),
  child: Column(children: [Icon(icon, size: 23), if (count.isNotEmpty) Text(count, style: const TextStyle(fontSize: 11))]),
);

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'اكتشف VYRO',
    subtitle: 'مساحات جديدة، أفكار ومقاطع تستحق المشاهدة',
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SearchBox(),
      const SizedBox(height: 22),
      const Text('التصنيفات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Wrap(spacing: 9, runSpacing: 9, children: [
        'ترند', 'ضحك', 'موسيقى', 'ألعاب', 'رياضة', 'تعليم', 'تقنية', 'فن'
      ].map((e) => NeonChip(label: e)).toList()),
      const SizedBox(height: 26),
      const Text('مساحات VYRO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const FeatureCard(icon: Icons.bolt, title: 'VYRO Pulse', desc: 'اكتشف محتوى يناسب مزاجك', color: cyan),
      const FeatureCard(icon: Icons.account_tree_outlined, title: 'Story Path', desc: 'قصص تفاعلية تختار مسارها', color: purple),
      const FeatureCard(icon: Icons.auto_awesome, title: 'Remix', desc: 'رد على المقاطع بإبداعك', color: pink),
    ]),
  );
}

class ChallengesPage extends StatelessWidget {
  const ChallengesPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'ساحة التحديات',
    subtitle: 'شارك، ابتكر، وخلي بصمتك',
    child: Column(children: const [
      SizedBox(height: 8),
      FeatureCard(icon: Icons.emoji_events, title: 'تحدي الإبداع', desc: 'شارك بمقطع من صنعك ونافس المجتمع', color: Color(0xFFFFD54F)),
      FeatureCard(icon: Icons.music_note, title: 'تحدي الإيقاع', desc: 'حوّل إيقاعاً إلى فكرة فيديو', color: pink),
      FeatureCard(icon: Icons.movie_creation_outlined, title: 'تحدي القصة', desc: 'ابدأ قصة ودع الآخرين يكملونها', color: cyan),
    ]),
  );
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});
  @override
  Widget build(BuildContext context) => const PageFrame(
    title: 'الإشعارات',
    subtitle: 'كل جديد يخص نشاطك يظهر هنا',
    child: EmptyState(icon: Icons.notifications_none, title: 'ماكو إشعارات حالياً', desc: 'راح توصلك التفاعلات والتنبيهات هنا بعد تفعيل الحسابات.'),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'ملفي الشخصي',
    subtitle: 'مساحتك حتى تعرض إبداعك',
    child: Column(children: [
      const SizedBox(height: 15),
      Container(
        padding: const EdgeInsets.all(3),
        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [purple, cyan, pink])),
        child: const CircleAvatar(radius: 48, backgroundColor: panel, child: Icon(Icons.person, size: 48, color: Colors.white)),
      ),
      const SizedBox(height: 12),
      const Text('مستخدم VYRO', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      const Text('@your_username', style: TextStyle(color: Colors.white54)),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: const [
        StatBox(value: '0', label: 'المقاطع'),
        StatBox(value: '0', label: 'المتابعون'),
        StatBox(value: '0', label: 'الإعجابات'),
      ]),
      const SizedBox(height: 25),
      const EmptyState(icon: Icons.video_collection_outlined, title: 'ما نشرت أي مقطع بعد', desc: 'أول فيديو إلك راح يكون بداية رحلتك على VYRO.'),
    ]),
  );
}

class PageFrame extends StatelessWidget {
  final String title, subtitle;
  final Widget child;
  const PageFrame({super.key, required this.title, required this.subtitle, required this.child});
  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
    const SizedBox(height: 10),
    Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
    const SizedBox(height: 6),
    Text(subtitle, style: const TextStyle(color: Colors.white60)),
    const SizedBox(height: 22),
    child,
  ]));
}

class SearchBox extends StatelessWidget {
  const SearchBox({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: cyan.withOpacity(.3))),
    child: const TextField(decoration: InputDecoration(border: InputBorder.none, hintText: 'ابحث عن مقاطع أو مبدعين...', prefixIcon: Icon(Icons.search, color: cyan))),
  );
}

class NeonChip extends StatelessWidget {
  final String label;
  const NeonChip({super.key, required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(25), border: Border.all(color: purple.withOpacity(.55))),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
  );
}

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title, desc;
  final Color color;
  const FeatureCard({super.key, required this.icon, required this.title, required this.desc, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: color.withOpacity(.4)),
      boxShadow: [BoxShadow(color: color.withOpacity(.08), blurRadius: 16)]),
    child: Row(children: [
      Container(width: 48, height: 48, decoration: BoxDecoration(color: color.withOpacity(.13), borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: color, size: 26)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 4),
        Text(desc, style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ])),
      Icon(Icons.arrow_forward_ios, color: color, size: 15),
    ]),
  );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, desc;
  const EmptyState({super.key, required this.icon, required this.title, required this.desc});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity, padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: purple.withOpacity(.25))),
    child: Column(children: [
      Icon(icon, color: cyan, size: 42),
      const SizedBox(height: 10),
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 6),
      Text(desc, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, height: 1.5)),
    ]),
  );
}

class StatBox extends StatelessWidget {
  final String value, label;
  const StatBox({super.key, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cyan)),
    Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
  ]);
}

class GlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..shader = RadialGradient(colors: [purple.withOpacity(.22), Colors.transparent]).createShader(
      Rect.fromCircle(center: Offset(size.width * .18, size.height * .2), radius: size.width * .7));
    canvas.drawRect(Offset.zero & size, p);
    final p2 = Paint()..shader = RadialGradient(colors: [cyan.withOpacity(.13), Colors.transparent]).createShader(
      Rect.fromCircle(center: Offset(size.width * .9, size.height * .75), radius: size.width * .6));
    canvas.drawRect(Offset.zero & size, p2);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}