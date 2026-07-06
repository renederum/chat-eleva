import 'dart:async';

import 'package:xmpp_stone/xmpp_stone.dart';

import '../../domain/entities/contact_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../network/server_config.dart';

enum XmppLoginResult { success, invalidCredentials, connectionError, timeout }

class XmppService {
  Connection? _connection;
  XmppAccountSettings? _account;
  RosterManager? _rosterManager;

  Stream<List<Buddy>>? get rosterStream => _rosterManager?.rosterStream;

  List<ContactEntity> getRoster() {
    if (_rosterManager == null) return [];
    return _rosterManager!.getRoster().map(_buddyToContact).toList();
  }

  Future<void> addRosterContact(String jid, String name) async {
    if (_rosterManager == null) return;
    final buddy = Buddy(Jid.fromFullJid(jid));
    buddy.name = name;
    await _rosterManager!.addRosterItem(buddy);
  }

  ContactEntity _buddyToContact(Buddy buddy) {
    final jid = buddy.jid?.userAtDomain ?? '';
    final username = buddy.jid?.local ?? jid.split('@').first;
    return ContactEntity(
      jid: jid,
      username: username,
      displayName: buddy.name,
    );
  }

  Future<XmppLoginResult> login({
    required String username,
    required String password,
    required String host,
    int? port,
  }) async {
    await disconnect();

    final resolvedPort = port ?? ServerConfig.xmppPort;

    _account = XmppAccountSettings(
      username,
      username,
      ServerConfig.xmppDomain,
      password,
      resolvedPort,
      host: host,
    );

    _connection = Connection.getInstance(_account!);

    final completer = Completer<XmppLoginResult>();

    late final StreamSubscription<XmppConnectionState> sub;
    sub = _connection!.connectionStateStream.listen(
      (state) {
        if (state == XmppConnectionState.Ready) {
          _rosterManager = RosterManager.getInstance(_connection!);
          sub.cancel();
          if (!completer.isCompleted) {
            completer.complete(XmppLoginResult.success);
          }
        } else if (state == XmppConnectionState.AuthenticationFailure) {
          sub.cancel();
          if (!completer.isCompleted) {
            completer.complete(XmppLoginResult.invalidCredentials);
          }
        } else if (state == XmppConnectionState.ForcefullyClosed ||
            state == XmppConnectionState.Closed) {
          sub.cancel();
          if (!completer.isCompleted) {
            completer.complete(XmppLoginResult.connectionError);
          }
        }
      },
      onError: (_) {
        sub.cancel();
        if (!completer.isCompleted) {
          completer.complete(XmppLoginResult.connectionError);
        }
      },
    );

    try {
      _connection!.connect();
    } catch (_) {
      sub.cancel();
      if (!completer.isCompleted) {
        completer.complete(XmppLoginResult.connectionError);
      }
    }

    try {
      return await completer.future.timeout(const Duration(seconds: 10));
    } on TimeoutException {
      sub.cancel();
      await disconnect();
      return XmppLoginResult.timeout;
    }
  }

  Future<void> disconnect() async {
    if (_connection != null) {
      if (_account != null) {
        Connection.removeInstance(_account!);
      }
      _connection!.dispose();
      _connection = null;
      _account = null;
    }
  }

  bool get isConnected => _connection?.authenticated ?? false;

  Stream<MessageStanza> get messageStream {
    if (_connection == null) return const Stream.empty();
    return _connection!.inStanzasStream
        .where((s) => s is MessageStanza)
        .cast<MessageStanza>();
  }

  void sendMessage(String toJid, String text) {
    if (_connection == null) return;
    final jid = Jid.fromFullJid(toJid);
    MessageHandler.getInstance(_connection!).sendMessage(jid, text);
  }

  bool get isMamAvailable {
    if (_connection == null) return false;
    return MessageArchiveManager.getInstance(_connection!).enabled;
  }

  void queryMamByTime({
    DateTime? start,
    DateTime? end,
    String? jid,
  }) {
    if (_connection == null) return;
    final jidObj = jid != null ? Jid.fromFullJid(jid) : null;
    MessageArchiveManager.getInstance(_connection!).queryByTime(
      start: start,
      end: end,
      jid: jidObj,
    );
  }

  void queryMamById({
    String? beforeId,
    String? afterId,
    String? jid,
  }) {
    if (_connection == null) return;
    final jidObj = jid != null ? Jid.fromFullJid(jid) : null;
    MessageArchiveManager.getInstance(_connection!).queryById(
      beforeId: beforeId,
      afterId: afterId,
      jid: jidObj,
    );
  }

  Stream<MessageEntity> get mamMessageStream {
    if (_connection == null) return const Stream.empty();
    return _connection!.inStanzasStream
        .where((s) => s is MessageStanza)
        .cast<MessageStanza>()
        .where((s) => _isMamResult(s))
        .map((s) => _parseMamMessage(s));
  }

  bool _isMamResult(MessageStanza stanza) {
    return stanza.children.any((child) {
      final xmlns = child.getAttribute('xmlns')?.value;
      return child.name == 'result' && xmlns == 'urn:xmpp:mam:2';
    });
  }

  MessageEntity _parseMamMessage(MessageStanza stanza) {
    final result = stanza.children.firstWhere(
      (c) => c.name == 'result',
    );
    final forwarded = result.children.firstWhere(
      (c) => c.name == 'forwarded',
      orElse: () => result,
    );
    final message = forwarded.children.firstWhere(
      (c) => c.name == 'message',
      orElse: () => stanza,
    );

    final from = message.getAttribute('from')?.value ??
        stanza.fromJid?.userAtDomain ??
        '';
    final to = message.getAttribute('to')?.value ??
        stanza.toJid?.userAtDomain ??
        '';
    final bodyEl = message.children.where((c) => c.name == 'body').firstOrNull;
    final body = bodyEl?.textValue ?? '';
    final stanzaId = stanza.id;

    final delayEl =
        forwarded.children.where((c) => c.name == 'delay').firstOrNull;
    final stamp = delayEl?.getAttribute('stamp')?.value;
    DateTime timestamp;
    if (stamp != null) {
      timestamp = DateTime.tryParse(stamp) ?? DateTime.now();
    } else {
      timestamp = DateTime.now();
    }

    final currentJid = currentUserJid ?? '';
    final isOutgoing = from == currentJid;

    return MessageEntity(
      id: stanzaId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      stanzaId: stanzaId,
      fromJid: from,
      toJid: to,
      body: body,
      timestamp: timestamp,
      isOutgoing: isOutgoing,
      status: MessageStatus.sent,
    );
  }

  String? get currentUserJid {
    final conn = _connection;
    if (conn == null) return null;
    return conn.fullJid.userAtDomain;
  }
}
