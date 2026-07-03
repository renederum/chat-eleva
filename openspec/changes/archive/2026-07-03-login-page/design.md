## Context

The app has registration (via ejabberd REST API) but no way for existing users to log in. Authentication must use XMPP SASL on port 5222 — the standard XMPP auth flow — not a REST endpoint. After login, the XMPP connection must be available to the rest of the app for messaging, presence, and contacts.

Current state:
- `AuthBloc` exists but handles registration only
- `AuthRepository` interface has only `register()`
- No XMPP connection management exists
- GoRouter has `/` → register, `/home` → home

## Goals / Non-Goals

**Goals:**
- Users can log in with username + password via XMPP SASL on port 5222
- Login page with validation, loading state, error handling
- XMPP connection persists post-login as a singleton for downstream features
- GoRouter routes: `/login` → default, `/register`, `/home`
- Registration page links to login, login page links to registration

**Non-Goals:**
- No session token persistence across app restarts (future scope)
- No auto-reconnect or connection state machine (future scope)
- No multi-account support

## Decisions

1. **XMPP library: `xmpp_stone`** — Dart-native XMPP client, supports SASL PLAIN/SCRAM, TCP transport, and is actively maintained. Alternative: `dart_xmpp` is less maintained. If `xmpp_stone` has compatibility issues, fall back to a minimal raw-TCP + XML implementation using the `xml` Dart package.

2. **SASL mechanism: SCRAM-SHA-1 with PLAIN fallback** — SCRAM is more secure (no plaintext password on the wire). Both are supported by ejabberd. Prefer SCRAM, fall back to PLAIN if the server doesn't negotiate SCRAM.

3. **Extend existing AuthBloc** — Rather than a separate `LoginBloc`, add login events/states to the existing `AuthBloc`. This avoids duplicate DI registration and keeps auth logic in one place. States: `AuthInitial`, `AuthLoading`, `AuthSuccess`, `AuthFailure(message)`.

4. **XmppService singleton** — A new `XmppService` wrapper class, registered in `get_it`, holds the active XMPP connection. Created on login success, disposed on logout. Other features access it via DI.

5. **Repository pattern** — Add `login()` to `AuthRepository` interface returning `Either<Failure, UserEntity>`. Implementation uses `XmppService` under the hood, keeping the data layer clean.

6. **Connection on main isolate** — XMPP socket runs on the main isolate with a subscription stream for incoming stanzas. For a chat app, this is acceptable; offloading to a background isolate is premature optimization.

## Risks / Trade-offs

- **XMPP library availability** → `xmpp_stone` may not support latest Dart/Flutter. Mitigation: verify early in implementation, have raw-TCP fallback ready.
- **Different auth behavior across platforms** → Port 5222 TCP works on desktop/web but may need special permission on Android/iOS. Mitigation: add `android:usesCleartextTraffic="true"` for dev, document production setup.
- **Connection lifecycle** → If login succeeds but the connection drops immediately, the user sees success then gets stuck. Mitigation: verify session is established and presence is received before emitting success.
