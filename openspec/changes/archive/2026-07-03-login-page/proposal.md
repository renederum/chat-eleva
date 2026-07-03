## Why

The registration page creates accounts, but users can't log in to use the chat app. Without authentication, there's no way to establish an XMPP session, load contacts, or send messages.

## What Changes

- Add an XMPP client library (`xmpp_stone` or `dart_xmpp`) to `pubspec.yaml`
- Create a `LoginPage` with username + password form fields and validation
- Create an `AuthBloc` that manages login state (idle, submitting, success, failure) — extend or co-exist with the registration bloc
- Implement XMPP-based `AuthRepository` that connects to ejabberd on port 5222 and authenticates via SASL
- Update `GoRouter` to show login page at `/login` as the default route, with navigation to `/register` and `/home`
- Handle error states: wrong credentials, server unreachable, connection timeout
- On successful login, persist the XMPP connection for use by the rest of the app
- Write unit tests for the login bloc and widget tests for the login page

## Capabilities

### New Capabilities
- `user-auth`: XMPP-based authentication flow — login page, credential validation, session establishment, error handling, and post-login navigation

### Modified Capabilities
- `user-registration`: Update the registration page to show a "Already have an account? Log in" link that navigates to `/login`

## Impact

- `pubspec.yaml`: new XMPP library dependency
- `lib/main.dart`: update GoRouter config — add `/login` as default route, `/register` as secondary, keep `/home`
- `lib/presentation/blocs/auth/`: extend or create separate login bloc (events: `LoginSubmitted`, states: `LoginInitial`, `LoginLoading`, `LoginSuccess`, `LoginFailure`)
- `lib/domain/repositories/auth_repository.dart`: add `login` method to the interface
- `lib/data/repositories/auth_repository_impl.dart`: implement XMPP SASL login
- New files: `lib/presentation/pages/login_page.dart`, XMPP service layer
- Registration page: add navigation link to login page
