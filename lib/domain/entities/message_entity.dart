import 'package:equatable/equatable.dart';

enum MessageStatus { pending, sent, received, read, failed }

class MessageEntity extends Equatable {
  final String id;
  final String fromJid;
  final String toJid;
  final String body;
  final DateTime timestamp;
  final bool isOutgoing;
  final String? stanzaId;
  final MessageStatus status;

  const MessageEntity({
    required this.id,
    required this.fromJid,
    required this.toJid,
    required this.body,
    required this.timestamp,
    required this.isOutgoing,
    this.stanzaId,
    this.status = MessageStatus.sent,
  });

  MessageEntity copyWith({
    String? id,
    String? fromJid,
    String? toJid,
    String? body,
    DateTime? timestamp,
    bool? isOutgoing,
    String? stanzaId,
    MessageStatus? status,
  }) {
    return MessageEntity(
      id: id ?? this.id,
      fromJid: fromJid ?? this.fromJid,
      toJid: toJid ?? this.toJid,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      isOutgoing: isOutgoing ?? this.isOutgoing,
      stanzaId: stanzaId ?? this.stanzaId,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props =>
      [id, fromJid, toJid, body, timestamp, isOutgoing, stanzaId, status];
}
