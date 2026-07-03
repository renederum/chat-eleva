## 1. Project Setup

- [x] 1.1 Add `flutter_bloc`, `go_router`, `equatable`, `get_it`, `dio`, and `dartz` to `pubspec.yaml` and run `flutter pub get`
- [x] 1.2 Create empty directory structure under `lib/` (presentation/blocs, presentation/pages, domain/entities, domain/repositories, data/datasources, data/models, data/repositories)

## 2. Domain Layer

- [x] 2.1 Create `lib/domain/entities/user_entity.dart` with fields: id, username, email, displayName, token
- [x] 2.2 Create `lib/domain/repositories/auth_repository.dart` as an abstract class with a `register` method returning a `Future<Either<Failure, UserEntity>>`

## 3. Data Layer

- [x] 3.1 Create `lib/data/models/user_model.dart` with `fromJson`/`toJson` and a `toEntity()` method
- [x] 3.2 Create `lib/data/datasources/auth_remote_datasource.dart` with a REST client (dio) that POSTs to `/api/register`
- [x] 3.3 Create `lib/data/repositories/auth_repository_impl.dart` implementing `AuthRepository` using the remote datasource

## 4. Presentation — AuthBloc

- [x] 4.1 Create `lib/presentation/blocs/auth/auth_event.dart` with events: `RegisterSubmitted`, `AuthReset`
- [x] 4.2 Create `lib/presentation/blocs/auth/auth_state.dart` with states: `AuthInitial`, `AuthLoading`, `AuthSuccess`, `AuthFailure`
- [x] 4.3 Create `lib/presentation/blocs/auth/auth_bloc.dart` extending `Bloc<AuthEvent, AuthState>` that calls `AuthRepository.register`

## 5. Presentation — Pages & Routing

- [x] 5.1 Create `lib/presentation/pages/registration_page.dart` with form fields (username, password), validation, and BlocConsumer for state handling
- [x] 5.2 Create `lib/presentation/pages/home_page.dart` as a placeholder page showing "Welcome, {username}"
- [x] 5.3 Set up GoRouter in `lib/main.dart` with routes: `/` -> registration page, `/home` -> home page; navigate on `AuthSuccess`

## 6. DI Setup

- [x] 6.1 Register `AuthRemoteDatasource`, `AuthRepositoryImpl`, and `AuthBloc` in `get_it` service locator

## 7. Testing

- [x] 7.1 Write unit tests for `AuthBloc` covering all states and events
- [x] 7.2 Write widget tests for `RegistrationPage` covering form validation, submission flow, and error states
- [x] 7.3 Write unit tests for `AuthRepositoryImpl` with mocked HTTP client
