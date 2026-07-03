# AGENTS.md — chat_eleva

## Stack

- **Flutter** (SDK ^3.12.2), single app package (not a monorepo).
- **Clean Architecture**: `core/` → `data/` → `domain/` → `presentation/`.
- **State**: `flutter_bloc` 9.x + `equatable`.
- **Routing**: `go_router`.
- **DI**: manual `get_it` (no codegen — no build_runner, freezed, injectable, or json_serializable).
- **Networking**: `dio` for REST (ejabberd API), `xmpp_stone` for XMPP.
- **Error handling**: `dartz` `Either<Failure, T>` — `Failure` defined in `lib/domain/repositories/auth_repository.dart`.
- **Testing**: `flutter_test`, `bloc_test`, `mocktail`.

## ARCHITECTURE.md note

`ARCHITECTURE.md` lists many aspirational packages (sqflite, hive, freezed, drift, firebase, etc.) not present in `pubspec.yaml`. Only deps in `pubspec.yaml` are available.

## Development commands

```sh
flutter pub get            # install dependencies
flutter analyze            # lint + static analysis (flutter_lints v6)
flutter test               # all tests
flutter test path/to/test  # single test file
flutter run                # run app
```

## Server (ejabberd XMPP)

```sh
docker compose up -d       # start ejabberd (ports 5222, 5269, 5280)
```

Config: `ejabberd/ejabberd.yml`, REST API at `/api/register`. Admin: `admin@localhost` / `admin`.

## Environment

`.env` is gitignored but bundled as a Flutter asset (listed in `pubspec.yaml` assets). Copy `.env.example` to `.env`. On Android emulator, `ServerConfig` auto-resolves `localhost` → `10.0.2.2`.

## Code conventions

- **Material 3** widgets (`FilledButton`, etc.).
- **BlocProvider** + `context.read`/`context.watch` (no BlocSelector).
- **Mocktail** mocks, not mockito.
- **bloc_test** for bloc unit tests.
- **GoRouter** for navigation — page tests must provide mock route config.

## Testing quirks

- BLoC tests need `registerFallbackValue(Failure(''))` in `setUpAll` when `Failure` is passed to `any()` matchers.
- No real server needed — HTTP is mocked via `MockDio`; XMPP via `MockXmppService`.
- Page widget tests wrap with `BlocProvider.value` + `MaterialApp.router` with stub routes.

## OpenSpec workflow

Use skills for structured changes:
- `openspec-explore` — explore mode before committing to a change.
- `openspec-propose` — generate specs + tasks in one shot.
- `openspec-apply-change` — implement from a change spec.
- `openspec-archive-change` — finalize + archive after implementation.
- `openspec-sync-specs` — sync delta specs to main specs.

## What's implemented vs not

| Done | Area |
|------|------|
| Yes | Registration (ejabberd REST API) |
| Yes | Login (XMPP SASL auth) |
| Yes | Contact roster (XMPP) |
| Yes | Routing (login → home → contacts) |
| No | Chat/messaging |
| No | MAM history sync |
| No | File transfer / media |
| No | Push notifications |
| No | E2E encryption |
