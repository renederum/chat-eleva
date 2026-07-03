import 'dart:async';

import 'package:xmpp_stone/xmpp_stone.dart';

import '../network/server_config.dart';

enum XmppLoginResult { success, invalidCredentials, connectionError, timeout }

class XmppService {
  Connection? _connection;
  XmppAccountSettings? _account;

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
}
