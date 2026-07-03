import 'dart:io' show Platform;

import 'package:flutter_dotenv/flutter_dotenv.dart';

class ServerConfig {
  ServerConfig._();

  static String get baseUrl {
    final env = dotenv.env['SERVER_URL'];
    if (env != null && env.isNotEmpty) return env;
    if (Platform.isAndroid) return 'http://10.0.2.2:5280';
    return 'http://localhost:5280';
  }

  static String get xmppDomain {
    return dotenv.env['XMPP_DOMAIN'] ?? 'localhost';
  }

  static String get host {
    final env = dotenv.env['XMPP_HOST'];
    if (env != null && env.isNotEmpty) return env;
    if (Platform.isAndroid) return '10.0.2.2';
    return 'localhost';
  }

  static int get xmppPort {
    final env = dotenv.env['XMPP_PORT'];
    if (env != null && env.isNotEmpty) return int.parse(env);
    return 5222;
  }

  static String get adminUsername {
    return dotenv.env['ADMIN_USERNAME'] ?? 'admin@localhost';
  }

  static String get adminPassword {
    return dotenv.env['ADMIN_PASSWORD'] ?? 'admin';
  }
}
