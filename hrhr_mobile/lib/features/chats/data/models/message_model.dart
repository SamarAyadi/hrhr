enum MessageType { text, voice, image }

/// A single message inside a conversation thread.
class MessageModel {
  const MessageModel({
    required this.id,
    required this.isMine,
    required this.type,
    this.text,
    this.voiceDurationDisplay,
    required this.timeDisplay,
    this.dateSeparator,
  });

  final String id;

  /// [true] = sent by the current user (right-aligned gradient bubble).
  final bool isMine;
  final MessageType type;
  final String? text;

  /// Formatted voice duration, e.g. "0:07".
  final String? voiceDurationDisplay;

  /// Formatted send time, e.g. "09:25 AM".
  final String timeDisplay;

  /// If non-null, a date chip (e.g. "Today") is rendered above this message.
  final String? dateSeparator;

  bool get isText => type == MessageType.text;
  bool get isVoice => type == MessageType.voice;
  bool get isImage => type == MessageType.image;
}
