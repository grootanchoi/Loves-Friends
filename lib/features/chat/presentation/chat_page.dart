import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/activity_status.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../data/models/person.dart';
import '../../../l10n/app_localizations.dart';
import '../../safety/presentation/safety_actions.dart';
import '../application/chat_controller.dart';
import 'message_bubble.dart';

class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key, required this.person});

  final Person person;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _draft = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels <= 80) {
      ref.read(chatControllerProvider(widget.person.id).notifier).loadOlder();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final text = _draft.text;
    if (text.trim().isEmpty) return;
    _draft.clear();
    await ref.read(chatControllerProvider(widget.person.id).notifier).send(text);
  }

  String _errorMessage(AppLocalizations l10n, ChatErrorType error) =>
      switch (error) {
        ChatErrorType.loadFailed => l10n.chatLoadError,
        ChatErrorType.sendFailed => l10n.chatSendError,
        ChatErrorType.rateLimited => l10n.rateLimitMessages,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final peerId = widget.person.id;

    ref.listen<ChatState>(chatControllerProvider(peerId), (previous, next) {
      final initialLoaded = (previous?.loading ?? true) && !next.loading;
      final appendedNew =
          !next.loadingOlder &&
          previous != null &&
          !previous.loadingOlder &&
          next.lines.length > previous.lines.length &&
          (previous.lines.isEmpty ||
              next.lines.last.id != previous.lines.last.id);
      if (initialLoaded || appendedNew) _scrollToBottom();
    });

    final chatState = ref.watch(chatControllerProvider(peerId));
    final activity = formatLastActive(l10n, widget.person.lastActiveAt);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Avatar(widget.person.photo, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.person.name,
                    style: serif(21),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (activity != null)
                    Text(
                      activity.label,
                      style: TextStyle(
                        fontSize: 11,
                        color: activity.isOnline ? Colors.green.shade700 : muted,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.safetyActionsTooltip,
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () async {
              final result = await showSafetyActionsSheet(
                context,
                ref,
                person: widget.person,
                isMatched: true,
              );
              if (result != SafetyActionResult.none && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              children: [
                if (chatState.loadingOlder)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.chatLoadingOlder,
                      style: const TextStyle(fontSize: 12, color: muted),
                    ),
                  ),
                Expanded(
                  child: chatState.loading
                      ? const Center(child: CircularProgressIndicator())
                      : chatState.lines.isEmpty
                      ? Center(
                          child: Text(
                            l10n.chatEmptyPrompt(widget.person.name),
                            style: serif(20),
                          ),
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.all(18),
                          itemCount: chatState.lines.length,
                          itemBuilder: (_, i) {
                            final line = chatState.lines[i];
                            return MessageBubble(
                              line: line,
                              onRetry: () => ref
                                  .read(chatControllerProvider(peerId).notifier)
                                  .retry(line.id),
                            );
                          },
                        ),
                ),
                if (chatState.error != null)
                  TextButton(
                    onPressed: () => ref
                        .read(chatControllerProvider(peerId).notifier)
                        .loadInitial(),
                    child: Text(
                      l10n.chatRetryLabel(
                        _errorMessage(l10n, chatState.error!),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _draft,
                          maxLength: 2000,
                          minLines: 1,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: l10n.chatInputHint,
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _send,
                        tooltip: l10n.chatSendTooltip,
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
}
