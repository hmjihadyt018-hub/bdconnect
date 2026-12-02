import 'package:flutter/material.dart';

void main() => runApp(const BDConnectApp());

const kBlue = Color(0xFF1769AA);
const kLightBlue = Color(0xFFE2EFFA);
const reactions = ['👍', '❤️', '😂', '😮', '😢'];
const reactionNames = ['লাইক', 'ভালোবাসা', 'হাহা', 'ওয়াও', 'দুঃখ'];

// নমুনা ছবি (আসল ছবি আপলোড পরের ধাপে Firebase Storage দিয়ে হবে)
const picColors = [
  [Color(0xFF42A5F5), Color(0xFF1769AA)],
  [Color(0xFFFF8A65), Color(0xFFD84315)],
  [Color(0xFF66BB6A), Color(0xFF1B5E20)],
  [Color(0xFFAB47BC), Color(0xFF4A148C)],
];
const picIcons = [Icons.landscape, Icons.restaurant, Icons.park, Icons.location_city];

String bn(int n) {
  const d = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}

class Post {
  final String name, time, text;
  final int pic;
  final bool mine;
  int react = -1, baseLikes, shares = 0;
  bool saved = false;
  final List<String> comments;
  Post(this.name, this.time, this.text,
      {this.pic = -1, this.mine = false, this.baseLikes = 0, List<String>? comments})
      : comments = comments ?? [];
  int get likes => baseLikes + (react >= 0 ? 1 : 0);
}

class AppState extends ChangeNotifier {
  bool dark = false;
  String myName = 'আমি', bio = 'BD Connect-এ নতুন';
  final posts = <Post>[
    Post('BD Connect', 'এখনই', 'BD Connect-এ আপনাকে স্বাগতম! বন্ধু, পরিবার ও ব্যবসার সঙ্গে যুক্ত থাকুন।',
        pic: 0, baseLikes: 12, comments: ['স্বাগতম!', 'দারুণ উদ্যোগ।']),
    Post('নমুনা ব্যবসায়িক পেজ', '১ ঘণ্টা আগে', 'আজকের বিশেষ মেনু: ঘরোয়া স্বাদের খিচুড়ি ও ইলিশ ভাজা।',
        pic: 1, baseLikes: 8),
    Post('তানভীর', '৩ ঘণ্টা আগে', 'সকালের সবুজ প্রকৃতি। দিনটা সুন্দর হোক সবার।', pic: 2, baseLikes: 21),
  ];
  final requests = <String>['রহিম উদ্দিন', 'সুমাইয়া আক্তার', 'করিম হোসেন'];
  final friends = <String>['তানভীর', 'নাজমা'];
  final notes = <String>['BD Connect-এ স্বাগতম!'];
  final chats = <String, List<String>>{}; // "me:" বা "them:" দিয়ে শুরু

  void _go(VoidCallback f) {
    f();
    notifyListeners();
  }

  void toggleDark() => _go(() => dark = !dark);
  void editProfile(String n, String b) => _go(() {
        myName = n;
        bio = b;
      });
  void addPost(String t, int pic) => _go(() => posts.insert(0, Post(myName, 'এখনই', t, pic: pic, mine: true)));
  void deletePost(Post p) => _go(() => posts.remove(p));
  void setReact(Post p, int r) => _go(() {
        p.react = (p.react == r) ? -1 : r;
        if (p.react >= 0 && !p.mine) notes.insert(0, 'আপনি ${p.name}-এর পোস্টে ${reactions[p.react]} দিয়েছেন');
      });
  void save(Post p) => _go(() => p.saved = !p.saved);
  void share(Post p) => _go(() => p.shares++);
  void comment(Post p, String t) => _go(() => p.comments.add(t));
  void accept(String n) => _go(() {
        requests.remove(n);
        friends.add(n);
        notes.insert(0, '$n এখন আপনার বন্ধু');
      });
  void ignore(String n) => _go(() => requests.remove(n));
  void send(String friend, String t) => _go(() => (chats[friend] ??= []).add('me:$t'));
  void reply(String friend) => _go(() => (chats[friend] ??= []).add('them:ঠিক আছে, পরে কথা হবে 😊'));
}

final app = AppState();

class Live extends StatelessWidget {
  final Widget Function(BuildContext) b;
  const Live(this.b, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: app, builder: (c, _) => b(c));
}

class BDConnectApp extends StatelessWidget {
  const BDConnectApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (c, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BD Connect',
        themeMode: app.dark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: kBlue)),
        darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: kBlue, brightness: Brightness.dark)),
        home: const MainScreen(),
      ),
    );
  }
}

void toast(BuildContext c, String m) => ScaffoldMessenger.of(c)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(m)));

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int i = 0;
  @override
  Widget build(BuildContext context) {
    const pages = [HomePage(), FriendsPage(), VideoPage(), NotesPage(), ProfilePage()];
    return Scaffold(
      appBar: AppBar(
        title: const Text('BD Connect', style: TextStyle(fontWeight: FontWeight.bold, color: kBlue)),
        actions: [
          IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchPage()))),
          IconButton(
              icon: const Icon(Icons.chat_bubble_outline),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatListPage()))),
        ],
      ),
      body: pages[i],
      bottomNavigationBar: Live((c) => NavigationBar(
            selectedIndex: i,
            onDestinationSelected: (x) => setState(() => i = x),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'হোম'),
              NavigationDestination(
                  icon: Badge(
                      isLabelVisible: app.requests.isNotEmpty,
                      label: Text(bn(app.requests.length)),
                      child: const Icon(Icons.people_outline)),
                  selectedIcon: const Icon(Icons.people),
                  label: 'বন্ধু'),
              const NavigationDestination(
                  icon: Icon(Icons.smart_display_outlined), selectedIcon: Icon(Icons.smart_display), label: 'ভিডিও'),
              const NavigationDestination(
                  icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications), label: 'নোটিফিকেশন'),
              const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'প্রোফাইল'),
            ],
          )),
    );
  }
}

class PicBox extends StatelessWidget {
  final int idx;
  final double h;
  const PicBox(this.idx, {super.key, this.h = 200});
  @override
  Widget build(BuildContext context) {
    final k = idx % picColors.length;
    return Container(
      height: h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(colors: picColors[k], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Icon(picIcons[k], size: h / 2.5, color: Colors.white70),
    );
  }
}

// ---------- হোম ----------
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ctrl = TextEditingController();
  int attach = -1, nextPic = 0;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void submit() {
    final t = ctrl.text.trim();
    if (t.isEmpty && attach < 0) return;
    app.addPost(t, attach);
    ctrl.clear();
    setState(() => attach = -1);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Live((c) => ListView(padding: const EdgeInsets.all(12), children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Row(children: [
                  const CircleAvatar(backgroundColor: kLightBlue, child: Icon(Icons.person, color: kBlue)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: TextField(
                          controller: ctrl,
                          minLines: 1,
                          maxLines: 4,
                          decoration: const InputDecoration(hintText: 'আপনার মনে কী চলছে?', border: InputBorder.none))),
                ]),
                if (attach >= 0) ...[
                  PicBox(attach, h: 120),
                  const SizedBox(height: 6),
                ],
                Row(children: [
                  TextButton.icon(
                      onPressed: () => setState(() => attach = (nextPic++) % picColors.length),
                      icon: const Icon(Icons.photo_library, color: Colors.green),
                      label: const Text('ছবি')),
                  if (attach >= 0) TextButton(onPressed: () => setState(() => attach = -1), child: const Text('সরান')),
                  const Spacer(),
                  FilledButton(onPressed: submit, child: const Text('পোস্ট')),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (var s = 0; s < 5; s++)
                GestureDetector(
                  onTap: () => showDialog(
                      context: context,
                      builder: (_) => Dialog(
                          child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                PicBox(s, h: 320),
                                const SizedBox(height: 8),
                                Text(['আপনার স্টোরি', 'রহিম', 'করিম', 'সুমাইয়া', 'বন্ধুরা'][s]),
                              ])))),
                  child: Container(
                    width: 90,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(colors: picColors[s % 4], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
                    alignment: Alignment.bottomCenter,
                    padding: const EdgeInsets.all(8),
                    child: Text(['স্টোরি যোগ', 'রহিম', 'করিম', 'সুমাইয়া', 'বন্ধুরা'][s],
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          for (final p in app.posts) PostCard(p),
        ]));
  }
}

class PostCard extends StatelessWidget {
  final Post p;
  const PostCard(this.p, {super.key});

  void pickReaction(BuildContext c) {
    showModalBottomSheet(
        context: c,
        builder: (_) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  for (var r = 0; r < 5; r++)
                    GestureDetector(
                      onTap: () {
                        app.setReact(p, r);
                        Navigator.pop(c);
                      },
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(reactions[r], style: const TextStyle(fontSize: 34)),
                        Text(reactionNames[r], style: const TextStyle(fontSize: 11)),
                      ]),
                    ),
                ]),
              ),
            ));
  }

  void openComments(BuildContext c) {
    final tc = TextEditingController();
    showModalBottomSheet(
        context: c,
        isScrollControlled: true,
        builder: (_) => Live((ctx) => Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('মন্তব্য', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (p.comments.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('এখনো কোনো মন্তব্য নেই।')),
                Flexible(
                    child: ListView(shrinkWrap: true, children: [
                  for (final m in p.comments)
                    ListTile(
                        dense: true,
                        leading: const CircleAvatar(
                            radius: 14, backgroundColor: kLightBlue, child: Icon(Icons.person, size: 16, color: kBlue)),
                        title: Text(m)),
                ])),
                Row(children: [
                  Expanded(child: TextField(controller: tc, decoration: const InputDecoration(hintText: 'মন্তব্য লিখুন...'))),
                  IconButton(
                      icon: const Icon(Icons.send, color: kBlue),
                      onPressed: () {
                        final t = tc.text.trim();
                        if (t.isEmpty) return;
                        app.comment(p, t);
                        tc.clear();
                      }),
                ]),
              ]),
            )));
  }

  @override
  Widget build(BuildContext context) {
    final liked = p.react >= 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(backgroundColor: kLightBlue, child: Icon(Icons.person, color: kBlue)),
            const SizedBox(width: 10),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(p.time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ])),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'save') {
                  app.save(p);
                  toast(context, p.saved ? 'পোস্ট সংরক্ষিত হয়েছে।' : 'সংরক্ষণ সরানো হয়েছে।');
                } else {
                  app.deletePost(p);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'save', child: Text(p.saved ? 'সংরক্ষণ সরান' : 'পোস্ট সংরক্ষণ')),
                if (p.mine) const PopupMenuItem(value: 'del', child: Text('পোস্ট মুছুন')),
              ],
            ),
          ]),
          if (p.text.isNotEmpty) ...[const SizedBox(height: 10), Text(p.text, style: const TextStyle(fontSize: 15))],
          if (p.pic >= 0) ...[const SizedBox(height: 10), PicBox(p.pic)],
          const SizedBox(height: 10),
          Row(children: [
            Text(liked ? '${reactions[p.react]} ' : '👍 '),
            Text(bn(p.likes)),
            const Spacer(),
            Text('${bn(p.comments.length)}টি মন্তব্য · ${bn(p.shares)}টি শেয়ার',
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
          const Divider(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => app.setReact(p, p.react >= 0 ? p.react : 0),
              onLongPress: () => pickReaction(context),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(liked ? '${reactions[p.react]} ${reactionNames[p.react]}' : '👍 লাইক',
                    style: TextStyle(color: liked ? kBlue : Colors.blueGrey, fontWeight: FontWeight.w600)),
              ),
            ),
            TextButton.icon(
                onPressed: () => openComments(context),
                icon: const Icon(Icons.mode_comment_outlined, size: 18),
                label: const Text('মন্তব্য')),
            TextButton.icon(
                onPressed: () {
                  app.share(p);
                  toast(context, 'শেয়ার গণনা বাড়ানো হয়েছে। আসল শেয়ার পরের ধাপে।');
                },
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text('শেয়ার')),
          ]),
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('টিপ: লাইক বাটন চেপে ধরলে ❤️ 😂 😮 😢 বেছে নেওয়া যায়।',
                  style: TextStyle(fontSize: 10, color: Colors.grey))),
        ]),
      ),
    );
  }
}

// ---------- বন্ধু ----------
class FriendsPage extends StatelessWidget {
  const FriendsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Live((c) => ListView(padding: const EdgeInsets.all(12), children: [
          Text('বন্ধুত্বের অনুরোধ (${bn(app.requests.length)})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (app.requests.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('কোনো নতুন অনুরোধ নেই।')),
          for (final r in app.requests)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const CircleAvatar(backgroundColor: kLightBlue, child: Icon(Icons.person, color: kBlue)),
                    const SizedBox(width: 10),
                    Text(r, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    FilledButton(onPressed: () => app.accept(r), child: const Text('গ্রহণ')),
                    const SizedBox(width: 8),
                    OutlinedButton(onPressed: () => app.ignore(r), child: const Text('বাদ দিন')),
                  ]),
                ]),
              ),
            ),
          const SizedBox(height: 14),
          Text('আপনার বন্ধু (${bn(app.friends.length)})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          for (final f in app.friends)
            Card(
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: kLightBlue, child: Icon(Icons.person, color: kBlue)),
                title: Text(f),
                trailing: IconButton(
                    icon: const Icon(Icons.chat_bubble_outline, color: kBlue),
                    onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ChatPage(f)))),
              ),
            ),
        ]));
  }
}

// ---------- মেসেজ ----------
class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('মেসেজ')),
      body: Live((c) => ListView(children: [
            for (final f in app.friends)
              ListTile(
                leading: const CircleAvatar(backgroundColor: kLightBlue, child: Icon(Icons.person, color: kBlue)),
                title: Text(f),
                subtitle: Text((app.chats[f]?.isNotEmpty ?? false) ? app.chats[f]!.last.split(':').skip(1).join(':') : 'কথা শুরু করুন'),
                onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ChatPage(f))),
              ),
          ])),
    );
  }
}

class ChatPage extends StatefulWidget {
  final String friend;
  const ChatPage(this.friend, {super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final tc = TextEditingController();
  @override
  void dispose() {
    tc.dispose();
    super.dispose();
  }

  void send() {
    final t = tc.text.trim();
    if (t.isEmpty) return;
    app.send(widget.friend, t);
    tc.clear();
    Future.delayed(const Duration(seconds: 1), () => app.reply(widget.friend));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.friend)),
      body: Column(children: [
        Expanded(
          child: Live((c) {
            final msgs = app.chats[widget.friend] ?? [];
            return ListView(padding: const EdgeInsets.all(12), children: [
              for (final m in msgs)
                Align(
                  alignment: m.startsWith('me:') ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                        color: m.startsWith('me:') ? kBlue : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(18)),
                    child: Text(m.split(':').skip(1).join(':'),
                        style: TextStyle(color: m.startsWith('me:') ? Colors.white : Colors.black87)),
                  ),
                ),
            ]);
          }),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              Expanded(
                  child: TextField(
                      controller: tc,
                      onSubmitted: (_) => send(),
                      decoration: const InputDecoration(hintText: 'মেসেজ লিখুন...', border: OutlineInputBorder()))),
              IconButton(icon: const Icon(Icons.send, color: kBlue), onPressed: send),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ---------- সার্চ ----------
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final fr = app.friends.where((f) => q.isNotEmpty && f.contains(q)).toList();
    final ps = app.posts.where((p) => q.isNotEmpty && (p.text.contains(q) || p.name.contains(q))).toList();
    return Scaffold(
      appBar: AppBar(
          title: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => q = v.trim()),
              decoration: const InputDecoration(hintText: 'বন্ধু বা পোস্ট খুঁজুন', border: InputBorder.none))),
      body: Live((c) => ListView(padding: const EdgeInsets.all(12), children: [
        if (q.isNotEmpty && fr.isEmpty && ps.isEmpty) const Text('কিছু পাওয়া যায়নি।'),
        for (final f in fr)
          ListTile(
              leading: const CircleAvatar(backgroundColor: kLightBlue, child: Icon(Icons.person, color: kBlue)),
              title: Text(f)),
        for (final p in ps) PostCard(p),
      ])),
    );
  }
}

// ---------- ভিডিও ----------
class VideoPage extends StatelessWidget {
  const VideoPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(12), children: [
      for (var v = 0; v < 3; v++)
        Card(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(alignment: Alignment.center, children: [
              PicBox(v + 1, h: 170),
              const Icon(Icons.play_circle_fill, size: 56, color: Colors.white),
            ]),
            Padding(padding: const EdgeInsets.all(12), child: Text('নমুনা ভিডিও ${bn(v + 1)}', style: const TextStyle(fontWeight: FontWeight.bold))),
          ]),
        ),
      const Center(child: Text('আসল ভিডিও আপলোড পরের ধাপে।', style: TextStyle(color: Colors.grey, fontSize: 12))),
    ]);
  }
}

// ---------- নোটিফিকেশন ----------
class NotesPage extends StatelessWidget {
  const NotesPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Live((c) => ListView(padding: const EdgeInsets.all(12), children: [
          for (final n in app.notes)
            Card(
                child: ListTile(
                    leading: const CircleAvatar(backgroundColor: kLightBlue, child: Icon(Icons.notifications, color: kBlue)),
                    title: Text(n))),
        ]));
  }
}

// ---------- প্রোফাইল ----------
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void edit(BuildContext c) {
    final n = TextEditingController(text: app.myName), b = TextEditingController(text: app.bio);
    showDialog(
        context: c,
        builder: (ctx) => AlertDialog(
              title: const Text('প্রোফাইল সম্পাদনা'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: n, decoration: const InputDecoration(labelText: 'নাম')),
                TextField(controller: b, decoration: const InputDecoration(labelText: 'বায়ো')),
              ]),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
                FilledButton(
                    onPressed: () {
                      if (n.text.trim().isNotEmpty) app.editProfile(n.text.trim(), b.text.trim());
                      Navigator.pop(ctx);
                    },
                    child: const Text('সংরক্ষণ')),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    return Live((c) {
      final mine = app.posts.where((p) => p.mine).toList();
      final saved = app.posts.where((p) => p.saved).toList();
      return ListView(padding: const EdgeInsets.all(12), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              const CircleAvatar(radius: 40, backgroundColor: kLightBlue, child: Icon(Icons.person, size: 44, color: kBlue)),
              const SizedBox(height: 8),
              Text(app.myName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(app.bio, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                Column(children: [Text(bn(mine.length), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const Text('পোস্ট')]),
                Column(children: [Text(bn(app.friends.length), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const Text('বন্ধু')]),
                Column(children: [Text(bn(saved.length), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const Text('সংরক্ষিত')]),
              ]),
              const SizedBox(height: 8),
              OutlinedButton.icon(onPressed: () => edit(c), icon: const Icon(Icons.edit), label: const Text('প্রোফাইল সম্পাদনা')),
              SwitchListTile(title: const Text('ডার্ক মোড'), value: app.dark, onChanged: (_) => app.toggleDark()),
            ]),
          ),
        ),
        if (saved.isNotEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('সংরক্ষিত পোস্ট', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        for (final p in saved) PostCard(p),
        const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('আমার পোস্ট', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        if (mine.isEmpty) const Text('হোম থেকে প্রথম পোস্ট করুন।'),
        for (final p in mine) PostCard(p),
      ]);
    });
  }
}
