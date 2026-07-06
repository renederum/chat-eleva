# One-to-One Chat

## Purpose
Provide real-time one-to-one messaging between two users via XMPP, accessible from the chat list or contacts page.

## Requirements

### Requirement: Chat page displays real-time message history
The system SHALL provide a chat page at `/chat/:jid` that displays all messages sent and received during the current session with the specified contact, in chronological order.

#### Scenario: Chat page shows messages
- **WHEN** the user navigates to `/chat/<jid>`
- **THEN** the system SHALL display all session messages with that contact, newest at the bottom, with a scrollable list

#### Scenario: Empty chat state
- **WHEN** the user navigates to `/chat/<jid>` and no messages exist yet
- **THEN** the system SHALL display an empty message area with the text "No messages yet. Say hello!"

#### Scenario: Auto-scroll to newest
- **WHEN** a new message is added (sent or received)
- **THEN** the list SHALL auto-scroll to show the newest message

### Requirement: Send text messages
The system SHALL allow the user to type and send a text message to the contact. Messages SHALL be sent via XMPP MessageStanza with type CHAT.

#### Scenario: Send button sends message
- **WHEN** the user types text and taps the send button
- **THEN** the system SHALL send the message via XMPP, add it to the local message list, and clear the input field

#### Scenario: Empty input disabled
- **WHEN** the text input field is empty
- **THEN** the send button SHALL be disabled

#### Scenario: Send on Enter
- **WHEN** the user presses Enter/Submit on the keyboard with non-empty text
- **THEN** the system SHALL send the message (same as tapping send)

### Requirement: Receive messages in real time
The system SHALL listen for incoming XMPP messages and display them in the chat page in real time, without requiring a page refresh.

#### Scenario: Incoming message appears immediately
- **WHEN** the XMPP server delivers a message from the chat contact
- **THEN** the system SHALL append it to the message list immediately

#### Scenario: Outgoing message appears immediately
- **WHEN** the user sends a message
- **THEN** the outgoing message SHALL appear immediately in the list (optimistic UI)

### Requirement: Chat page app bar
The chat page SHALL have an app bar showing the contact's display name or username, with a back button to navigate to the home page.

#### Scenario: App bar shows contact name
- **WHEN** the chat page opens
- **THEN** the app bar SHALL display the contact's display name (or username if no display name) and a back button

#### Scenario: Back button navigates to home
- **WHEN** the user taps the back button
- **THEN** the system SHALL navigate to `/home`

### Requirement: Contacts page navigation to chat
The system SHALL allow users to navigate from the contacts page to a chat with a contact by tapping on a contact tile.

#### Scenario: Tap contact opens chat
- **WHEN** the user taps a contact on the contacts page
- **THEN** the system SHALL navigate to `/chat/<jid>`
