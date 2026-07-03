# 🏗️ Architecture Overview

**Pattern:** Clean Architecture + BLoC (Business Logic Component)

```
lib/
├── core/
│   ├── network/
│   ├── storage/
│   ├── utils/
│   └── constants/
├── data/
│   ├── datasources/      # XMPP, local DB, REST
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/     # interfaces
│   └── usecases/
├── presentation/
│   ├── blocs/
│   ├── pages/
│   └── widgets/
└── main.dart
```

---

# 📦 Dependencies (`pubspec.yaml`)

### XMPP & Networking

| Package      | Purpose                                                  |
| ------------ | -------------------------------------------------------- |
| `xmpp_stone` | XMPP client (Dart-native, supports XMPP/Jabber protocol) |
| `dart_xmpp`  | Alternative if more XEP support is needed                |
| `dio`        | REST calls (auth, media uploads, push registration)      |

### State Management

| Package        | Purpose                               |
| -------------- | ------------------------------------- |
| `flutter_bloc` | BLoC pattern for reactive state       |
| `equatable`    | Value equality for BLoC states/events |

### Local Storage & Database

| Package                  | Purpose                                                  |
| ------------------------ | -------------------------------------------------------- |
| `sqflite`                | Local SQLite for messages, contacts, chats               |
| `hive_flutter`           | Fast key-value store for settings, session tokens        |
| `flutter_secure_storage` | Secure storage for XMPP credentials/tokens               |
| `drift`                  | Type-safe ORM over SQLite (recommended over raw sqflite) |

### Media & Files

| Package                  | Purpose                       |
| ------------------------ | ----------------------------- |
| `image_picker`           | Pick photos/videos            |
| `file_picker`            | Pick documents                |
| `cached_network_image`   | Cache remote images/avatars   |
| `video_player`           | Play video messages           |
| `just_audio`             | Voice message playback        |
| `record`                 | Voice message recording       |
| `flutter_image_compress` | Compress images before upload |

### Notifications

| Package                       | Purpose                                      |
| ----------------------------- | -------------------------------------------- |
| `firebase_messaging`          | Push notifications when app is in background |
| `flutter_local_notifications` | In-app & foreground notifications            |
| `awesome_notifications`       | Rich notifications with reply actions        |

### UI & UX

| Package                | Purpose                                       |
| ---------------------- | --------------------------------------------- |
| `go_router`            | Declarative routing                           |
| `flutter_chat_ui`      | Pre-built WhatsApp-style chat bubbles         |
| `shimmer`              | Loading skeleton screens                      |
| `lottie`               | Animated indicators (typing, delivered, etc.) |
| `emoji_picker_flutter` | Emoji keyboard                                |
| `swipe_to`             | Swipe-to-reply gesture                        |
| `photo_view`           | Pinch-to-zoom image viewer                    |

### Crypto & Security

| Package        | Purpose                                  |
| -------------- | ---------------------------------------- |
| `pointycastle` | E2E encryption (Signal Protocol / OMEMO) |
| `cryptography` | AES-GCM for media encryption             |

### Utilities

| Package              | Purpose                                    |
| -------------------- | ------------------------------------------ |
| `get_it`             | Service locator / dependency injection     |
| `injectable`         | Code generation for `get_it`               |
| `freezed`            | Immutable models + union types             |
| `json_serializable`  | JSON serialization                         |
| `connectivity_plus`  | Network state detection                    |
| `permission_handler` | Camera, mic, contacts, storage permissions |
| `contacts_service`   | Read device contacts to find app users     |
| `intl`               | Date/time formatting, i18n                 |
| `rxdart`             | Reactive streams for XMPP event handling   |

---

# 🔌 XMPP Feature Map (XEPs)

| Feature                   | XEP                    |
| ------------------------- | ---------------------- |
| Basic messaging           | RFC 6120               |
| Multi-User Chat (groups)  | XEP-0045               |
| Message delivery receipts | XEP-0184               |
| Chat state (typing...)    | XEP-0085               |
| Last seen / presence      | XEP-0319               |
| File transfer             | XEP-0363 (HTTP Upload) |
| Push notifications        | XEP-0357               |
| Message archive           | XEP-0313 (MAM)         |
| End-to-end encryption     | XEP-0384 (OMEMO)       |
| Voice/Video calls         | XEP-0215 + WebRTC      |
| User avatars              | XEP-0084               |
| Reactions                 | XEP-0444               |

---

# 🗂️ Core Layer Design

### XMPP Service (Singleton via `get_it`)

```dart
abstract class XmppService {
  Stream<XmppConnectionState> get connectionState;
  Stream<MessageEntity> get incomingMessages;
  Stream<PresenceEntity> get presenceUpdates;
  Stream<TypingState> get typingEvents;

  Future<void> connect(XmppCredentials credentials);
  Future<void> disconnect();
  Future<void> sendMessage(MessageEntity message);
  Future<void> sendPresence(PresenceType type);
  Future<void> sendTypingIndicator(String to, bool isTyping);
}
```

### Repository Pattern

```dart
abstract class ChatRepository {
  Future<List<ChatEntity>> getChats();
  Future<List<MessageEntity>> getMessages(String chatId, {int limit, String? before});
  Future<void> saveMessage(MessageEntity message);
  Future<void> markAsRead(String chatId);
  Stream<MessageEntity> watchMessages(String chatId);
}
```

---

# XMPP Server

- **Ejabberd** — production-grade, supports all XEPs, horizontal scaling

---

# 🚦 Key Architecture Decisions

1. **XMPP over raw TCP**
2. **MAM (XEP-0313)** for message history sync on login — critical for multi-device
3. **HTTP Upload (XEP-0363)** for media — XMPP handles signaling, a REST endpoint handles the actual file bytes
4. **OMEMO encryption** from day one — retrofitting E2E is painful
5. **Drift ORM** over raw sqflite — type-safe queries, migrations, reactive streams
6. **BLoC per feature** — `AuthBloc`, `ChatListBloc`, `MessageBloc`, `CallBloc`, `PresenceBloc`
