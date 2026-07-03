## Context

The app (Chat Eleva) is a Flutter XMPP chat client using BLoC pattern, GoRouter, and clean architecture. Currently only auth (login/registration) exists. The home page shows a welcome message. No contacts infrastructure exists yet.

## Goals / Non-Goals

**Goals:**
- Add a floating action button on the home page to navigate to a contacts page
- Create a contacts page with an "Add contact" horizontal action tile at the top and a scrollable list of contacts below
- Follow the existing BLoC + clean architecture patterns (bloc with events/states, repository, datasource)
- Wire everything through GoRouter and get_it DI

**Non-Goals:**
- Contact detail/edit/view pages
- Contact search or filtering
- Phone/device contact integration

## Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Contact entity | New `ContactEntity` in `domain/entities/` | Clean architecture; follows existing `UserEntity` pattern |
| Route path | `/contacts` | Simple, follows existing route naming convention |
| FAB on home page | `floatingActionButton` on `HomePage` Scaffold | Standard Flutter pattern; minimal code change |
| Contacts source | XMPP roster via `xmpp_stone`'s `RosterManager` | Contacts live on the ejabberd server; roster is the source of truth |
| Roster access | Extend `XmppService` with `getRoster()`, `addRosterContact()`, stream | Reuses the existing authenticated connection; avoids a separate connection |
| Architecture | `ContactsBloc → ContactsRepository → XmppService (RosterManager)` | Follows existing clean architecture + BLoC pattern |
| Add-contact UI | Modal dialog (`AlertDialog`) with a single text field for username | Simple, standard Flutter pattern; no separate route needed |
| JID construction | `username@<xmppDomain>` using `ServerConfig.xmppDomain` | Users only know usernames, not full JIDs; domain is configured |

## Risks / Trade-offs

- **XMPP connection required** → Contacts page only works when connected. Should handle offline gracefully in future.
- **RosterManager lifecycle** → Must be initialized after connection is ready. The existing `XmppService` holds the connection, so roster access will be gated on `isConnected`.
- **Minimalist UI** → No error/empty/loading states for first iteration. Can be enhanced later.
- **Presence subscription** → Adding a roster item also sends a presence subscription. This is standard XMPP behavior.
