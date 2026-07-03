## Context

The app is a fresh Flutter project with zero business logic. ARCHITECTURE.md prescribes Clean Architecture + BLoC pattern with XMPP for messaging and REST for auth. Ejabberd is configured via Docker Compose (port 5280 for HTTP API, admin user `admin@localhost`). The first feature to build is user registration via the ejabberd admin API.

## Goals / Non-Goals

**Goals:**
- Provide a registration form with validation (username and password)
- Register users via the ejabberd admin REST API (`POST /api/register` with payload `{user, host, password}`)
- Manage registration flow state via BLoC pattern (idle, loading, success, failure)
- Navigate to a placeholder home page on successful registration
- Write unit tests for the AuthBloc and widget tests for the registration page

**Non-Goals:**
- User login (will be a separate change)
- XMPP connection setup
- Password reset or email verification
- OAuth or social login
- Persistent session management

## Decisions

1. **Ejabberd admin API over separate auth service**: Use the ejabberd server's built-in `/api/register` endpoint (port 5280) instead of a standalone auth backend. Rationale: ejabberd is already deployed via Docker, its admin API supports user registration, and it eliminates the need for a separate auth service. Basic auth with the ejabberd admin credentials (`admin@localhost` / `admin`) is used. The payload format follows ejabberd's API: `{"user": "<username>", "host": "localhost", "password": "<password>"}`.

2. **AuthBloc over Cubit**: Use full BLoC (events + states) instead of Cubit. Rationale: registration has distinct events (form submission, field changes) that map cleanly to BLoC events, and the architecture already standardizes on BLoC.

3. **GoRouter for navigation**: Use `go_router` for declarative routing as specified in ARCHITECTURE.md. Initial route is registration page; on success, navigate to `/home`.

4. **get_it for DI**: Service locator pattern for dependency injection. AuthBloc receives AuthRepository via constructor injection.

5. **Derived entity fields from ejabberd response**: The ejabberd API returns only `{user, host}`. The `UserEntity` derives all fields from the username: `id` as `username@localhost`, `email` as `username@localhost`, `displayName` as `username`. No auth token is returned — the token field is left empty.

## Risks / Trade-offs

- **Admin credentials in app**: The ejabberd admin credentials are embedded in the client code. In production, a proxy backend should handle the API call to avoid exposing admin credentials.
- **No token-based auth**: ejabberd doesn't return an auth token on registration. Full auth will require XMPP SASL connection in a future change.
- **Error format variance**: ejabberd may return errors as strings or JSON. Error parsing handles both but may need adjustment.
- **No login page yet**: After registration, user is navigated to home. A logout without login capability leaves the user stranded.
