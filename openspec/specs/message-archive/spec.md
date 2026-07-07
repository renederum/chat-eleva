# Message Archive

## Purpose
Persist all sent and received messages to a local SQLite database, synchronize history via MAM (XEP-0313), and provide offline queue with automatic retry.

## Requirements

### Requirement: Local message persistence
The system SHALL persist all sent and received messages to a local SQLite database so that message history survives app restart and network disconnect.

#### Scenario: Message persisted on send
- **WHEN** the user sends a message
- **THEN** the system SHALL store the message in the local database with status `pending`

#### Scenario: Message persisted on receive
- **WHEN** an incoming XMPP message is received
- **THEN** the system SHALL store the message in the local database with status `sent`

#### Scenario: History survives restart
- **WHEN** the user closes and reopens the app
- **THEN** the system SHALL load previously persisted messages from the local database

### Requirement: MAM history sync
The system SHALL fetch archived messages from the ejabberd server via XEP-0313 (MAM) to populate local storage with messages sent before the current session.

#### Scenario: MAM sync on chat open
- **WHEN** the user opens a chat with a contact
- **THEN** the system SHALL query the server for MAM archive messages for that contact and merge them into the local database, avoiding duplicates

#### Scenario: MAM sync deduplication
- **WHEN** MAM returns a message that already exists in the local database (matched by stanzaId)
- **THEN** the system SHALL NOT insert a duplicate row

#### Scenario: MAM fallback on error
- **WHEN** the MAM query fails (timeout, feature-not-available, or server error)
- **THEN** the system SHALL continue with only locally-persisted messages and log the error

### Requirement: Offline message queue with retry
The system SHALL queue outgoing messages that fail to send and retry them when connectivity is restored.

#### Scenario: Failed message queued
- **WHEN** an outgoing message fails to send via XMPP
- **THEN** the system SHALL mark the message status as `failed` in the local database and retain it for retry

#### Scenario: Retry on reconnect
- **WHEN** the XMPP connection is re-established after a disconnect
- **THEN** the system SHALL retry sending all messages with status `failed` or `pending`

#### Scenario: Retry limit reached
- **WHEN** a message has been retried 3 times and continues to fail
- **THEN** the system SHALL keep the message status as `failed` and NOT attempt further automatic retries

### Requirement: Message status transitions
The `MessageStatus` enum SHALL support the following values: `pending`, `sent`, `received`, `read`, `failed`. Status transitions SHALL be monotonic forward-only.

#### Scenario: Pending to sent
- **WHEN** an outgoing message is successfully sent via XMPP
- **THEN** the status SHALL change from `pending` to `sent`

#### Scenario: Sent to received
- **WHEN** a XEP-0184 delivery receipt is received for a sent message
- **THEN** the status SHALL change from `sent` to `received`

#### Scenario: Received to read
- **WHEN** a XEP-0333 chat marker (`<displayed/>`) is received for a received message
- **THEN** the status SHALL change from `received` to `read`

#### Scenario: No backward transitions
- **WHEN** a message has status `read`
- **THEN** the system SHALL NOT change it to an earlier status

### Requirement: Paginated message loading
The system SHALL support loading older messages in batches when the user scrolls to the top of the chat message list.

#### Scenario: Load older messages on scroll-to-top
- **WHEN** the user scrolls to the top of the message list
- **THEN** the system SHALL load the next batch of older messages from the local database (and MAM if needed) and prepend them to the list

#### Scenario: No more messages indicator
- **WHEN** there are no older messages in the local database and no more MAM results
- **THEN** the system SHALL show a "No more messages" indicator and NOT attempt further loads
