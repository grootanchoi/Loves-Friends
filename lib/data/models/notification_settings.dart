import 'package:flutter/foundation.dart';

@immutable
class NotificationSettings {
  const NotificationSettings({
    this.notifyMatches = true,
    this.notifyMessages = true,
    this.hideMessagePreview = true,
  });

  final bool notifyMatches;
  final bool notifyMessages;
  final bool hideMessagePreview;

  factory NotificationSettings.fromMap(Map<String, dynamic> map) =>
      NotificationSettings(
        notifyMatches: map['notify_matches'] is bool
            ? map['notify_matches'] as bool
            : true,
        notifyMessages: map['notify_messages'] is bool
            ? map['notify_messages'] as bool
            : true,
        hideMessagePreview: map['hide_message_preview'] is bool
            ? map['hide_message_preview'] as bool
            : true,
      );

  Map<String, dynamic> toMap() => {
    'notify_matches': notifyMatches,
    'notify_messages': notifyMessages,
    'hide_message_preview': hideMessagePreview,
  };

  NotificationSettings copyWith({
    bool? notifyMatches,
    bool? notifyMessages,
    bool? hideMessagePreview,
  }) => NotificationSettings(
    notifyMatches: notifyMatches ?? this.notifyMatches,
    notifyMessages: notifyMessages ?? this.notifyMessages,
    hideMessagePreview: hideMessagePreview ?? this.hideMessagePreview,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationSettings &&
          runtimeType == other.runtimeType &&
          notifyMatches == other.notifyMatches &&
          notifyMessages == other.notifyMessages &&
          hideMessagePreview == other.hideMessagePreview;

  @override
  int get hashCode =>
      Object.hash(notifyMatches, notifyMessages, hideMessagePreview);
}
