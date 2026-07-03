## 1. Setup & Dependencies

- [x] 1.1 Add `xmpp_stone` dependency to `pubspec.yaml` and run `flutter pub get`
- [x] 1.2 Verify `xmpp_stone` compiles with current Dart/Flutter version

## 2. XMPP Service

- [x] 2.1 Create `lib/core/xmpp/xmpp_service.dart` — wrapper class that opens a TCP connection to ejabberd on port 5222
- [x] 2.2 Implement SASL authentication (SCRAM-SHA-1 with PLAIN fallback)
- [x] 2.3 Implement resource binding and session establishment
- [x] 2.4 Register `XmppService` as a lazy singleton in `get_it`

## 3. Domain Layer

- [x] 3.1 Add `login(String username, String password)` method to `AuthRepository` interface returning `Either<Failure, UserEntity>`
- [x] 3.2 Failure types handled via existing `Failure` class with descriptive messages

## 4. Data Layer

- [x] 4.1 Implement `login()` in `AuthRepositoryImpl` using `XmppService`
- [x] 4.2 Map XMPP auth errors to appropriate `Failure` types (invalid credentials, connection error, timeout)

## 5. AuthBloc — Add Login Support

- [x] 5.1 Add `LoginSubmitted` event to `AuthEvent`
- [x] 5.2 Add login handling in `AuthBloc` — calls `AuthRepository.login()`, emits `AuthSuccess` or `AuthFailure`
- [x] 5.3 Ensure registration and login flows coexist without conflict

## 6. Login Page UI

- [x] 6.1 Create `lib/presentation/pages/login_page.dart` with username + password form fields
- [x] 6.2 Add form validation (empty username: "Username is required", empty password: "Password is required")
- [x] 6.3 Add loading state (spinner on submit button) and error display (inline text)
- [x] 6.4 Add "Don't have an account? Register" link that navigates to `/register`

## 7. Routing & Navigation

- [x] 7.1 Update GoRouter to set `/login` as the default route (`/login`)
- [x] 7.2 Add `/register` and `/login` routes
- [x] 7.3 Update registration page: add "Already have an account? Log in" link that navigates to `/login`

## 8. Android Network Config

- [x] 8.1 Add `android:usesCleartextTraffic="true"` to `AndroidManifest.xml` for development

## 9. Tests

- [x] 9.1 Write unit test: login bloc emits `AuthLoading` then `AuthSuccess` on valid credentials
- [x] 9.2 Write unit test: login bloc emits `AuthLoading` then `AuthFailure` on wrong password
- [x] 9.3 Write unit test: login bloc emits `AuthFailure` on connection error and on timeout
- [x] 9.4 Write widget test: login page renders form fields
- [x] 9.5 Write widget test: login page shows validation errors on empty submit
- [x] 9.6 Write widget test: login page shows link to registration page
- [x] 9.7 Write widget test: registration page shows link to login page
