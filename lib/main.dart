
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';

const supabaseUrl = 'https://bmmlcnsxtqxktfgbaxbj.supabase.co';
const supabaseAnonKey =
    'sb_publishable_6vyJr3nh37CjSzfjkKytOA_iD4UhYu6';
const bucketName = 'vyro-videos';

const ownerName = 'علاوي ال حمادي';
const supportNumber = '07880254887';
const whatsappUrl = 'https://wa.me/9647880254887';

const Color bg = Color(0xFF080811);
const Color purple = Color(0xFF8B5CF6);
const Color cyan = Color(0xFF22D3EE);

final supabase = Supabase.instance.client;

enum VyroMessageType { success, error, info }

Future<void> showVyroMessage(
  BuildContext context, {
  required String title,
  required String message,
  VyroMessageType type = VyroMessageType.info,
  String buttonText = 'حسناً',
}) async {
  if (!context.mounted) return;

  final Color color;
  final IconData icon;

  switch (type) {
    case VyroMessageType.success:
      color = const Color(0xFF35D49A);
      icon = Icons.check_circle_rounded;
      break;
    case VyroMessageType.error:
      color = const Color(0xFFFF5B75);
      icon = Icons.error_rounded;
      break;
    case VyroMessageType.info:
      color = cyan;
      icon = Icons.info_rounded;
      break;
  }

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: const Color(0xFF171727),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: color.withOpacity(0.35)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 38),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: bg,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(
                    buttonText,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<bool> showVyroConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'تأكيد',
  String cancelText = 'إلغاء',
}) async {
  if (!context.mounted) return false;

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: const Color(0xFF171727),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(23),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.help_outline_rounded,
                color: purple,
                size: 48,
              ),
              const SizedBox(height: 15),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pop(dialogContext, false),
                      child: Text(cancelText),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: purple,
                      ),
                      onPressed: () =>
                          Navigator.pop(dialogContext, true),
                      child: Text(confirmText),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  return result ?? false;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
  );

  runApp(const VyroApp());
}

class VyroApp extends StatelessWidget {
  const VyroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VYRO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return const VyroHome();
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

  bool register = false;
  bool busy = false;

  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      await showVyroMessage(
        context,
        title: 'بيانات ناقصة',
        message: 'يرجى إدخال البريد الإلكتروني وكلمة المرور.',
        type: VyroMessageType.error,
      );
      return;
    }

    if (password.text.length < 6) {
      await showVyroMessage(
        context,
        title: 'كلمة المرور قصيرة',
        message: 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.',
        type: VyroMessageType.error,
      );
      return;
    }

    setState(() => busy = true);

    try {
      if (register) {
        final result = await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
        );

        if (!mounted) return;

        if (result.session != null) {
          Navigator.pop(context);
        } else {
          await showVyroMessage(
            context,
            title: 'تم إنشاء الحساب',
            message:
                'أرسلنا رسالة تأكيد إلى بريدك الإلكتروني. تحقق من بريدك لإكمال التسجيل.',
            type: VyroMessageType.success,
          );
        }
      } else {
        await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );

        if (mounted) Navigator.pop(context);
      }
    } on AuthException catch (e) {
      if (mounted) {
        await showVyroMessage(
          context,
          title: 'تعذر إكمال العملية',
          message: e.message,
          type: VyroMessageType.error,
        );
      }
    } catch (e) {
      if (mounted) {
        await showVyroMessage(
          context,
          title: 'حدث خطأ',
          message: 'تعذر إكمال العملية. حاول مرة أخرى.',
          type: VyroMessageType.error,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حساب VYRO'),
        backgroundColor: bg,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: Column(
            children: [
              const Text(
                'VYRO',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                register
                    ? 'أنشئ حسابك وابدأ المشاركة'
                    : 'أهلاً بعودتك إلى VYRO',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: busy ? null : submit,
                  child: Text(
                    busy
                        ? 'يرجى الانتظار...'
                        : register
                            ? 'إنشاء حساب'
                            : 'تسجيل الدخول',
                  ),
                ),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() => register = !register),
                child: Text(
                  register
                      ? 'لديك حساب؟ سجل الدخول'
                      : 'ما عندك حساب؟ أنشئ حساباً',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// الصفحة الرئيسية والتنقل
class VyroHome extends StatefulWidget {
  const VyroHome({super.key});

  @override
  State<VyroHome> createState() => _VyroHomeState();
}

class _VyroHomeState extends State<VyroHome> {
  int tab = 0;
  int feedIndex = 0;

  final List<int> tabHistory = [];

  bool loading = true;
  bool uploading = false;

  List<Map<String, dynamic>> videos = [];
  String? message;

  @override
  void initState() {
    super.initState();
    loadVideos();
  }

  void goToTab(int index) {
    if (index == tab) return;

    setState(() {
      tabHistory.add(tab);
      tab = index;
    });
  }

  Future<bool> handleBack() async {
    if (tabHistory.isNotEmpty) {
      setState(() {
        tab = tabHistory.removeLast();
      });
      return false;
    }

    if (tab != 0) {
      setState(() => tab = 0);
      return false;
    }

    final exit = await showVyroConfirm(
      context,
      title: 'الخروج من VYRO',
      message: 'هل تريد إغلاق التطبيق؟',
      confirmText: 'خروج',
      cancelText: 'البقاء',
    );

    return exit;
  }

  Future<void> loadVideos() async {
    if (mounted) {
      setState(() {
        loading = true;
        message = null;
      });
    }

    try {
      final rows = await supabase
          .from('videos')
          .select()
          .eq('is_published', true)
          .order('created_at', ascending: false);

      videos = List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      message = 'تعذر تحميل المقاطع. تحقق من الاتصال.';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> requireLogin() async {
    goToTab(3);

    await showVyroMessage(
      context,
      title: 'تحتاج إلى حساب',
      message:
          'سجل الدخول أو أنشئ حساباً حتى تتمكن من استخدام هذه الميزة.',
      type: VyroMessageType.info,
      buttonText: 'حسناً',
    );
  }

  Future<void> uploadVideo() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      await requireLogin();
      return;
    }

    final picker = ImagePicker();

    final picked = await picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(seconds: 180),
    );

    if (picked == null || !mounted) return;

    setState(() {
      uploading = true;
      message = null;
    });

    try {
      final file = File(picked.path);
      final size = await file.length();

      if (size > 50 * 1024 * 1024) {
        throw Exception('حجم الفيديو أكبر من 50 ميغابايت.');
      }

      final ext = picked.name.contains('.')
          ? picked.name.split('.').last.toLowerCase()
          : 'mp4';

      final safeExt =
          ['mp4', 'webm', 'mov'].contains(ext) ? ext : 'mp4';

      final path =
          '${user.id}/${DateTime.now().millisecondsSinceEpoch}.$safeExt';

      await supabase.storage.from(bucketName).upload(
        path,
        file,
        fileOptions: FileOptions(
          contentType: safeExt == 'mov'
              ? 'video/quicktime'
              : safeExt == 'webm'
                  ? 'video/webm'
                  : 'video/mp4',
        ),
      );

      final url =
          supabase.storage.from(bucketName).getPublicUrl(path);

      await supabase.from('videos').insert({
        'user_id': user.id,
        'video_path': path,
        'video_url': url,
        'caption': 'مقطع جديد على VYRO',
        'is_published': true,
      });

      await loadVideos();

      if (mounted) {
        await showVyroMessage(
          context,
          title: 'تم نشر الفيديو!',
          message:
              'أصبح مقطعك متاحاً الآن على VYRO. نتمنى لك مشاركة ممتعة.',
          type: VyroMessageType.success,
          buttonText: 'رائع',
        );
      }
    } catch (e) {
      if (mounted) {
        await showVyroMessage(
          context,
          title: 'تعذر نشر الفيديو',
          message: e.toString(),
          type: VyroMessageType.error,
        );
      }
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  Future<void> signOut() async {
    final confirmed = await showVyroConfirm(
      context,
      title: 'تسجيل الخروج',
      message: 'هل أنت متأكد أنك تريد تسجيل الخروج من حسابك؟',
      confirmText: 'تسجيل الخروج',
    );

    if (!confirmed) return;

    try {
      await supabase.auth.signOut();

      if (mounted) {
        await showVyroMessage(
          context,
          title: 'تم تسجيل الخروج',
          message: 'يمكنك العودة وتسجيل الدخول في أي وقت.',
          type: VyroMessageType.success,
        );

        setState(() {
          tab = 0;
          tabHistory.clear();
        });
      }
    } catch (_) {
      if (mounted) {
        await showVyroMessage(
          context,
          title: 'تعذر تسجيل الخروج',
          message: 'حاول مرة أخرى.',
          type: VyroMessageType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: handleBack,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: tab,
                children: [
                  FeedPage(
                    videos: videos,
                    loading: loading,
                    message: message,
                    isActive: tab == 0,
                    currentPage: feedIndex,
                    onPageChanged: (index) {
                      setState(() => feedIndex = index);
                    },
                    onRefresh: loadVideos,
                    onNeedLogin: requireLogin,
                  ),
                  const Center(
                    child: Text(
                      'اكتشف VYRO\nسيتم تطوير البحث في المرحلة القادمة',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  CreatePage(
                    uploading: uploading,
                    onUpload: uploadVideo,
                  ),
                  ProfilePage(
                    onSignOut: signOut,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 76,
                decoration: const BoxDecoration(
                  color: bg,
                  border: Border(
                    top: BorderSide(color: Color(0xFF242438)),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      nav(Icons.home_rounded, 'الرئيسية', 0),
                      nav(Icons.search_rounded, 'اكتشف', 1),
                      IconButton(
                        onPressed: () => goToTab(2),
                        icon: const Icon(
                          Icons.add_circle,
                          size: 38,
                          color: cyan,
                        ),
                      ),
                      nav(Icons.person_outline, 'حسابي', 3),
                    ],
                  ),
                ),
              ),
            ),
            if (tab != 2)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'VYRO',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: loadVideos,
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget nav(IconData icon, String label, int index) {
    return InkWell(
      onTap: () => goToTab(index),
      child: SizedBox(
        width: 70,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: tab == index ? cyan : Colors.white60,
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: tab == index ? cyan : Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// صفحة الفيديوهات
class FeedPage extends StatelessWidget {
  final List<Map<String, dynamic>> videos;
  final bool loading;
  final String? message;
  final bool isActive;
  final int currentPage;
  final ValueChanged<int> onPageChanged;
  final Future<void> Function() onRefresh;
  final VoidCallback onNeedLogin;

  const FeedPage({
    super.key,
    required this.videos,
    required this.loading,
    required this.message,
    required this.isActive,
    required this.currentPage,
    required this.onPageChanged,
    required this.onRefresh,
    required this.onNeedLogin,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: cyan),
      );
    }

    if (message != null && videos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message!, textAlign: TextAlign.center),
        ),
      );
    }

    if (videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.video_library_outlined,
              size: 70,
              color: purple,
            ),
            const SizedBox(height: 12),
            const Text('ماكو مقاطع حالياً'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onRefresh,
              child: const Text('تحديث'),
            ),
          ],
        ),
      );
    }

    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: videos.length,
      onPageChanged: onPageChanged,
      itemBuilder: (_, i) => VideoTile(
        key: ValueKey(videos[i]['id']),
        video: videos[i],
        isActive: isActive && i == currentPage,
        onNeedLogin: onNeedLogin,
      ),
    );
  }
}

// مشغل الفيديو
class VideoTile extends StatefulWidget {
  final Map<String, dynamic> video;
  final bool isActive;
  final VoidCallback onNeedLogin;

  const VideoTile({
    super.key,
    required this.video,
    required this.isActive,
    required this.onNeedLogin,
  });

  @override
  State<VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<VideoTile> {
  VideoPlayerController? controller;

  bool liked = false;
  bool busy = false;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    initializeVideo();
  }

  Future<void> initializeVideo() async {
    final url = widget.video['video_url'] as String?;

    if (url == null || url.isEmpty) {
      setState(() => failed = true);
      return;
    }

    final player = VideoPlayerController.networkUrl(Uri.parse(url));
    controller = player;

    try {
      await player.initialize();

      if (!mounted) return;

      await player.setLooping(true);

      if (widget.isActive) {
        await player.play();
      } else {
        await player.pause();
      }

      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void didUpdateWidget(covariant VideoTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isActive != widget.isActive) {
      updatePlayback();
    }
  }

  Future<void> updatePlayback() async {
    final player = controller;

    if (player == null || !player.value.isInitialized) return;

    try {
      if (widget.isActive) {
        await player.play();
      } else {
        await player.pause();
      }
    } catch (_) {}
  }

  Future<void> toggleLike() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      widget.onNeedLogin();
      return;
    }

    if (busy) return;

    setState(() => busy = true);

    try {
      final videoId = widget.video['id'];

      final existing = await supabase
          .from('video_likes')
          .select('id')
          .eq('video_id', videoId)
          .eq('user_id', user.id)
          .maybeSingle();

      if (existing == null) {
        await supabase.from('video_likes').insert({
          'video_id': videoId,
          'user_id': user.id,
        });

        if (mounted) setState(() => liked = true);
      } else {
        await supabase
            .from('video_likes')
            .delete()
            .eq('id', existing['id']);

        if (mounted) setState(() => liked = false);
      }
    } catch (_) {
      if (mounted) {
        await showVyroMessage(
          context,
          title: 'تعذر تسجيل الإعجاب',
          message: 'حدث خطأ أثناء تسجيل إعجابك. حاول مرة أخرى.',
          type: VyroMessageType.error,
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final caption = widget.video['caption'] ?? '';

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(color: const Color(0xFF15102D)),

        if (c != null && c.value.isInitialized)
          GestureDetector(
            onTap: () {
              if (c.value.isPlaying) {
                c.pause();
              } else if (widget.isActive) {
                c.play();
              }
              setState(() {});
            },
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: c.value.size.width,
                height: c.value.size.height,
                child: VideoPlayer(c),
              ),
            ),
          ),

        if (failed)
          const Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 55,
              color: Colors.white54,
            ),
          )
        else if (c == null || !c.value.isInitialized)
          const Center(
            child: CircularProgressIndicator(color: cyan),
          ),

        Positioned(
          left: 16,
          right: 85,
          bottom: 112,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '@${widget.video['user_name'] ?? 'vyro_user'}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                caption.toString(),
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),

        Positioned(
          right: 18,
          bottom: 125,
          child: Column(
            children: [
              IconButton(
                onPressed: toggleLike,
                icon: Icon(
                  liked ? Icons.favorite : Icons.favorite_border,
                  color: liked ? Colors.pink : Colors.white,
                  size: 34,
                ),
              ),
              const Text(
                'إعجاب',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// واجهة إنشاء الفيديو
class CreatePage extends StatelessWidget {
  final bool uploading;
  final VoidCallback onUpload;

  const CreatePage({
    super.key,
    required this.uploading,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.video_call_rounded,
            size: 80,
            color: cyan,
          ),
          const SizedBox(height: 16),
          const Text(
            'أنشئ مقطعك',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: uploading ? null : onUpload,
            icon: const Icon(Icons.upload),
            label: Text(
              uploading ? 'جارٍ الرفع...' : 'اختيار فيديو ورفعه',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'الحد الأقصى 50 MB',
            style: TextStyle(color: Colors.white60),
          ),
        ],
      ),
    );
  }
}

// الملف الشخصي
class ProfilePage extends StatefulWidget {
  final Future<void> Function() onSignOut;

  const ProfilePage({
    super.key,
    required this.onSignOut,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<void> openAuth() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AuthPage(),
      ),
    );

    if (mounted) setState(() {});
  }

  Future<void> openWhatsApp() async {
    final uri = Uri.parse(whatsappUrl);

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        await showVyroMessage(
          context,
          title: 'تعذر فتح واتساب',
          message: 'تأكد من تثبيت واتساب وحاول مرة أخرى.',
          type: VyroMessageType.error,
        );
      }
    } catch (_) {
      if (mounted) {
        await showVyroMessage(
          context,
          title: 'تعذر فتح واتساب',
          message: 'حدث خطأ أثناء فتح رابط الدعم.',
          type: VyroMessageType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundColor: purple,
              child: Icon(Icons.person, size: 52),
            ),
            const SizedBox(height: 16),
            const Text(
              'حسابي في VYRO',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (user == null) ...[
              const Text(
                'أنت تتصفح كزائر',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: openAuth,
                  icon: const Icon(Icons.login),
                  label: const Text('تسجيل الدخول / إنشاء حساب'),
                ),
              ),
            ] else ...[
              Text(user.email ?? 'حساب VYRO'),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: widget.onSignOut,
                  icon: const Icon(Icons.logout),
                  label: const Text('تسجيل الخروج'),
                ),
              ),
            ],

            const SizedBox(height: 30),
            const Divider(color: Color(0xFF34344A)),
            const SizedBox(height: 18),

            const Text(
              'حقوق الملكية والتطوير',
              style: TextStyle(
                color: cyan,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'تطوير وإدارة',
              style: TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 5),
            const Text(
              ownerName,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '© 2026 علاوي ال حمادي\nجميع الحقوق محفوظة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 22),

            OutlinedButton.icon(
              onPressed: openWhatsApp,
              icon: const Icon(
                Icons.chat,
                color: Colors.greenAccent,
              ),
              label: const Text('واتساب الدعم والشكاوى'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: openWhatsApp,
              child: const Text(
                supportNumber,
                style: TextStyle(
                  color: cyan,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
