import 'package:equatable/equatable.dart';

class MessageEntity extends Equatable {
  final String id;
  final String fromJid;
  final String toJid;
  final String body;
  final DateTime timestamp;
  final bool isOutgoing;

  const MessageEntity({
    required this.id,
    required this.fromJid,
    required this.toJid,
    required this.body,
    required this.timestamp,
    required this.isOutgoing,
  });

  @override
  List<Object?> get props => [id, fromJid, toJid, body, timestamp, isOutgoing];
}
