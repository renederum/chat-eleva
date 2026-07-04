import 'dart:async';

import 'package:xmpp_stone/xmpp_stone.dart';

import '../../domain/entities/contact_entity.dart';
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

  String? get currentUserJid {
    final conn = _connection;
    if (conn == null) return null;
    return conn.fullJid.userAtDomain;
  }
}
