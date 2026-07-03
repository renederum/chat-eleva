## Why

The app currently has no contacts functionality. Users need a way to manage their contacts — view a list of saved contacts and add new ones — to enable future messaging features.

## What Changes

- Add a floating action button (FAB) on the home page that navigates to a new contacts page
- Create a contacts page with:
  - Horizontal action tile at the top with a circle avatar and "New contact" label to trigger adding a contact
  - A scrollable list of existing contacts loaded from the XMPP roster
- Extend `XmppService` with roster operations (fetch roster, add contact to roster, subscribe to presence)
- Create a `ContactsRepository` that wraps roster operations via the existing XMPP connection
- Add a contacts route to GoRouter
- Create a `ContactsBloc` that loads contacts from the XMPP roster on page init and adds new contacts via roster

## Capabilities

### New Capabilities
- `contacts`: View contacts from XMPP roster, add new contacts to roster

### Modified Capabilities

- (none)

## Impact

- `lib/main.dart`: Add `/contacts` route to GoRouter
- `lib/presentation/pages/home_page.dart`: Add FAB to navigate to contacts
- `lib/core/xmpp/xmpp_service.dart`: Add `getRoster()`, `addRosterContact()`, roster stream methods
- New files:
  - `lib/domain/entities/contact_entity.dart` — contact domain model
  - `lib/domain/repositories/contacts_repository.dart` — contacts repository interface
  - `lib/data/repositories/contacts_repository_impl.dart` — implementation using RosterManager
  - `lib/presentation/pages/contacts_page.dart` — contacts list page
  - `lib/presentation/blocs/contacts/contacts_bloc.dart` — contacts state management
  - `lib/presentation/blocs/contacts/contacts_event.dart` — contacts events
  - `lib/presentation/blocs/contacts/contacts_state.dart` — contacts states
- No changes to existing specs
