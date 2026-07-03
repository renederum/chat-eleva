## Why

The chat app needs user registration to onboard new users. Currently the app is a blank Flutter counter template — no auth flow, no pages, no routing. The first step toward a functional chat application is allowing users to create an account.

## What Changes

- Add `flutter_bloc`, `go_router`, `equatable`, `get_it`, `dio`, and `dartz` dependencies to `pubspec.yaml`
- Create a `RegistrationPage` with form fields (username, email, display name, password, confirm password) and validation
- Create an `AuthBloc` to manage registration state (submitting, success, failure)
- Create a REST-based `AuthRepository` that calls a registration endpoint
- Define `UserEntity` in domain layer
- Set up `GoRouter` with a route to the registration page as the initial screen
- Write unit tests for `AuthBloc` and widget tests for `RegistrationPage`

## Capabilities

### New Capabilities
- `user-registration`: Account creation via a registration form with client-side validation, submission to a REST API, and navigation to the main app on success

### Modified Capabilities

- (none — this is the first capability)

## Impact

- `pubspec.yaml`: new dependencies added
- `lib/main.dart`: replace default counter app with go_router-based app starting at registration page
- New files under `lib/presentation/pages/`, `lib/presentation/blocs/`, `lib/domain/repositories/`, `lib/domain/entities/`, `lib/data/repositories/`, `lib/data/models/`, `lib/data/datasources/`
