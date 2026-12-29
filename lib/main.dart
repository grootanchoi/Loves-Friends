import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account.dart';
import 'design.dart';
import 'discovery.dart';
import 'models.dart';
import 'social.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  const url = String.fromEnvironment('SUPABASE_URL'),
      key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  SupabaseClient? db;
  if (url.isNotEmpty && key.isNotEmpty) {
    await Supabase.initialize(url: url, publishableKey: key);
    db = Supabase.instance.client;
  }
  runApp(LoveFriendApp(prefs: await SharedPreferences.getInstance(), db: db));
}

class LoveFriendApp extends StatelessWidget {
  const LoveFriendApp({super.key, required this.prefs, this.db});
  final SharedPreferences prefs;
  final SupabaseClient? db;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Love & Friend',
    theme: appTheme(),
    home: db == null
        ? Home(prefs: prefs)
        : StreamBuilder<AuthState>(
            stream: db!.auth.onAuthStateChange,
            builder: (c, s) {
              final id = db!.auth.currentUser?.id;
              return id == null
                  ? AuthPage(db: db!)
                  : Home(key: ValueKey(id), prefs: prefs, db: db);
            },
          ),
  );
}

class Home extends StatefulWidget {
  const Home({super.key, required this.prefs, this.db});
  final SharedPreferences prefs;
  final SupabaseClient? db;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final AppStore store;
  late Future<void> ready;
  int page = 0;
  bool busy = false, refreshing = false;
  Timer? timer;
  static const titles = ['Khám phá', 'Kết nối', 'Tin nhắn', 'Hồ sơ'];
  static const icons = [
    Icons.explore_outlined,
    Icons.favorite_border_rounded,
    Icons.chat_bubble_outline_rounded,
    Icons.person_outline_rounded,
  ];
  @override
  void initState() {
    super.initState();
    store = AppStore(widget.prefs, widget.db);
    ready = store.load();
    if (store.online) {
      timer = Timer.periodic(
        const Duration(seconds: 8),
        (_) => refreshOnline(),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void redraw() {
    if (mounted) setState(() {});
  }

  Future<void> refreshOnline() async {
    if (busy || refreshing || store.me == null) return;
    refreshing = true;
    try {
      await store.refresh();
      redraw();
    } catch (_) {
      /* Keep the current view until the next refresh. */
    } finally {
      refreshing = false;
    }
  }

  void notify(String t) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(t), duration: const Duration(seconds: 2)),
        );
    }
  }

  Future<void> choose(Person p, bool like) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final mutual = await store.choose(p, like);
      if (!mounted) return;
      redraw();
      if (mutual) {
        final open = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            backgroundColor: paper,
            contentPadding: const EdgeInsets.fromLTRB(24, 30, 24, 6),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Avatar(store.me!.photo, size: 60),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.favorite, color: rose),
                    ),
                    Avatar(p.photo, size: 60),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  'Hai bạn đã tương hợp!',
                  textAlign: TextAlign.center,
                  style: serif(25),
                ),
                const SizedBox(height: 10),
                Text(
                  'Bạn và ${p.name} đã thích nhau.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Khám phá tiếp'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Nhắn tin'),
              ),
            ],
          ),
        );
        if (open == true && mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChatPage(store, p)),
          );
        }
      } else if (like) {
        notify('Đã gửi lượt thích cho ${p.name}.');
      }
    } catch (_) {
      notify('Chưa thể cập nhật. Vui lòng thử lại.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget profile() {
    final p = store.me!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Hồ sơ của tôi', style: serif(34)),
              const SizedBox(height: 24),
              Center(child: Avatar(p.photo, size: 100)),
              const SizedBox(height: 12),
              Text(
                '${p.name}, ${p.age}',
                textAlign: TextAlign.center,
                style: serif(27),
              ),
              Text(
                p.city,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 15),
              Center(
                child: FilledButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProfileEditor(store)),
                    );
                    redraw();
                  },
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Chỉnh sửa hồ sơ'),
                ),
              ),
              const SizedBox(height: 20),
              Details(p),
              const SizedBox(height: 18),
              if (!store.online)
                const Text(
                  'Chế độ trải nghiệm · Hồ sơ mẫu và tin nhắn được lưu trên thiết bị.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              if (store.online)
                TextButton(
                  onPressed: () => store.client!.auth.signOut(),
                  child: const Text('Đăng xuất'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: ready,
    builder: (c, snap) {
      if (snap.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snap.hasError) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Chưa tải được dữ liệu.'),
                TextButton(
                  onPressed: () => setState(() => ready = store.load()),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        );
      }
      if (store.me == null) return ProfileEditor(store, onCreated: redraw);
      final wide = MediaQuery.sizeOf(c).width >= 760;
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Container(
                height: wide ? 74 : 58,
                decoration: const BoxDecoration(
                  color: white,
                  border: Border(bottom: BorderSide(color: line)),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: wide ? 36 : 18),
                      child: Row(
                        children: [
                          if (wide)
                            const Brand()
                          else
                            const Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Brand(),
                                ),
                              ),
                            ),
                          if (wide) const Spacer(),
                          if (wide) ...[
                            for (var i = 0; i < 3; i++)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: TextButton.icon(
                                  onPressed: () => setState(() => page = i),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    backgroundColor: page == i ? pale : null,
                                    foregroundColor: page == i ? rose : muted,
                                  ),
                                  icon: Icon(icons[i], size: 18),
                                  label: Text(titles[i]),
                                ),
                              ),
                            const Spacer(),
                          ],
                          InkWell(
                            borderRadius: BorderRadius.circular(30),
                            onTap: () => setState(() => page = 3),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Row(
                                children: [
                                  Avatar(store.me!.photo, size: 34),
                                  if (wide) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      'Hồ sơ',
                                      style: TextStyle(
                                        color: page == 3 ? rose : ink,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: switch (page) {
                  0 => Discovery(
                    store: store,
                    busy: busy,
                    onChoose: choose,
                    onSave: (p) async {
                      await store.bookmark(p);
                      redraw();
                      notify(
                        store.saved.contains(p.id)
                            ? 'Đã lưu hồ sơ ${p.name}.'
                            : 'Đã bỏ lưu hồ sơ.',
                      );
                    },
                    onChange: redraw,
                  ),
                  1 || 2 => Connections(
                    store,
                    key: ValueKey(page),
                    inbox: page == 2,
                    refresh: redraw,
                  ),
                  _ => profile(),
                },
              ),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: line)),
                ),
                child: NavigationBar(
                  backgroundColor: white,
                  indicatorColor: pale,
                  height: 60,
                  selectedIndex: page,
                  onDestinationSelected: (i) => setState(() => page = i),
                  destinations: [
                    for (var i = 0; i < 4; i++)
                      NavigationDestination(
                        icon: Icon(icons[i], color: muted, size: 21),
                        selectedIcon: Icon(icons[i], color: rose, size: 21),
                        label: titles[i],
                      ),
                  ],
                ),
              ),
      );
    },
  );
}
