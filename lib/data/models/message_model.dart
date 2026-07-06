import '../../domain/entities/message_entity.dart';

class MessageModel {
  final String id;
  final String? stanzaId;
  final String fromJid;
  final String toJid;
  final String partnerJid;
  final String body;
  final int timestamp;
  final int isOutgoing;
  final String status;

  const MessageModel({
    required this.id,
    this.stanzaId,
    required this.fromJid,
    required this.toJid,
    required this.partnerJid,
    required this.body,
    required this.timestamp,
    required this.isOutgoing,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'stanzaId': stanzaId,
      'fromJid': fromJid,
      'toJid': toJid,
      'partnerJid': partnerJid,
      'body': body,
      'timestamp': timestamp,
      'isOutgoing': isOutgoing,
      'status': status,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] as String,
      stanzaId: map['stanzaId'] as String?,
      fromJid: map['fromJid'] as String,
      toJid: map['toJid'] as String,
      partnerJid: map['partnerJid'] as String,
      body: map['body'] as String,
      timestamp: map['timestamp'] as int,
      isOutgoing: map['isOutgoing'] as int,
      status: map['status'] as String,
    );
  }

  factory MessageModel.fromEntity(MessageEntity entity, String partnerJid) {
    return MessageModel(
      id: entity.id,
      stanzaId: entity.stanzaId,
      fromJid: entity.fromJid,
      toJid: entity.toJid,
      partnerJid: partnerJid,
      body: entity.body,
      timestamp: entity.timestamp.millisecondsSinceEpoch,
      isOutgoing: entity.isOutgoing ? 1 : 0,
      status: entity.status.name,
    );
  }

  MessageEntity toEntity() {
    return MessageEntity(
      id: id,
      stanzaId: stanzaId,
      fromJid: fromJid,
      toJid: toJid,
      body: body,
      timestamp: DateTime.fromMillisecondsSinceEpoch(timestamp),
      isOutgoing: isOutgoing == 1,
      status: MessageStatus.values.firstWhere(
        (s) => s.name == status,
        orElse: () => MessageStatus.sent,
      ),
    );
  }
}
