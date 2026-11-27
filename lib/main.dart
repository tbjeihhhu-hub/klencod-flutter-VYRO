import 'dart:ui';
import 'package:flutter/material.dart';

const Color ink = Color(0xFF070812);
const Color purple = Color(0xFF9B45FF);
const Color cyan = Color(0xFF19D9FF);

void main() => runApp(const VyroApp());

class VyroApp extends StatelessWidget {
  const VyroApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'VYRO',
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: Brightness.dark),
      textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Roboto'),
    ),
    home: const VyroHome(),
  );
}

class VyroHome extends StatefulWidget {
  const VyroHome({super.key});
  @override
  State<VyroHome> createState() => _VyroHomeState();
}

class _VyroHomeState extends State<VyroHome> {
  int tab = 0;
  final Set<int> liked = {};
  final List<String> creators = ['Luna Vibes', 'Zaid Creates', 'Mira Motion'];
  final List<String> captions = [
    'Chasing the colors of the night ✨ #vibes #vyro',
    'One small idea. A whole new world. 🚀 #create',
    'Make every second count 🌊 #cinematic',
  ];
  void toast(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF242238)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(children: [
        const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
          gradient: RadialGradient(center: Alignment(-.8, -.9), radius: 1.2,
            colors: [Color(0x332E1161), ink, ink]),
        ))),
        SafeArea(child: IndexedStack(index: tab, children: [
          _feed(), _discover(), _inbox(), _profile(),
        ])),
      ]),
      bottomNavigationBar: SafeArea(top: false, child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: ClipRRect(borderRadius: BorderRadius.circular(28), child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(height: 68, decoration: BoxDecoration(
            color: const Color(0xCC151522),
            border: Border.all(color: Colors.white.withOpacity(.13)),
            borderRadius: BorderRadius.circular(28)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _nav(Icons.play_circle_outline, 'Feed', 0),
              _nav(Icons.explore_outlined, 'Discover', 1),
              GestureDetector(onTap: _upload, child: Container(width: 48, height: 42,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(colors: [purple, cyan]),
                  boxShadow: [BoxShadow(color: purple.withOpacity(.4), blurRadius: 16)]),
                child: const Icon(Icons.add, size: 29, color: Colors.white))),
              _nav(Icons.chat_bubble_outline, 'Inbox', 2),
              _nav(Icons.person_outline, 'Profile', 3),
            ]),
          ),
        )),
      )),
    );
  }

  Widget _nav(IconData icon, String label, int index) => InkWell(
    onTap: () => setState(() => tab = index),
    child: SizedBox(width: 54, child: Column(mainAxisAlignment: MainAxisAlignment.center,
      children: [Icon(icon, size: 22, color: tab == index ? cyan : Colors.white60),
        const SizedBox(height: 4), Text(label, style: TextStyle(fontSize: 10,
          color: tab == index ? Colors.white : Colors.white54))]),
    ),
  );

  Widget _feed() => Column(children: [
    Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 10), child: Row(children: [
      const Text('VYRO', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900,
        letterSpacing: 3, color: Colors.white)),
      const SizedBox(width: 7), const Icon(Icons.bolt, color: cyan, size: 20),
      const Spacer(),
      _glassIcon(Icons.search, () => setState(() => tab = 1)),
      const SizedBox(width: 10), _glassIcon(Icons.notifications_none, () => toast('You are all caught up!')),
    ])),
    SizedBox(height: 76, child: ListView(scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15), children: [
        _story('Your story', true, 0), _story('Luna', false, 1),
        _story('Zaid', false, 2), _story('Mira', false, 3), _story('Nova', false, 4),
      ])),
    Expanded(child: PageView.builder(itemCount: 3, scrollDirection: Axis.vertical,
      itemBuilder: (context, index) => _videoCard(index))),
  ]);

  Widget _story(String name, bool own, int i) => GestureDetector(
    onTap: () => toast(own ? 'Create your story' : '$name story'),
    child: Container(width: 62, margin: const EdgeInsets.only(right: 12),
      child: Column(children: [Container(width: 49, height: 49, padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors:
          own ? [Colors.white24, Colors.white24] : [purple, cyan])),
        child: Container(decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF242137)),
          child: Center(child: own ? const Icon(Icons.add, color: Colors.white) : Text(name[0],
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19))))),
        const SizedBox(height: 4), Text(name, maxLines: 1, style: const TextStyle(fontSize: 10, color: Colors.white70))]),
    ),
  );

  Widget _videoCard(int index) => Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
    child: ClipRRect(borderRadius: BorderRadius.circular(26), child: Stack(fit: StackFit.expand, children: [
      Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft,
        end: Alignment.bottomRight, colors: [
          [const Color(0xFF24134A), const Color(0xFF0B2038)],
          [const Color(0xFF15284A), const Color(0xFF32134D)],
          [const Color(0xFF092D3A), const Color(0xFF2D164A)],
        ][index])),
        child: CustomPaint(painter: GlowPainter(index))),
      Positioned(top: 22, left: 20, child: _glassPill(index == 0 ? 'For you' : 'Trending')),
      Positioned(right: 12, bottom: 22, child: Column(children: [
        _action(Icons.favorite, liked.contains(index) ? Colors.pinkAccent : Colors.white,
          liked.contains(index) ? 'Liked' : '${12 + index * 7}K', () => setState(() {
            liked.contains(index) ? liked.remove(index) : liked.add(index);
          })),
        const SizedBox(height: 18), _action(Icons.mode_comment_outlined, Colors.white, '248', () => _comments()),
        const SizedBox(height: 18), _action(Icons.send_outlined, Colors.white, 'Share', () => toast('Share video')),
        const SizedBox(height: 18), _action(Icons.more_horiz, Colors.white, '', () => toast('More options')),
      ])),
      Positioned(left: 18, right: 82, bottom: 20, child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [Row(children: [CircleAvatar(radius: 17, backgroundColor: purple,
          child: Text(creators[index][0])), const SizedBox(width: 9),
          Text('@${creators[index].toLowerCase().replaceAll(' ', '')}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 9), _glassPill('Follow')]),
          const SizedBox(height: 12), Text(captions[index], style: const TextStyle(fontSize: 13, height: 1.4)),
          const SizedBox(height: 10), const Row(children: [Icon(Icons.music_note, size: 14), SizedBox(width: 5),
            Text('VYRO original sound', style: TextStyle(fontSize: 11, color: Colors.white70))]),
        ])),
      Positioned(top: 0, left: 0, right: 0, child: Container(height: 90,
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter,
          end: Alignment.bottomCenter, colors: [Color(0x66000000), Colors.transparent])))),
    ])),
  );

  Widget _glassIcon(IconData icon, VoidCallback action) => InkWell(onTap: action,
    borderRadius: BorderRadius.circular(18), child: Container(width: 42, height: 42,
      decoration: BoxDecoration(color: Colors.white.withOpacity(.07), borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(.12))), child: Icon(icon, color: Colors.white)));

  Widget _glassPill(String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: Colors.white.withOpacity(.13), borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withOpacity(.2))),
    child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)));

  Widget _action(IconData icon, Color color, String label, VoidCallback action) =>
    GestureDetector(onTap: action, child: Column(children: [
      ClipRRect(borderRadius: BorderRadius.circular(19), child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: Container(width: 43, height: 43,
          decoration: BoxDecoration(color: Colors.white.withOpacity(.13), shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(.18))), child: Icon(icon, color: color, size: 23)))),
      if (label.isNotEmpty) ...[const SizedBox(height: 5), Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600))]
    ]));

  Widget _discover() => Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 100), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
    children: [const Text('Discover', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800)),
      const SizedBox(height: 18), TextField(onSubmitted: (_) => toast('Search coming soon'),
        decoration: InputDecoration(hintText: 'Search creators, sounds, tags', prefixIcon: const Icon(Icons.search),
          filled: true, fillColor: Colors.white.withOpacity(.06), border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none))),
      const SizedBox(height: 22), const Text('Trending topics', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12), Wrap(spacing: 9, runSpacing: 9, children: ['#VYROChallenge', '#NightVibes', '#CreatorLife', '#AIArt', '#Travel'].map((e) => ActionChip(label: Text(e), onPressed: () => toast('Explore $e'), backgroundColor: const Color(0xFF211A38))).toList()),
      const SizedBox(height: 26), const Text('Popular creators', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12), ...creators.map((n) => ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(backgroundColor: purple, child: Text(n[0])), title: Text(n), subtitle: const Text('Video creator • VYRO'), trailing: _glassPill('Follow'), onTap: () => toast('Opened $n profile'))),
    ]));

  Widget _inbox() => Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 100), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
    children: [const Text('Inbox', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800)), const SizedBox(height: 20),
      ...creators.map((n) => ListTile(leading: CircleAvatar(backgroundColor: cyan.withOpacity(.2), child: Text(n[0], style: const TextStyle(color: cyan))), title: Text(n), subtitle: const Text('Tap to open conversation'), trailing: const Icon(Icons.chevron_right), onTap: () => toast('Chat with $n'))),
      const Spacer(), const Center(child: Text('Your conversations live here', style: TextStyle(color: Colors.white54))), const Spacer() ]));

  Widget _profile() => Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 100), child: Column(children: [
    Row(children: [const Text('Profile', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800)), const Spacer(), _glassIcon(Icons.settings_outlined, () => toast('Settings'))]),
    const SizedBox(height: 30), const CircleAvatar(radius: 44, backgroundColor: Color(0xFF2B1C4B), child: Icon(Icons.person, size: 48, color: cyan)),
    const SizedBox(height: 12), const Text('VYRO Creator', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), const Text('@yourvyro', style: TextStyle(color: Colors.white54)),
    const SizedBox(height: 20), Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [ _stat('0', 'Following'), _stat('0', 'Followers'), _stat('0', 'Likes')]),
    const SizedBox(height: 20), SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => toast('Edit profile'), child: const Text('Edit profile'))),
    const SizedBox(height: 25), const Row(children: [Icon(Icons.grid_on_outlined), SizedBox(width: 10), Text('Your videos', style: TextStyle(fontWeight: FontWeight.bold))]),
    const SizedBox(height: 15), const Expanded(child: Center(child: Text('Your videos will appear here', style: TextStyle(color: Colors.white54)))),
  ]));

  static Widget _stat(String value, String label) => Column(children: [Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12))]);

  void _upload() => showModalBottomSheet(context: context, backgroundColor: const Color(0xFF171626),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (context) => Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('Create on VYRO', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), const SizedBox(height: 18),
      ListTile(leading: const Icon(Icons.videocam, color: cyan), title: const Text('Record a video'), onTap: () { Navigator.pop(context); toast('Camera integration will be added next'); }),
      ListTile(leading: const Icon(Icons.upload_file, color: purple), title: const Text('Upload from gallery'), onTap: () { Navigator.pop(context); toast('Gallery picker will be added next'); }),
    ])));

  void _comments() => showModalBottomSheet(context: context, isScrollControlled: true,
    backgroundColor: const Color(0xFF171626), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (context) => Padding(padding: EdgeInsets.fromLTRB(20, 24, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('Comments', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20), const Text('Be the first to start the conversation.', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 20), TextField decoration: InputDecoration(hintText: 'Add a comment...', suffixIcon: IconButton(icon: const Icon(Icons.send, color: cyan), onPressed: () { Navigator.pop(context); toast('Comment posted (demo)'); }), filled: true, fillColor: Colors.white.withOpacity(.06), border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none)))])));
}

class GlowPainter extends CustomPainter {
  final int index;
  GlowPainter(this.index);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 38);
    p.color = (index.isEven ? purple : cyan).withOpacity(.22);
    canvas.drawCircle(Offset(size.width * .72, size.height * .27), size.width * .28, p);
    p.color = (index.isEven ? cyan : purple).withOpacity(.16);
    canvas.drawCircle(Offset(size.width * .25, size.height * .65), size.width * .24, p);
    final line = Paint()..color = Colors.white.withOpacity(.035)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 35) canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    for (double y = 0; y < size.height; y += 35) canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
  }
  @override
  bool shouldRepaint(covariant GlowPainter oldDelegate) => oldDelegate.index != index;
}