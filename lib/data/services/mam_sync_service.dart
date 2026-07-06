import 'dart:async';

import '../../core/xmpp/xmpp_service.dart';
import '../../domain/entities/message_entity.dart';
import '../datasources/local_message_datasource.dart';
import '../models/message_model.dart';

class MamSyncService {
  final XmppService _xmppService;
  final LocalMessageDataSource _localDataSource;
  StreamSubscription<MessageEntity>? _mamSub;

  MamSyncService(this._xmppService, this._localDataSource);

  void startListening() {
    _mamSub?.cancel();
    _mamSub = _xmppService.mamMessageStream.listen(_onMamMessage);
  }

  void stopListening() {
    _mamSub?.cancel();
    _mamSub = null;
  }

  Future<void> _onMamMessage(MessageEntity message) async {
    final partnerJid = message.isOutgoing ? message.toJid : message.fromJid;
    final model = MessageModel.fromEntity(message, partnerJid);
    await _localDataSource.insertMessage(model);
  }

  Future<void> syncForContact(String jid) async {
    if (!_xmppService.isMamAvailable) return;
    final currentJid = _xmppService.currentUserJid ?? '';
    final contactJid = jid != currentJid ? jid : null;
    _xmppService.queryMamByTime(jid: contactJid);
  }

  Future<void> syncOlderMessages({
    required String jid,
    required String beforeId,
  }) async {
    if (!_xmppService.isMamAvailable) return;
    _xmppService.queryMamById(
      beforeId: beforeId,
      jid: jid,
    );
  }

  Future<void> syncRecentConversations() async {
    if (!_xmppService.isMamAvailable) return;
    _xmppService.queryMamByTime(
      start: DateTime.now().subtract(const Duration(days: 7)),
    );
  }
}
