
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const supabaseUrl = 'https://bmmlcnsxtqxktfgbaxbj.supabase.co';
const supabaseKey = 'sb_publishable_6vyJr3nh37CjSzfjkKytOA_iD4UhYu6';

const bg = Color(0xFF080811);
const purple = Color(0xFF8B5CF6);
const cyan = Color(0xFF22D3EE);

final db = Supabase.instance.client;
final auth = db.auth;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseKey,
  );
  runApp(const VyroApp());
}

void msg(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF171526),
      title: const Text('VYRO', style: TextStyle(color: cyan)),
      content: Text(message, style: const TextStyle(color: Colors.white)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('حسناً', style: TextStyle(color: cyan)),
        )
      ],
    ),
  );
}

Future<bool> requireLogin(BuildContext context) async {
  if (auth.currentUser != null) return true;

  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => const AuthPage()),
  );

  return result == true && auth.currentUser != null;
}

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const VyroHome(),
    );
  }
}

class VyroHome extends StatefulWidget {
  const VyroHome({super.key});

  @override
  State<VyroHome> createState() => _VyroHomeState();
}

class _VyroHomeState extends State<VyroHome> {
  int tab = 0;

  final pages = const [
    FeedPage(),
    SearchPage(),
    CreatePage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF11101C),
        indicatorColor: purple.withOpacity(.25),
        selectedIndex: tab,
        onDestinationSelected: (i) async {
          if (i == 2) {
            if (!await requireLogin(context)) return;
          }
          setState(() => tab = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: cyan),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'اكتشف',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            label: 'نشر',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

// تسجيل الدخول وإنشاء الحساب

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final username = TextEditingController();

  bool signup = false;
  bool loading = false;
  bool acceptedTerms = false;
  bool confirmedAge = false;

  Future<void> resetPassword() async {
    final e = email.text.trim().toLowerCase();
    if (e.isEmpty) {
      msg(context, 'اكتب بريدك الإلكتروني أولاً حتى نرسل رابط الاستعادة.');
      return;
    }
    setState(() => loading = true);
    try {
      await auth.resetPasswordForEmail(e);
      if (mounted) msg(context, 'إذا كان البريد مسجلاً، سيصلك رابط استعادة كلمة المرور.');
    } catch (e) {
      if (mounted) msg(context, 'تعذر إرسال رابط الاستعادة: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> submit() async {
    final e = email.text.trim().toLowerCase();
    final p = password.text;
    final u = username.text.trim().toLowerCase();

    if (e.isEmpty || p.length < 6 || (signup && u.length < 3)) {
      msg(context, 'أدخل البيانات بصورة صحيحة. كلمة المرور 6 أحرف على الأقل واسم المستخدم 3 أحرف على الأقل.');
      return;
    }

    if (signup && (!confirmedAge || !acceptedTerms)) {
      msg(context, 'لإنشاء الحساب، أكد أن عمرك 13 سنة أو أكثر ووافق على الشروط والأحكام.');
      return;
    }

    setState(() => loading = true);

    try {
      if (signup) {
        final existing = await db
            .from('profiles')
            .select('id')
            .eq('username', u)
            .maybeSingle();

        if (existing != null) {
          throw Exception('اسم المستخدم مستخدم، اختار اسماً آخر.');
        }

        final response = await auth.signUp(
          email: e,
          password: p,
          data: {
            'username': u,
            'display_name': u,
          },
        );

        if (response.user != null && response.session != null) {
          await db.from('profiles').upsert({
            'id': response.user!.id,
            'username': u,
            'display_name': u,
          }, onConflict: 'id');

          if (mounted) {
            Navigator.pop(context, true);
          }
        } else {
          if (mounted) {
            msg(context, 'تم إنشاء الحساب. تحقق من بريدك الإلكتروني لتفعيل الحساب، وبعدها سجل دخولك.');
          }
        }
      } else {
        await auth.signInWithPassword(email: e, password: p);
        if (mounted) Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) msg(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    username.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: bg),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Text(
                'VYRO',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: purple,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                signup ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 28),
              if (signup) ...[
                field(username, 'اسم المستخدم Username', Icons.alternate_email),
                const SizedBox(height: 14),
              ],
              field(email, 'البريد الإلكتروني', Icons.email_outlined),
              const SizedBox(height: 14),
              field(password, 'كلمة المرور', Icons.lock_outline,
                  obscure: true),
              if (!signup)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: loading ? null : resetPassword,
                    child: const Text('نسيت كلمة المرور؟', style: TextStyle(color: cyan)),
                  ),
                ),
              if (signup) ...[
                CheckboxListTile(
                  value: confirmedAge,
                  onChanged: loading ? null : (v) => setState(() => confirmedAge = v ?? false),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('أؤكد أن عمري 13 سنة أو أكثر'),
                ),
                CheckboxListTile(
                  value: acceptedTerms,
                  onChanged: loading ? null : (v) => setState(() => acceptedTerms = v ?? false),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Wrap(
                    children: [
                      const Text('قرأت ووافقت على '),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsPage())),
                        child: const Text('الشروط والأحكام', style: TextStyle(color: cyan, decoration: TextDecoration.underline)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const CircularProgressIndicator()
                      : Text(signup ? 'إنشاء الحساب' : 'دخول'),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => signup = !signup),
                child: Text(
                  signup
                      ? 'عندي حساب، تسجيل الدخول'
                      : 'ما عندي حساب، إنشاء حساب',
                  style: const TextStyle(color: cyan),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget field(
  TextEditingController controller,
  String hint,
  IconData icon, {
  bool obscure = false,
}) {
  return TextField(
    controller: controller,
    obscureText: obscure,
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: purple),
      filled: true,
      fillColor: const Color(0xFF171526),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

// صفحة الفيديوهات

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  List<Map<String, dynamic>> videos = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadVideos();
  }

  Future<void> loadVideos() async {
    try {
      final data = await db
          .from('videos')
          .select()
          .eq('is_published', true)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() {
        videos = List<Map<String, dynamic>>.from(data);
        loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: purple));
    }

    if (videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('VYRO', style: TextStyle(fontSize: 35, color: purple)),
            const SizedBox(height: 12),
            const Text('ماكو فيديوهات حالياً'),
            IconButton(
              onPressed: () {
                setState(() => loading = true);
                loadVideos();
              },
              icon: const Icon(Icons.refresh, color: cyan),
            ),
          ],
        ),
      );
    }

    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: videos.length,
      itemBuilder: (_, i) => VideoTile(
        key: ValueKey(videos[i]['id']),
        video: videos[i],
      ),
    );
  }
}

class VideoTile extends StatefulWidget {
  final Map<String, dynamic> video;

  const VideoTile({super.key, required this.video});

  @override
  State<VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<VideoTile> {
  VideoPlayerController? player;
  bool ready = false;
  bool liked = false;
  bool saved = false;
  bool following = false;
  int likesCount = 0;
  int commentsCount = 0;
  int repostsCount = 0;
  String username = 'VYRO User';

  int get videoId => widget.video['id'] as int;
  String get ownerId => widget.video['user_id'].toString();

  @override
  void initState() {
    super.initState();
    loadVideo();
    loadSocial();
    loadOwner();
  }

  String get videoUrl {
    final url = widget.video['video_url'];
    if (url != null && url.toString().isNotEmpty) return url.toString();

    final path = widget.video['video_path'];
    if (path != null) {
      return db.storage.from('vyro-videos').getPublicUrl(path.toString());
    }
    return '';
  }

  Future<void> loadVideo() async {
    try {
      if (videoUrl.isEmpty) return;
      final p = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      await p.initialize();
      await p.setLooping(true);
      await p.play();

      if (!mounted) {
        await p.dispose();
        return;
      }

      setState(() {
        player = p;
        ready = true;
      });
      recordView();
    } catch (_) {}
  }

  Future<void> loadSocial() async {
    try {
      final likes = await db
          .from('video_likes')
          .select('id')
          .eq('video_id', videoId);
      final comments = await db
          .from('video_comments')
          .select('id')
          .eq('video_id', videoId);

      if (!mounted) return;

      bool myLike = false;
      bool mySave = false;
      bool myFollow = false;

      final user = auth.currentUser;
      if (user != null) {
        final l = await db
            .from('video_likes')
            .select('id')
            .eq('video_id', videoId)
            .eq('user_id', user.id)
            .maybeSingle();

        final s = await db
            .from('saved_videos')
            .select('id')
            .eq('video_id', videoId)
            .eq('user_id', user.id)
            .maybeSingle();

        final f = await db
            .from('video_follows')
            .select('id')
            .eq('follower_id', user.id)
            .eq('following_id', ownerId)
            .maybeSingle();

        myLike = l != null;
        mySave = s != null;
        myFollow = f != null;
      }

      if (mounted) {
        setState(() {
          likesCount = likes.length;
          commentsCount = comments.length;
          liked = myLike;
          saved = mySave;
          following = myFollow;
        });
      }
    } catch (_) {}
  }

  Future<void> loadOwner() async {
    try {
      final p = await db
          .from('profiles')
          .select('username,display_name')
          .eq('id', ownerId)
          .maybeSingle();

      if (p != null && mounted) {
        setState(() {
          username = (p['username'] ?? p['display_name'] ?? 'VYRO User').toString();
        });
      }
    } catch (_) {}
  }

  Future<void> recordView() async {
    final user = auth.currentUser;
    if (user == null) return;

    try {
      await db.from('video_views').upsert({
        'video_id': videoId,
        'user_id': user.id,
      }, onConflict: 'video_id,user_id', ignoreDuplicates: true);
    } catch (_) {}
  }

  Future<void> toggleLike() async {
    if (!await requireLogin(context)) return;
    final user = auth.currentUser!;

    try {
      if (liked) {
        await db.from('video_likes').delete()
            .eq('video_id', videoId).eq('user_id', user.id);
        setState(() {
          liked = false;
          likesCount = likesCount > 0 ? likesCount - 1 : 0;
        });
      } else {
        await db.from('video_likes').insert({
          'video_id': videoId,
          'user_id': user.id,
        });
        setState(() {
          liked = true;
          likesCount++;
        });
      }
    } catch (e) {
      if (mounted) msg(context, 'تعذر تنفيذ الإعجاب: $e');
    }
  }

  Future<void> toggleSave() async {
    if (!await requireLogin(context)) return;
    final user = auth.currentUser!;

    try {
      if (saved) {
        await db.from('saved_videos').delete()
            .eq('video_id', videoId).eq('user_id', user.id);
        setState(() => saved = false);
      } else {
        await db.from('saved_videos').insert({
          'video_id': videoId,
          'user_id': user.id,
        });
        setState(() => saved = true);
      }
    } catch (e) {
      if (mounted) msg(context, 'تعذر حفظ الفيديو: $e');
    }
  }

  Future<void> toggleFollow() async {
    if (!await requireLogin(context)) return;
    final user = auth.currentUser!;

    if (user.id == ownerId) {
      msg(context, 'هذا حسابك الشخصي');
      return;
    }

    try {
      if (following) {
        await db.from('video_follows').delete()
            .eq('follower_id', user.id).eq('following_id', ownerId);
        setState(() => following = false);
      } else {
        await db.from('video_follows').insert({
          'follower_id': user.id,
          'following_id': ownerId,
        });
        setState(() => following = true);
      }
    } catch (e) {
      if (mounted) msg(context, 'تعذر تنفيذ المتابعة: $e');
    }
  }

  Future<void> shareVideo() async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: 'شاهد هذا الفيديو على VYRO:\n$videoUrl',
        ),
      );

      final user = auth.currentUser;
      if (user != null) {
        await db.from('video_shares').insert({
          'video_id': videoId,
          'user_id': user.id,
        });
      }
    } catch (_) {}
  }

  Future<void> repost() async {
    if (!await requireLogin(context)) return;
    final user = auth.currentUser!;

    try {
      await db.from('video_reposts').insert({
        'video_id': videoId,
        'user_id': user.id,
      });
      setState(() => repostsCount++);
      if (mounted) msg(context, 'تمت إعادة نشر الفيديو');
    } catch (e) {
      if (mounted) msg(context, 'ربما سبق أن أعدت نشر هذا الفيديو');
    }
  }

  Future<void> reportVideo() async {
    if (!await requireLogin(context)) return;

    String reason = 'محتوى غير مناسب';
    final details = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF171526),
        title: const Text('الإبلاغ عن الفيديو'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: reason,
              items: const [
                DropdownMenuItem(value: 'محتوى غير مناسب', child: Text('محتوى غير مناسب')),
                DropdownMenuItem(value: 'تحرش أو إساءة', child: Text('تحرش أو إساءة')),
                DropdownMenuItem(value: 'معلومات مضللة', child: Text('معلومات مضللة')),
                DropdownMenuItem(value: 'حقوق ملكية', child: Text('حقوق ملكية')),
                DropdownMenuItem(value: 'سبب آخر', child: Text('سبب آخر')),
              ],
              onChanged: (v) => reason = v ?? reason,
            ),
            TextField(
              controller: details,
              decoration: const InputDecoration(hintText: 'تفاصيل إضافية (اختياري)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('إرسال')),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await db.from('video_reports').insert({
          'video_id': videoId,
          'reporter_id': auth.currentUser!.id,
          'reason': reason,
          'details': details.text.trim(),
          'status': 'pending',
        });
        if (mounted) msg(context, 'تم إرسال البلاغ');
      } catch (e) {
        if (mounted) msg(context, 'تعذر إرسال البلاغ: $e');
      }
    }

    details.dispose();
  }

  void openComments() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF11101C),
      builder: (_) => CommentsSheet(videoId: videoId),
    );
  }

  @override
  void dispose() {
    player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: Colors.black),
        if (ready && player != null)
          Center(
            child: AspectRatio(
              aspectRatio: player!.value.aspectRatio,
              child: VideoPlayer(player!),
            ),
          )
        else
          const Center(child: CircularProgressIndicator(color: purple)),

        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onDoubleTap: toggleLike,
            onTap: () {
              if (player == null) return;
              setState(() {
                player!.value.isPlaying ? player!.pause() : player!.play();
              });
            },
          ),
        ),
        Positioned(
          top: 45,
          left: 18,
          child: const Text(
            'VYRO',
            style: TextStyle(
              color: purple,
              fontSize: 25,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
        ),

        Positioned(
          right: 12,
          bottom: 100,
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: purple,
                child: Text(
                  username.isNotEmpty ? username[0].toUpperCase() : 'V',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 7),
              IconButton(
                onPressed: toggleFollow,
                icon: Icon(
                  following ? Icons.person : Icons.person_add_alt_1,
                  color: following ? cyan : Colors.white,
                  size: 30,
                ),
              ),
              IconButton(
                onPressed: toggleLike,
                icon: Icon(
                  liked ? Icons.favorite : Icons.favorite_border,
                  color: liked ? Colors.red : Colors.white,
                  size: 34,
                ),
              ),
              Text('$likesCount'),
              const SizedBox(height: 12),
              IconButton(
                onPressed: openComments,
                icon: const Icon(Icons.comment, color: Colors.white, size: 30),
              ),
              Text('$commentsCount'),
              const SizedBox(height: 12),
              IconButton(
                onPressed: shareVideo,
                icon: const Icon(Icons.share, color: Colors.white, size: 29),
              ),
              const SizedBox(height: 12),
              IconButton(
                onPressed: toggleSave,
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  color: saved ? cyan : Colors.white,
                  size: 29,
                ),
              ),
              const SizedBox(height: 12),
              IconButton(
                onPressed: repost,
                icon: const Icon(Icons.repeat, color: Colors.white, size: 29),
              ),
              Text('$repostsCount'),
              IconButton(
                onPressed: reportVideo,
                icon: const Icon(Icons.flag_outlined, color: Colors.white),
              ),
            ],
          ),
        ),

        Positioned(
          left: 15,
          right: 85,
          bottom: 35,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('@$username',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 7),
              Text(
                widget.video['caption']?.toString() ?? '',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        Positioned(
          bottom: 105,
          left: 15,
          child: IgnorePointer(
            child: Icon(
              player?.value.isPlaying == false
                  ? Icons.play_arrow
                  : Icons.play_arrow,
              color: Colors.white.withOpacity(.0),
            ),
          ),
        ),
      ],
    );
  }
}

// التعليقات والردود

class CommentsSheet extends StatefulWidget {
  final int videoId;
  const CommentsSheet({super.key, required this.videoId});

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final input = TextEditingController();
  List<Map<String, dynamic>> comments = [];
  bool loading = true;
  int? replyTo;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final data = await db
          .from('video_comments')
          .select()
          .eq('video_id', widget.videoId)
          .order('created_at');

      if (mounted) {
        setState(() {
          comments = List<Map<String, dynamic>>.from(data);
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> send() async {
    if (!await requireLogin(context)) return;
    final text = input.text.trim();
    if (text.isEmpty) return;

    try {
      await db.from('video_comments').insert({
        'video_id': widget.videoId,
        'user_id': auth.currentUser!.id,
        'comment': text,
        'parent_comment_id': replyTo,
      });

      input.clear();
      setState(() => replyTo = null);
      await load();
    } catch (e) {
      if (mounted) msg(context, 'تعذر إرسال التعليق: $e');
    }
  }

  Future<void> deleteComment(int id) async {
    if (auth.currentUser == null) return;
    try {
      await db.from('video_comments').delete()
          .eq('id', id).eq('user_id', auth.currentUser!.id);
      await load();
    } catch (_) {}
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topLevel = comments.where((c) => c['parent_comment_id'] == null).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .75,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(15),
              child: Text('التعليقات', style: TextStyle(fontSize: 19)),
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      children: topLevel.map((c) {
                        final id = c['id'] as int;
                        final replies = comments
                            .where((r) => r['parent_comment_id'] == id)
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              title: Text(c['comment'].toString()),
                              subtitle: Text(
                                c['created_at'].toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onLongPress: () => deleteComment(id),
                              trailing: TextButton(
                                onPressed: () => setState(() => replyTo = id),
                                child: const Text('رد'),
                              ),
                            ),
                            ...replies.map((r) => Padding(
                              padding: const EdgeInsets.only(left: 35),
                              child: ListTile(
                                dense: true,
                                leading: const Icon(Icons.subdirectory_arrow_right, color: cyan),
                                title: Text(r['comment'].toString()),
                                onLongPress: () => deleteComment(r['id'] as int),
                              ),
                            )),
                            const Divider(color: Colors.white12),
                          ],
                        );
                      }).toList(),
                    ),
            ),
            if (replyTo != null)
              TextButton(
                onPressed: () => setState(() => replyTo = null),
                child: const Text('إلغاء الرد'),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      decoration: InputDecoration(
                        hintText: replyTo == null ? 'اكتب تعليقاً...' : 'اكتب ردك...',
                        filled: true,
                        fillColor: const Color(0xFF252236),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: send,
                    icon: const Icon(Icons.send, color: cyan),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// البحث عن المستخدمين

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final search = TextEditingController();
  List<Map<String, dynamic>> users = [];
  bool loading = false;

  Future<void> findUsers(String value) async {
    if (value.trim().isEmpty) {
      setState(() => users = []);
      return;
    }

    setState(() => loading = true);

    try {
      final data = await db
          .from('profiles')
          .select('id,username,display_name,avatar_url,bio')
          .ilike('username', '%${value.trim()}%')
          .limit(30);

      if (mounted) {
        setState(() {
          users = List<Map<String, dynamic>>.from(data);
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('اكتشف المستخدمين',
                style: TextStyle(fontSize: 22, color: cyan)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: TextField(
              controller: search,
              onChanged: findUsers,
              decoration: InputDecoration(
                hintText: 'ابحث باسم المستخدم...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF171526),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          if (loading) const LinearProgressIndicator(),
          Expanded(
            child: ListView(
              children: users.map((u) {
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: purple,
                    child: Icon(Icons.person),
                  ),
                  title: Text(u['display_name']?.toString() ?? ''),
                  subtitle: Text('@${u['username'] ?? ''}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    msg(context, 'صفحة المستخدم: @${u['username']}');
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// رفع الفيديو

class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  final caption = TextEditingController();
  XFile? selected;
  bool uploading = false;

  Future<void> pickVideo() async {
    if (!await requireLogin(context)) return;

    final file = await ImagePicker().pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 3),
    );

    if (file != null && mounted) {
      setState(() => selected = file);
    }
  }

  Future<void> upload() async {
    if (!await requireLogin(context)) return;

    if (selected == null) {
      msg(context, 'اختار فيديو أولاً');
      return;
    }

    setState(() => uploading = true);

    try {
      final user = auth.currentUser!;
      final file = File(selected!.path);
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${selected!.name.replaceAll(' ', '_')}';
      final path = '${user.id}/$fileName';

      await db.storage.from('vyro-videos').upload(
        path,
        file,
        fileOptions: const FileOptions(
          contentType: 'video/mp4',
          upsert: false,
        ),
      );

      final publicUrl =
          db.storage.from('vyro-videos').getPublicUrl(path);

      await db.from('videos').insert({
        'user_id': user.id,
        'video_path': path,
        'video_url': publicUrl,
        'caption': caption.text.trim(),
        'is_published': true,
      });

      if (mounted) {
        setState(() {
          selected = null;
          caption.clear();
        });
        msg(context, 'تم رفع الفيديو بنجاح');
      }
    } catch (e) {
      if (mounted) msg(context, 'فشل رفع الفيديو: $e');
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  @override
  void dispose() {
    caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('انشر فيديوك على VYRO',
                style: TextStyle(fontSize: 22, color: cyan)),
            const SizedBox(height: 25),
            Expanded(
              child: GestureDetector(
                onTap: pickVideo,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF171526),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: purple),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.video_library,
                          size: 65, color: purple),
                      const SizedBox(height: 12),
                      Text(selected?.name ?? 'اضغط لاختيار فيديو من هاتفك'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: caption,
              decoration: const InputDecoration(
                hintText: 'اكتب وصف الفيديو...',
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                ),
                onPressed: uploading ? null : upload,
                child: uploading
                    ? const CircularProgressIndicator()
                    : const Text('نشر الفيديو'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// الملف الشخصي

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? profile;
  int videosCount = 0;
  int followers = 0;
  int following = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = auth.currentUser;

    if (user == null) {
      if (mounted) setState(() {
        profile = null;
        loading = false;
      });
      return;
    }

    try {
      final p = await db.from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      final v = await db.from('videos')
          .select('id')
          .eq('user_id', user.id);

      final f1 = await db.from('video_follows')
          .select('id')
          .eq('following_id', user.id);

      final f2 = await db.from('video_follows')
          .select('id')
          .eq('follower_id', user.id);

      if (mounted) {
        setState(() {
          profile = p;
          videosCount = v.length;
          followers = f1.length;
          following = f2.length;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> editProfile() async {
    if (!await requireLogin(context)) return;

    final name = TextEditingController(
      text: profile?['display_name']?.toString() ?? '',
    );
    final bio = TextEditingController(
      text: profile?['bio']?.toString() ?? '',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF171526),
        title: const Text('تعديل الملف الشخصي'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
            TextField(controller: bio, decoration: const InputDecoration(labelText: 'النبذة')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
        ],
      ),
    );

    if (ok == true) {
      try {
        await db.from('profiles').update({
          'display_name': name.text.trim(),
          'bio': bio.text.trim(),
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', auth.currentUser!.id);

        await loadProfile();
      } catch (e) {
        if (mounted) msg(context, 'تعذر تحديث الملف: $e');
      }
    }

    name.dispose();
    bio.dispose();
  }

  Future<void> signOut() async {
    await auth.signOut();
    await loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: purple));
    }

    if (auth.currentUser == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: purple,
              child: Icon(Icons.person, size: 45),
            ),
            const SizedBox(height: 15),
            const Text('سجل دخولك حتى تنشئ ملفك الشخصي'),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () async {
                if (await requireLogin(context)) loadProfile();
              },
              child: const Text('تسجيل الدخول / إنشاء حساب'),
            ),
          ],
        ),
      );
    }

    final user = auth.currentUser!;
    final username = profile?['username']?.toString() ?? 'user';
    final display = profile?['display_name']?.toString() ?? username;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: loadProfile,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(
              child: Text('VYRO',
                  style: TextStyle(
                    fontSize: 30,
                    color: purple,
                    fontWeight: FontWeight.bold,
                  )),
            ),
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 48,
              backgroundColor: purple,
              child: Icon(Icons.person, size: 55),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(display,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
            ),
            Center(child: Text('@$username', style: const TextStyle(color: cyan))),
            const SizedBox(height: 8),
            Center(child: Text(profile?['bio']?.toString() ?? '')),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                stat('الفيديوهات', videosCount),
                stat('المتابعون', followers),
                stat('يتابع', following),
              ],
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: editProfile,
              icon: const Icon(Icons.edit),
              label: const Text('تعديل الملف الشخصي'),
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.email_outlined, color: cyan),
              title: Text(user.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.support_agent, color: cyan),
              title: const Text('الدعم والشكاوى عبر واتساب'),
              onTap: () => launchUrl(
                Uri.parse('https://wa.me/9647880254887'),
                mode: LaunchMode.externalApplication,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.gavel_outlined, color: cyan),
              title: const Text('الشروط والأحكام والخصوصية'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TermsPage()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: cyan),
              title: const Text('عن VYRO'),
              subtitle: const Text(
                '© 2026 علاوي ال حمادي — جميع الحقوق محفوظة.',
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: signOut,
              icon: const Icon(Icons.logout),
              label: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }

  Widget stat(String title, int value) {
    return Column(
      children: [
        Text('$value',
            style: const TextStyle(
                fontSize: 22, color: cyan, fontWeight: FontWeight.bold)),
        Text(title),
      ],
    );
  }
}


// الشروط والأحكام وسياسة الاستخدام
class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  Widget section(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: cyan, fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 7),
        Text(body, style: const TextStyle(height: 1.6, color: Colors.white70)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الشروط والأحكام')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('VYRO', style: TextStyle(color: purple, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          section('1. قبول الشروط', 'باستخدامك لهذا التطبيق، فإنك توافق على جميع الشروط والأحكام المذكورة أدناه.'),
          section('2. شروط العمر', 'يجب ألا يقل عمر المستخدم عن 13 سنة. المستخدمون دون 18 سنة يحتاجون إلى موافقة ولي الأمر. ميزات البث المباشر والهدايا، عند توفيرها، مخصصة لمن يبلغ 18 سنة أو أكثر.'),
          section('3. المحتوى الممنوع', 'يُمنع نشر المحتوى الجنسي أو الإباحي، والعنف أو التحريض على الكراهية، والتنمر والمضايقة، والمعلومات المضللة، وانتهاك حقوق الملكية الفكرية، والترويج للمخدرات أو الأسلحة، وأي استغلال للقاصرين.'),
          section('4. الخصوصية', 'تُستخدم بيانات الحساب والنشاط لتشغيل الخدمة وتحسينها. لا تبيع VYRO البيانات الشخصية. قد تتم معالجة البيانات بواسطة مزودي الخدمات اللازمين لتشغيل التطبيق. يمكن للمستخدم طلب حذف حسابه وبياناته عبر قنوات الدعم.'),
          section('5. الملكية الفكرية', 'يحتفظ المستخدم بحقوق المحتوى الذي ينشئه، ويمنح VYRO ترخيصاً غير حصري لعرضه وتشغيله وتوزيعه داخل الخدمة. يجب امتلاك الحقوق اللازمة للفيديوهات والموسيقى والمؤثرات المنشورة.'),
          section('6. المخالفات والعقوبات', 'قد تشمل الإجراءات: إنذاراً، أو إزالة المحتوى المخالف، أو تقييد الحساب مؤقتاً لمدة تتناسب مع المخالفة، أو الحظر الدائم في الحالات الجسيمة أو المتكررة.'),
          section('7. إخلاء المسؤولية والتعديلات', 'المحتوى ينشئه المستخدمون وتقع عليهم مسؤولية قانونيته وحقوقه. تحتفظ VYRO بحق تعديل الشروط عند الحاجة، ويُعلن عن التغييرات داخل التطبيق.'),
          section('8. التواصل', 'للاستفسارات والشكاوى يمكن التواصل مع دعم VYRO عبر وسيلة الدعم الظاهرة في الملف الشخصي.'),
          const SizedBox(height: 12),
          const Text('تنبيه: هذه صياغة تشغيلية أولية وليست بديلاً عن مراجعة قانونية متخصصة قبل النشر التجاري.', style: TextStyle(color: Colors.orangeAccent, height: 1.5)),
        ],
      ),
    );
  }
}