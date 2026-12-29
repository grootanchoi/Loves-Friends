import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'design.dart';
import 'discovery.dart';
import 'models.dart';
import 'store.dart';

class Connections extends StatefulWidget {
  const Connections(
    this.store, {
    super.key,
    required this.inbox,
    required this.refresh,
  });
  final AppStore store;
  final bool inbox;
  final VoidCallback refresh;
  @override
  State<Connections> createState() => _ConnectionsState();
}

class _ConnectionsState extends State<Connections> {
  bool saved = false;
  void chat(Person p) =>
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatPage(widget.store, p)),
      ).then((_) {
        if (mounted) setState(() {});
      });
  @override
  Widget build(BuildContext context) {
    final s = widget.store, inbox = widget.inbox;
    final list = s.profiles
        .where((p) => (saved && !inbox ? s.saved : s.matched).contains(p.id))
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(inbox ? 'Tin nhắn' : 'Kết nối', style: serif(36)),
                const SizedBox(height: 18),
                if (!inbox)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final b in [false, true])
                        ChoiceChip(
                          selected: saved == b,
                          showCheckmark: false,
                          label: Text(
                            b
                                ? 'Đã lưu (${s.saved.length})'
                                : 'Tương hợp (${s.matched.length})',
                          ),
                          onSelected: (_) => setState(() => saved = b),
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                if (list.isEmpty)
                  Container(
                    decoration: panel(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 42,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          inbox
                              ? Icons.forum_outlined
                              : saved
                              ? Icons.bookmark_border
                              : Icons.favorite_border,
                          size: 40,
                          color: rose,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          inbox
                              ? 'Chưa có cuộc trò chuyện'
                              : saved
                              ? 'Chưa lưu hồ sơ nào'
                              : 'Chưa có tương hợp',
                          style: serif(22),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          saved && !inbox
                              ? 'Nhấn Lưu trên hồ sơ bạn muốn xem lại.'
                              : 'Khi hai người cùng thích nhau, bạn có thể bắt đầu trò chuyện.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: muted),
                        ),
                      ],
                    ),
                  ),
                for (final p in list)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: panel(),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      leading: Avatar(p.photo, size: 52),
                      title: Text(p.name, style: serif(20)),
                      subtitle: Text(
                        inbox
                            ? (s.threads[p.id]?.lastOrNull?.text ??
                                  'Mở cuộc trò chuyện')
                            : p.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Icon(
                        inbox
                            ? Icons.chevron_right
                            : Icons.arrow_forward_rounded,
                        color: rose,
                      ),
                      onTap: () => inbox
                          ? chat(p)
                          : showModalBottomSheet(
                              context: context,
                              showDragHandle: true,
                              isScrollControlled: true,
                              builder: (c) => FractionallySizedBox(
                                heightFactor: .84,
                                child: ListView(
                                  padding: const EdgeInsets.all(20),
                                  children: [
                                    Center(child: Avatar(p.photo, size: 88)),
                                    const SizedBox(height: 16),
                                    Details(p),
                                    const SizedBox(height: 12),
                                    if (s.matched.contains(p.id))
                                      FilledButton.icon(
                                        onPressed: () {
                                          Navigator.pop(c);
                                          chat(p);
                                        },
                                        icon: const Icon(
                                          Icons.chat_bubble_outline,
                                        ),
                                        label: const Text('Nhắn tin'),
                                      ),
                                    if (s.saved.contains(p.id))
                                      TextButton(
                                        onPressed: () async {
                                          await s.bookmark(p);
                                          if (c.mounted) Navigator.pop(c);
                                          widget.refresh();
                                        },
                                        child: const Text('Bỏ lưu hồ sơ'),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage(this.store, this.person, {super.key});
  final AppStore store;
  final Person person;
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final draft = TextEditingController(), scroll = ScrollController();
  List<ChatLine> lines = [];
  Timer? timer;
  bool sending = false, loading = true;
  String? error;
  int version = 0;
  @override
  void initState() {
    super.initState();
    read();
    if (widget.store.online) {
      timer = Timer.periodic(const Duration(seconds: 4), (_) => read());
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    draft.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> read() async {
    final ticket = ++version;
    try {
      final next = await widget.store.messages(widget.person.id);
      if (!mounted || ticket != version) return;
      final move = loading || next.length != lines.length;
      widget.store.threads[widget.person.id] = next;
      setState(() {
        lines = List.of(next);
        loading = false;
        error = null;
      });
      if (move) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = 'Chưa tải được tin nhắn.';
          loading = false;
        });
      }
    }
  }

  Future<void> send() async {
    final body = draft.text.trim();
    if (body.isEmpty || sending) return;
    setState(() => sending = true);
    try {
      await widget.store.send(widget.person.id, body);
      if (!mounted) return;
      draft.clear();
      await read();
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Chưa gửi được tin nhắn. Hãy thử lại.');
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          Avatar(widget.person.photo, size: 34),
          const SizedBox(width: 10),
          Text(widget.person.name, style: serif(21)),
        ],
      ),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            children: [
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : lines.isEmpty
                    ? Center(
                        child: Text(
                          'Gửi lời chào tới ${widget.person.name}',
                          style: serif(20),
                        ),
                      )
                    : ListView.builder(
                        controller: scroll,
                        padding: const EdgeInsets.all(18),
                        itemCount: lines.length,
                        itemBuilder: (c, i) {
                          final l = lines[i];
                          return Align(
                            alignment: l.mine
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.sizeOf(c).width * .73,
                              ),
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: l.mine ? rose : white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    l.text,
                                    style: TextStyle(
                                      color: l.mine ? Colors.white : ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${l.time.hour.toString().padLeft(2, "0")}:${l.time.minute.toString().padLeft(2, "0")}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: l.mine ? Colors.white70 : muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              if (error != null)
                TextButton(onPressed: read, child: Text('$error Thử lại')),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: draft,
                        enabled: !sending,
                        maxLength: 2000,
                        minLines: 1,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Viết tin nhắn…',
                          counterText: '',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: sending ? null : send,
                      tooltip: 'Gửi tin nhắn',
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
