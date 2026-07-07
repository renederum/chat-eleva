# One-to-One Chat

## Purpose
Provide real-time one-to-one messaging between two users via XMPP, accessible from the chat list or contacts page.

## Requirements

### Requirement: Chat page displays real-time message history
The system SHALL provide a chat page at `/chat/:jid` that displays messages with the specified contact, loaded from local persistent storage and supplemented by the MAM archive, in chronological order with pagination.

#### Scenario: Chat page loads persisted messages
- **WHEN** the user navigates to `/chat/<jid>`
- **THEN** the system SHALL load the most recent batch of messages from the local database for that contact, newest at the bottom, with a scrollable list

#### Scenario: Empty chat state
- **WHEN** the user navigates to `/chat/<jid>` and no messages exist locally or on the server
- **THEN** the system SHALL display an empty message area with the text "No messages yet. Say hello!"

#### Scenario: Auto-scroll to newest
- **WHEN** a new message is added (sent or received)
- **THEN** the list SHALL auto-scroll to show the newest message

#### Scenario: Load older messages on scroll to top
- **WHEN** the user scrolls to the top of the message list
- **THEN** the system SHALL load the next batch of older messages from local storage and MAM, prepending them to the list

### Requirement: Send text messages
The system SHALL allow the user to type and send a text message to the contact. Messages SHALL be sent via XMPP MessageStanza with type CHAT. The message SHALL be persisted locally immediately with status `pending`, and updated to `sent` on server acknowledgment.

#### Scenario: Send button persists and sends message
- **WHEN** the user types text and taps the send button
- **THEN** the system SHALL persist the message locally with status `pending`, send it via XMPP, update status to `sent`, and clear the input field

#### Scenario: Send failure shows failed state
- **WHEN** sending a message via XMPP fails
- **THEN** the system SHALL update the message status to `failed` locally, display a failure indicator in the UI, and queue the message for automatic retry

#### Scenario: Empty input disabled
- **WHEN** the text input field is empty
- **THEN** the send button SHALL be disabled

#### Scenario: Send on Enter
- **WHEN** the user presses Enter/Submit on the keyboard with non-empty text
- **THEN** the system SHALL send the message (same as tapping send)

#### Scenario: Retry failed message
- **WHEN** connectivity is restored and the message status is `failed`
- **THEN** the system SHALL attempt to resend the message automatically, updating status to `sent` on success

### Requirement: Receive messages in real time
The system SHALL listen for incoming XMPP messages, persist them to the local database, and display them in the chat page in real time, without requiring a page refresh.

#### Scenario: Incoming message persisted and displayed
- **WHEN** the XMPP server delivers a message from the chat contact
- **THEN** the system SHALL persist it to the local database and append it to the message list immediately

#### Scenario: Outgoing message appears immediately
- **WHEN** the user sends a message
- **THEN** the outgoing message SHALL appear immediately in the list with status `sending` (optimistic UI), then update to `sent` when the server processes it

### Requirement: Message delivery status
The system SHALL display the delivery status of each outgoing message visually with distinct icons for each state.

#### Scenario: Pending indicator
- **WHEN** a message has status `pending`
- **THEN** the system SHALL display a clock icon next to the message

#### Scenario: Sent indicator
- **WHEN** a message has status `sent`
- **THEN** the system SHALL display a single checkmark icon next to the message

#### Scenario: Received indicator
- **WHEN** a message has status `received`
- **THEN** the system SHALL display a double checkmark icon next to the message

#### Scenario: Read indicator
- **WHEN** a message has status `read`
- **THEN** the system SHALL display a blue double checkmark icon next to the message

#### Scenario: Failed indicator with retry action
- **WHEN** a message has status `failed`
- **THEN** the system SHALL display an error icon; tapping it SHALL retry sending the message

#### Scenario: Status updates in real time
- **WHEN** a delivery receipt or chat marker stanza is received for an outgoing message
- **THEN** the system SHALL update the status icon in the UI without requiring a page refresh

### Requirement: Chat page app bar
The chat page SHALL have an app bar showing the contact's display name or username, with a back button to navigate to the home page.

#### Scenario: App bar shows contact name
- **WHEN** the chat page opens
- **THEN** the app bar SHALL display the contact's display name (or username if no display name) and a back button

#### Scenario: Back button navigates to home
- **WHEN** the user taps the back button
- **THEN** the system SHALL navigate to `/home`

### Requirement: Delivery receipt handling
The system SHALL listen for XEP-0184 delivery receipt stanzas and advance message status from `sent` to `received`.

#### Scenario: Receipt advances status
- **WHEN** the XMPP server delivers a delivery receipt stanza (XEP-0184 `<received/>`) referencing an outgoing message
- **THEN** the system SHALL update that message's status from `sent` to `received` in the local database and UI

### Requirement: Chat marker handling
The system SHALL listen for XEP-0333 chat marker stanzas and advance message status from `received` to `read`.

#### Scenario: Read marker advances status
- **WHEN** the XMPP server delivers a chat marker stanza (XEP-0333 `<displayed/>`) referencing a received message
- **THEN** the system SHALL update that message's status from `received` to `read` in the local database and UI

### Requirement: Contacts page navigation to chat
The system SHALL allow users to navigate from the contacts page to a chat with a contact by tapping on a contact tile.

#### Scenario: Tap contact opens chat
- **WHEN** the user taps a contact on the contacts page
- **THEN** the system SHALL navigate to `/chat/<jid>`
