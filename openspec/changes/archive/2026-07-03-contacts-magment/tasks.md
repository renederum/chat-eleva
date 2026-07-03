## 1. Domain Layer

- [x] 1.1 Create `ContactEntity` in `domain/entities/contact_entity.dart`

## 2. XMPP Roster Service

- [x] 2.1 Add `getRoster()`, `addRosterContact(jid, name)`, and `rosterStream` to `XmppService` using `RosterManager`

## 3. Contacts Repository

- [x] 3.1 Create `ContactsRepository` interface in `domain/repositories/contacts_repository.dart`
- [x] 3.2 Create `ContactsRepositoryImpl` in `data/repositories/` delegating to `XmppService` roster methods

## 4. Contacts Bloc

- [x] 4.1 Create `contacts_event.dart` with `LoadContacts`, `AddContact` events
- [x] 4.2 Create `contacts_state.dart` with `ContactsInitial`, `ContactsLoaded`, `ContactsFailure` states
- [x] 4.3 Create `contacts_bloc.dart` with handlers for load (calls roster) and add (calls roster add)

## 5. Contacts Page

- [x] 5.1 Create `contacts_page.dart` with horizontal "New contact" action tile, contact list from bloc state, and a modal dialog (`AlertDialog`) with a username text field for adding contacts

## 6. Navigation & DI

- [x] 6.1 Add `/contacts` route to GoRouter in `main.dart`
- [x] 6.2 Add FAB to `HomePage` that navigates to `/contacts`
- [x] 6.3 Register `ContactsRepository`, `ContactsRepositoryImpl`, and `ContactsBloc` in `injection.dart`
