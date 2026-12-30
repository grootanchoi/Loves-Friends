import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/chat_line.dart';
import '../../../l10n/app_localizations.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.line, this.onRetry});

  final ChatLine line;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hh = line.time.hour.toString().padLeft(2, '0');
    final mm = line.time.minute.toString().padLeft(2, '0');
    final isSending = line.status == MessageStatus.sending;
    final isFailed = line.status == MessageStatus.failed;

    return Align(
      alignment: line.mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: isFailed ? onRetry : null,
        child: Opacity(
          opacity: isSending ? 0.72 : 1.0,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .73,
            ),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: line.mine ? rose : white,
              borderRadius: BorderRadius.circular(18),
              border: isFailed
                  ? Border.all(color: Colors.redAccent, width: 1.2)
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  line.text,
                  style: TextStyle(color: line.mine ? Colors.white : ink),
                ),
                const SizedBox(height: 3),
                Text(
                  isSending
                      ? l10n.chatStatusSending
                      : isFailed
                      ? l10n.chatStatusFailed
                      : '$hh:$mm',
                  style: TextStyle(
                    fontSize: 10,
                    color: isFailed
                        ? (line.mine ? Colors.amberAccent : Colors.redAccent)
                        : line.mine
                        ? Colors.white70
                        : muted,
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
