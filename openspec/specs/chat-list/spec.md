# Chat List

## Purpose
Display the home page as a conversation list showing contacts sorted by recent message activity, allowing users to navigate to one-to-one chats.

## Requirements

### Requirement: Home page displays conversation list
The system SHALL display the home page (`/home`) as a list of conversations after login. Each conversation SHALL represent a contact from the user's roster.

#### Scenario: Home page shows conversations
- **WHEN** the user has contacts with recent messages
- **THEN** the home page SHALL display each contact as a conversation tile with avatar, display name, last message preview, and relative timestamp

#### Scenario: Conversation sorted by recency
- **WHEN** the user receives or sends a new message
- **THEN** that conversation SHALL move to the top of the list

#### Scenario: Empty state when no messages
- **WHEN** the user has no messages with any contact in the current session
- **THEN** the home page SHALL show a message "No conversations yet. Tap + to find contacts."

### Requirement: Conversation tile navigation
Each conversation tile SHALL be tappable and navigate to the one-to-one chat page for that contact.

#### Scenario: Tap conversation opens chat
- **WHEN** the user taps a conversation tile
- **THEN** the system SHALL navigate to `/chat/<jid>` where `<jid>` is the contact's full JID

### Requirement: Loading state while fetching contacts
The home page SHALL show a loading indicator while contacts are being loaded.

#### Scenario: Loading indicator shown
- **WHEN** the home page is loading contacts
- **THEN** the system SHALL display a centered CircularProgressIndicator

### Requirement: FAB to add contacts
The home page SHALL include a FAB to navigate to the contacts page.

#### Scenario: FAB navigates to contacts
- **WHEN** the user taps the FAB on the home page
- **THEN** the system SHALL navigate to `/contacts`

### Requirement: App bar with title and logout
The home page SHALL have an app bar titled "Chat Eleva" with a logout action.

#### Scenario: Logout action
- **WHEN** the user taps the logout icon in the app bar
- **THEN** the system SHALL reset authentication state and navigate to `/login`
