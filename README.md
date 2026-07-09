# chat_eleva

A Flutter chat application built with Clean Architecture, using XMPP (ejabberd) for messaging and REST API for registration.

## Stack

- **Flutter** (SDK ^3.12.2)
- **Clean Architecture**: `core/` → `data/` → `domain/` → `presentation/`
- **State**: `flutter_bloc` + `equatable`
- **Routing**: `go_router`
- **DI**: `get_it` (manual, no codegen)
- **Networking**: `dio` (REST), `xmpp_stone` (XMPP)
- **Error handling**: `dartz` `Either<Failure, T>`
- **Testing**: `flutter_test`, `bloc_test`, `mocktail`

## Getting started

1. Copy `.env.example` to `.env` and configure your settings.
2. Start the ejabberd server:
   ```
   docker compose up -d
   ```
3. Install dependencies:
   ```
   flutter pub get
   ```
4. Run the app:
   ```
   flutter run
   ```

## Development commands

| Command | Description |
|---------|-------------|
| `flutter pub get` | Install dependencies |
| `flutter analyze` | Lint + static analysis |
| `flutter test` | Run all tests |
| `flutter test <path>` | Run a single test file |
| `flutter run` | Run the app |

## What's implemented

- Registration (ejabberd REST API)
- Login (XMPP SASL auth)
- Contact roster (XMPP)
- Routing (login → home → contacts)
- Chat/messaging — not yet
- MAM history sync — not yet
- File transfer / media — not yet
- Push notifications — not yet
- E2E encryption — not yet
